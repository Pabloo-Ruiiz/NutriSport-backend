#!/usr/bin/env bash
#
# Genera docker/postgres/initdb/01-nutrisport.sql con la base de datos inicial de NutriSport.
#
# 1. Arranca un PostgreSQL 16 temporal en Docker.
# 2. Le aplica las migraciones del backend con la imagen oficial de Flyway (misma versión que usa
#    Spring Boot): el resultado es idéntico al que obtendría el backend al arrancar.
# 3. Con --datos-demo, arranca además la imagen del backend con el perfil "local" contra esa base de datos
#    para que cargue los alimentos y las recetas de ejemplo (CargadorDatosDesarrollo) y la para después.
#    Sin tareas programadas ni administrador: el administrador lo crea 02-admin.sh al arrancar la imagen.
# 4. Vuelca la base de datos con pg_dump (sin propietarios ni permisos, para que los objetos pasen a ser
#    del POSTGRES_USER de la imagen) y borra los contenedores temporales.
#
# Uso (Git Bash, Linux o macOS), desde la carpeta NutriSport-backend:
#   ./docker/postgres/generar-sql-inicial.sh                 # solo el esquema
#   ./docker/postgres/generar-sql-inicial.sh --datos-demo    # esquema + alimentos y recetas de ejemplo
#
# --datos-demo necesita la imagen del backend ya construida: por defecto nutrisport-backend:latest, o la
# que indique BACKEND_IMAGE (BACKEND_IMAGE=mi-imagen:1.0 ./docker/postgres/generar-sql-inicial.sh --datos-demo).
#
# Vuelve a ejecutarlo cada vez que añadas una migración y reconstruye la imagen de la base de datos.

set -euo pipefail

DATOS_DEMO=false
case "${1:-}" in
    --datos-demo) DATOS_DEMO=true ;;
    "") ;;
    *) echo "Uso: $0 [--datos-demo]" >&2; exit 2 ;;
esac

# Versión de Flyway de Spring Boot 4.2 (flyway-core en ~/.m2). Se puede cambiar con FLYWAY_VERSION=...
FLYWAY_VERSION="${FLYWAY_VERSION:-12.11.0}"
POSTGRES_IMAGE="${POSTGRES_IMAGE:-postgres:16-alpine}"
BACKEND_IMAGE="${BACKEND_IMAGE:-nutrisport-backend:latest}"

DIR_SCRIPT="$(cd "$(dirname "$0")" && pwd)"
DIR_MIGRACIONES="$DIR_SCRIPT/../../src/main/resources/db/migration"
SALIDA="$DIR_SCRIPT/initdb/01-nutrisport.sql"

# En Git Bash, Docker (un programa de Windows) necesita la ruta en formato D:/... y hay que impedir que
# MSYS "traduzca" las rutas del contenedor (/flyway/sql pasaría a ser C:/Program Files/Git/flyway/sql).
if pwd -W >/dev/null 2>&1; then
    DIR_MIGRACIONES_DOCKER="$(cd "$DIR_MIGRACIONES" && pwd -W)"
    export MSYS_NO_PATHCONV=1
else
    DIR_MIGRACIONES_DOCKER="$(cd "$DIR_MIGRACIONES" && pwd)"
fi

if [ "$DATOS_DEMO" = true ] && ! docker image inspect "$BACKEND_IMAGE" >/dev/null 2>&1; then
    echo "No existe la imagen $BACKEND_IMAGE: constrúyela antes (docker build -t $BACKEND_IMAGE .)" >&2
    echo "o indica otra con BACKEND_IMAGE=..." >&2
    exit 1
fi

RED=nutrisport-initdb-red
PG=nutrisport-initdb-pg
BACKEND=nutrisport-initdb-backend

limpiar() {
    docker rm -f "$BACKEND" "$PG" >/dev/null 2>&1 || true
    docker network rm "$RED" >/dev/null 2>&1 || true
}
trap limpiar EXIT
limpiar

