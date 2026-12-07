# syntax=docker/dockerfile:1
#
# PostgreSQL 16 con la base de datos de NutriSport ya creada.
#
# initdb/01-nutrisport.sql lo genera ./generar-sql-inicial.sh a partir de las migraciones de Flyway del
# backend (src/main/resources/db/migration) y, con --datos-demo, también con los alimentos y recetas de
# ejemplo. Incluye la tabla flyway_schema_history, así que al arrancar el backend Flyway ve la base de datos
# al día y solo aplica las migraciones nuevas.
#
# La imagen oficial de postgres ejecuta los ficheros de /docker-entrypoint-initdb.d/, en orden alfabético,
# SOLO la primera vez, cuando el directorio de datos está vacío. Con un volumen ya inicializado no se
# vuelven a ejecutar.
#
# Construcción (desde la carpeta NutriSport-backend):
#   ./docker/postgres/generar-sql-inicial.sh --datos-demo
#   docker build -t nutrisport-db docker/postgres
#
# Usuario y contraseñas se pasan al arrancar (nunca dentro de la imagen):
#   docker run -d -e POSTGRES_PASSWORD=... [-e ADMIN_EMAIL=... -e ADMIN_PASS=...] \
#     -v nutrisport-pgdata:/var/lib/postgresql/data nutrisport-db

FROM postgres:16-alpine

ENV POSTGRES_DB=nutrisportdb \
    POSTGRES_USER=nutrisport_usr \
    TZ=UTC \
    PGTZ=UTC
# POSTGRES_PASSWORD: obligatoria, al arrancar el contenedor
# ADMIN_EMAIL y ADMIN_PASS: opcionales, crean el administrador (02-admin.sh)

# 01: esquema, historia de Flyway y (opcional) datos de ejemplo
COPY initdb/01-nutrisport.sql /docker-entrypoint-initdb.d/01-nutrisport.sql
# 02: administrador con la contraseña de ADMIN_PASS
COPY 02-admin.sh /docker-entrypoint-initdb.d/02-admin.sh

# Por si el repositorio se clonó en Windows con finales de línea CRLF
RUN sed -i 's/\r$//' /docker-entrypoint-initdb.d/*

EXPOSE 5432