echo ">> Arrancando PostgreSQL temporal ($POSTGRES_IMAGE)"
docker network create "$RED" >/dev/null
docker run -d --name "$PG" --network "$RED" \
    -e POSTGRES_DB=nutrisportdb -e POSTGRES_USER=flyway -e POSTGRES_PASSWORD=flyway \
    "$POSTGRES_IMAGE" >/dev/null

# Por TCP: durante la inicialización el servidor temporal de la imagen solo escucha en el socket Unix
for _ in $(seq 1 60); do
    if docker exec "$PG" pg_isready -h 127.0.0.1 -U flyway -d nutrisportdb >/dev/null 2>&1; then
        break
    fi
    sleep 1
done
docker exec "$PG" pg_isready -h 127.0.0.1 -U flyway -d nutrisportdb >/dev/null

echo ">> Aplicando migraciones con Flyway $FLYWAY_VERSION"
docker run --rm --network "$RED" \
    -v "$DIR_MIGRACIONES_DOCKER:/flyway/sql:ro" \
    "flyway/flyway:$FLYWAY_VERSION" \
    -url="jdbc:postgresql://$PG:5432/nutrisportdb" -user=flyway -password=flyway \
    -locations=filesystem:/flyway/sql -connectRetries=10 \
    migrate

if [ "$DATOS_DEMO" = true ]; then
    echo ">> Cargando alimentos y recetas de ejemplo con $BACKEND_IMAGE (tarda 1-2 minutos)"
    docker run -d --name "$BACKEND" --network "$RED" \
        -e SPRING_PROFILES_ACTIVE=local \
        -e SPRING_DATASOURCE_URL="jdbc:postgresql://$PG:5432/nutrisportdb" \
        -e DB_USER=flyway -e DB_PASS=flyway \
        -e JWT_SECRET="$(openssl rand -base64 48 | tr -d '\n')" \
        -e MINIO_USER=sin-uso -e MINIO_PASS=sin-uso \
        -e APP_ALMACENAMIENTO_INICIALIZAR_BUCKET=false \
        -e APP_TAREAS_ACTIVAS=false \
        -e LOGGING_LEVEL_ORG_SPRINGFRAMEWORK_WEB=INFO \
        "$BACKEND_IMAGE" >/dev/null

    # CargadorDatosDesarrollo escribe esta línea al terminar con las recetas (lo último que carga)
    LISTO="Datos de desarrollo cargados desde datos/recetas_desarrollo.json"
    for _ in $(seq 1 300); do
        if docker logs "$BACKEND" 2>&1 | grep -q "$LISTO"; then
            break
        fi
        if [ "$(docker inspect -f '{{.State.Running}}' "$BACKEND")" != true ]; then
            docker logs "$BACKEND" 2>&1 | tail -40
            echo "El backend se ha parado antes de cargar los datos (log arriba)" >&2
            exit 1
        fi
        sleep 1
    done
    if ! docker logs "$BACKEND" 2>&1 | grep -q "$LISTO"; then
        docker logs "$BACKEND" 2>&1 | tail -40
        echo "El backend no ha terminado de cargar los datos en 5 minutos (log arriba)" >&2
        exit 1
    fi
    docker logs "$BACKEND" 2>&1 | grep "Datos de desarrollo cargados" || true
    docker stop -t 30 "$BACKEND" >/dev/null
fi

echo ">> Volcando la base de datos en docker/postgres/initdb/01-nutrisport.sql"
mkdir -p "$(dirname "$SALIDA")"
{
    echo "-- Generado por docker/postgres/generar-sql-inicial.sh (datos de ejemplo: $DATOS_DEMO)"
    echo "-- el $(date -u +%Y-%m-%dT%H:%M:%SZ). No lo edites a mano: vuelve a ejecutar el script."
    docker exec "$PG" pg_dump -U flyway -d nutrisportdb --no-owner --no-privileges
} > "$SALIDA"

echo ">> Listo: $(grep -c 'CREATE TABLE' "$SALIDA") tablas en docker/postgres/initdb/01-nutrisport.sql"
