# Guía de despliegue de NutriSport en Google Cloud + Neon (bajo coste)

Esta guía explica, paso a paso y desde cero, cómo desplegar NutriSport gastando lo mínimo posible. El
objetivo es que un presupuesto de **130 €** dure **hasta abril o más**. Con esta configuración todo entra
en planes gratuitos, así que el gasto previsto es de **0 a 2 € al mes**.

Se despliega **en el mismo proyecto de Google Cloud que MotorLab, sin tocar MotorLab**:

| Pieza | Dónde va | Coste |
|---|---|---|
| Frontend (Angular + Nginx) | **Cloud Run** (Google) | 0 € |
| Backend (Spring Boot) | **Cloud Run** (Google) | 0 € |
| Fotos | **Cloud Storage** (Google) | 0 € hasta 5 GB |
| Imágenes Docker | **Artifact Registry** (Google) | 0 € o céntimos |
| Contraseñas | **Secret Manager** (Google) | 0 € |
| Base de datos PostgreSQL | **Neon** (plan gratuito, sin tarjeta) | 0 € |

Qué vas a hacer:

1. Entender y construir las imágenes Docker del backend y del frontend, y la de la base de datos (que se
   usa para cargar los datos en Neon).
2. Probarlas en tu ordenador con `docker compose`, con la misma configuración que tendrán en la nube.
3. Preparar Google Cloud con **alertas de gasto** y subir las imágenes.
4. Crear la base de datos en **Neon** y cargarle el esquema, los datos de ejemplo y el administrador.
5. Desplegar el backend y el frontend en **Cloud Run** y probar la web.
6. Vigilar el gasto, hacer copias de seguridad, actualizar, pausar y borrar.

Todos los comandos son para **Git Bash en Windows**. Antes de cada bloque se indica **dónde** ejecutarlo.

> Los precios y cuotas gratuitas que aparecen aquí son aproximados y pueden cambiar. Compruébalos en
> <https://cloud.google.com/free> y en <https://neon.com/pricing> antes de empezar.

---

## 0. Antes de empezar

### 0.1 ¿Por qué así y no en la VM de MotorLab?

La capa gratuita de Google da **una sola VM `e2-micro` por cuenta de facturación**, y ya la usa la base de
datos de MotorLab. Cloud Run, en cambio, **no tiene ese límite**: MotorLab ya tiene ahí su backend y su
frontend, y NutriSport puede tener los suyos al lado. Por eso:

- El **backend y el frontend** van a **Cloud Run**, como los de MotorLab.
- La **base de datos** va a **Neon**, un PostgreSQL gestionado con plan gratuito. Así no se toca la VM de
  MotorLab (que solo tiene 1 GB de RAM) ni hace falta una segunda VM (unos 7 € al mes).

```
Proyecto de Google Cloud (el mismo de MotorLab)
├── MotorLab:   Cloud Run (backend + frontend) + VM e2-micro (su PostgreSQL)   ← no se toca
└── NutriSport: Cloud Run (backend + frontend) + Cloud Storage (fotos)
                       │
                       └──► PostgreSQL en Neon (gratis)
```

### 0.2 Las condiciones de Google Cloud y de Neon

Esta guía no hace nada que vaya contra las condiciones de Google Cloud ni de Neon, pero hay errores
habituales que sí pueden acabar en una suspensión del proyecto (`CONSUMER_SUSPENDED`) o de la cuenta:

- **No crees proyectos ni cuentas nuevas** para conseguir otra prueba gratuita o para saltarte una
  suspensión. **Usa el proyecto donde ya tienes MotorLab.** Lo mismo en Neon: **una sola cuenta**.
- Usa una tarjeta **a tu nombre** con los datos de facturación reales y sin VPN.
- No dejes servicios abiertos que otros puedan usar para otra cosa. En esta guía la base de datos de Neon
  solo acepta conexiones cifradas con una contraseña larga, el bucket de fotos es privado y Nginx solo
  reenvía `/api/` a tu backend.
- Las APIs externas que usa NutriSport tienen sus propias condiciones: la clave `1` de TheMealDB solo vale
  para uso educativo y Open Food Facts exige un `User-Agent` con un correo de contacto (apartado 11.1).

Si un comando devuelve `CONSUMER_SUSPENDED`, sigue el apartado 0.1 de la guía de MotorLab
(`MotorLab-backend/docs/Guia_Despliegue_GoogleCloud_BajoCoste.md`): recurre, no crees otra cuenta.

### 0.3 ¿Tus 130 € son dinero o créditos?

En la consola de Google Cloud, ve a **Facturación → Créditos**:

- Si son **créditos de la prueba gratuita** o de un programa educativo, mira la **fecha de caducidad**. Si
  caducan antes de abril no pasa nada, porque esta guía gasta casi 0 €; pero cuando acabe la prueba tendrás
  que **activar la cuenta completa** (*Upgrade*) para que los servicios sigan funcionando. La capa gratuita
  sigue aplicándose.
- Si es **tu dinero**, se cobrará en la tarjeta. Por eso en el apartado 6.5 hay alertas de gasto.

Neon no necesita tarjeta: su plan Free no cobra nunca.

---

## 1. Cómo se consigue un coste casi cero

### 1.1 Decisiones que ahorran dinero

| Decisión | Por qué ahorra |
|---|---|
| Todo en la región **`us-central1`** (Iowa, EE. UU.) | Cloud Storage es gratis (5 GB) solo en algunas regiones de EE. UU. Es la misma región que MotorLab. La web irá unos 0,1 s más lenta desde España |
| Base de datos en **Neon**, región **AWS US East 2 (Ohio)** | Gratis y cerca de `us-central1`. Cloud SQL costaría unos 10 € al mes como mínimo |
| Cloud Run con **`--min-instances=0`** y **`--cpu-throttling`** | Sin visitas no hay instancias encendidas y solo se cobra mientras se atiende una petición |
| **`--max-instances=1`** | Aunque alguien te mande mucho tráfico, nunca habrá más de una instancia de cada servicio |
| **Pocas conexiones a Neon**, que se cierran tras 1 minuto sin uso | Neon se suspende antes y gasta menos horas de cómputo del plan gratuito |
| **Tareas programadas desactivadas** (`APP_TAREAS_ACTIVAS=false`) | Las tareas (importar TheMealDB, generar fotos de recetas, purgas…) mantendrían la CPU ocupada. Los alimentos y recetas de ejemplo se cargan una vez en Neon |
| **Correo e IA síncronos** (`APP_CORREO_ASYNC_SINCRONO`, `APP_IA_ASYNC_SINCRONO`) | Con facturación por petición, Cloud Run frena la CPU al enviar la respuesta: el trabajo en segundo plano se quedaría a medias. Así se hace dentro de la petición |
| IA en modo **simulado** | El modo real cobra cada mensaje en la API de Anthropic (fuera de Google) |
| **Cloud Storage** para las fotos, sin *soft delete* | 5 GB gratis. El borrado suave guarda 7 días los ficheros borrados y se cobran |
| Construir las imágenes **en tu ordenador** | No dependes de la cuota de Cloud Build |
| Guardar **solo una versión** de cada imagen | Artifact Registry regala 0,5 GB **por cuenta** (compartidos con MotorLab) |
| Logs del backend en nivel `INFO` | En desarrollo está en `DEBUG`: muchas más líneas de log |
| **Alertas de presupuesto** | Te avisan por correo si algo empieza a costar dinero |

### 1.2 Coste previsto

Las cuotas gratuitas de Google son **por cuenta de facturación**: se reparten entre MotorLab y NutriSport.

| Servicio | Cuota gratuita al mes (aprox.) | Uso previsto (MotorLab + NutriSport) | Coste estimado |
|---|---|---|---|
| Cloud Run (4 servicios) | 180.000 vCPU·s, 360.000 GiB·s, 2 millones de peticiones | Unos pocos miles de peticiones | 0 € |
| Cloud Storage | 5 GB en `us-central1` | Unos MB de fotos | 0 € |
| Neon (fuera de Google) | 0,5 GB de datos y unas 100 horas de cómputo por proyecto | ~15 MB de datos; unas horas de uso | 0 € |
| Artifact Registry | 0,5 GB | MotorLab + ~0,3 GB de NutriSport | ≈ 0,03 € |
| Secret Manager | 6 versiones de secreto, 10.000 accesos | 2 de MotorLab + 3 de NutriSport | 0 € |
| Cloud Logging | 50 GB | Pocos MB | 0 € |
| Tráfico de salida a internet | 1 GB desde Norteamérica | Cada visita descarga ~1 MB | 0 a 0,5 € |
| **Total** | | | **0 a 2 € al mes** |

Con 130 € tienes margen de sobra. Lo importante es **no cambiar** la región ni `--min-instances` sin mirar
antes el precio.

---

## 2. Arquitectura

```
                            Internet (HTTPS)
                 ┌──────────────────┴───────────────────┐
                 ▼                                      ▼
  ┌──────────────────────────────┐   ┌──────────────────────────────┐
  │ Cloud Run (us-central1)      │   │ Cloud Run (us-central1)      │
  │ nutrisport-frontend          │──►│ nutrisport-backend           │──► Cloud Storage
  │ Nginx: Angular + /api/ →     │   │ Spring Boot :8080            │    (fotos, privado)
  └──────────────────────────────┘   └───────────────┬──────────────┘
                                                     │ PostgreSQL con TLS
                                                     │ (sslmode=require)
                                                     ▼
                                   ┌──────────────────────────────────┐
                                   │ Neon · AWS US East 2 (Ohio)      │
                                   │ base de datos neondb             │
                                   │ se apaga tras 5 min sin uso      │
                                   └──────────────────────────────────┘
```

| Desde → Hasta | Cómo |
|---|---|
| Navegador → frontend | URL pública de Cloud Run (`https://nutrisport-frontend-….run.app`) |
| Navegador → API | El frontend llama a `/api/v1` en su propio dominio; Nginx lo reenvía al backend |
| Internet → backend | URL pública de Cloud Run del backend (para `curl`, Postman…) |
| Backend → PostgreSQL | Por internet, cifrado con TLS, hasta el host de Neon (`ep-….neon.tech`) |
| Backend → Cloud Storage | API compatible con S3 (`https://storage.googleapis.com`) con una clave HMAC |
| Navegador → fotos | URL prefirmada de Cloud Storage, válida 5 minutos |
| Tu ordenador → Neon | Contenedor temporal con `psql` (cargar datos, copias de seguridad) |

**¿Por qué la base de datos no va en Cloud Run?** Cloud Run es *sin estado*: su disco se borra cada vez
que se apaga una instancia (y con `--min-instances=0` se apagan a menudo). Además, solo acepta tráfico
HTTP, no conexiones al puerto de PostgreSQL.

**¿Por qué las fotos no van en MinIO, como en local?** MinIO necesitaría estar en internet con HTTPS para
que el navegador descargue las fotos. Cloud Storage habla el mismo protocolo (S3), así que el backend
funciona sin cambiar código, y es gratis hasta 5 GB.

**¿Qué es Neon?** Un PostgreSQL normal alojado por otra empresa (sobre servidores de AWS). Para el backend
es igual que el PostgreSQL de local: solo cambia la URL de conexión. Neon apaga el servidor tras 5 minutos
sin conexiones y lo enciende en menos de un segundo cuando llega una nueva.

---

## 3. Preparar tu ordenador

### 3.1 Programas necesarios

Son los mismos que para MotorLab: **Docker Desktop**, **Git Bash** y **Google Cloud CLI** (`gcloud`).

**Dónde:** Git Bash, en cualquier carpeta

```bash
docker --version
gcloud --version
openssl version
```

### 3.2 Dónde se ejecuta cada comando

Antes de cada bloque de comandos aparece una etiqueta **Dónde**:

| Etiqueta | Qué significa |
|---|---|
| Git Bash, en la carpeta `NutriSport-backend` | Comandos que usan archivos del proyecto (Docker, scripts, `.env.neon`, copias de seguridad). Desde ahí también se construye el frontend (`../NutriSport-frontend`) |
| Git Bash, en cualquier carpeta | Comandos `gcloud` y `curl` que no leen archivos locales. Usa **la misma terminal** donde cargaste las variables del apartado 6.2: se pierden al cerrarla |
| Navegador | Consola de Neon, consola de Google Cloud y comprobaciones visuales |

Lo más cómodo es abrir **una sola terminal de Git Bash** y situarte en `NutriSport-backend` desde el
principio. Así todos los bloques funcionan sin cambiar de carpeta:

**Dónde:** Git Bash, recién abierto (en cualquier carpeta)

```bash
cd "/d/2n GS/Entorn Servidor/NutriSport-backend"
pwd    # debe mostrar /d/2n GS/Entorn Servidor/NutriSport-backend
```

Estructura de carpetas que se espera (las dos carpetas, una al lado de la otra):

```
Entorn Servidor/
├── NutriSport-backend/              ← aquí se ejecutan los comandos
│   ├── Dockerfile                   ← imagen del backend
│   ├── .dockerignore
│   ├── .env.neon                    ← (lo creas en el apartado 8) conexión a Neon; NO se sube a Git
│   ├── docker-compose.yml           ← desarrollo diario (PostgreSQL + MinIO), no se usa en esta guía
│   ├── docker-compose.gcp.yml       ← prueba local de las imágenes, como en la nube
│   ├── docker/postgres/
│   │   ├── Dockerfile               ← imagen de la base de datos (se usa para cargar Neon)
│   │   ├── generar-sql-inicial.sh   ← genera initdb/01-nutrisport.sql
│   │   ├── 02-admin.sh              ← crea el administrador
│   │   └── initdb/01-nutrisport.sql ← (generado) esquema + datos de ejemplo
│   └── src/main/resources/db/migration/   ← migraciones de Flyway (origen del esquema)
└── NutriSport-frontend/
    ├── Dockerfile                   ← imagen del frontend
    ├── .dockerignore
    └── nginx/default.conf.template
```

---

## 4. Las imágenes Docker: ¿hace falta un Dockerfile?

**Sí: cada imagen necesita su Dockerfile.** Un Dockerfile es la receta que le dice a Docker cómo construir
la imagen: de qué imagen base parte, qué archivos copia, qué comandos ejecuta y cómo arranca el contenedor.

Los tres Dockerfiles **ya están creados y probados** en los repositorios. Este apartado explica qué hace
cada uno, por si tienes que modificarlos o explicarlos.

| Imagen | Para qué se usa | ¿Se sube a Google? |
|---|---|---|
| `nutrisport-backend` | El backend, en Cloud Run | Sí |
| `nutrisport-frontend` | El frontend, en Cloud Run | Sí |
| `nutrisport-db` | La prueba local (apartado 5) y **cargar el SQL y el administrador en Neon** desde tu ordenador (apartado 8) | No |

El backend y el frontend usan **construcción en varias etapas** (*multi-stage build*): una etapa con las
herramientas de compilación (Maven, Node) y otra final, más pequeña, con solo lo necesario para ejecutar.
Así las imágenes ocupan menos, cuesta menos guardarlas y Cloud Run las arranca antes.

### 4.1 Backend: `NutriSport-backend/Dockerfile`

```dockerfile
# ---------- Etapa 1: construcción ----------
FROM maven:3-eclipse-temurin-21 AS build
WORKDIR /workspace

COPY pom.xml mvnw ./
COPY .mvn .mvn
RUN chmod +x mvnw && ./mvnw -q -B dependency:go-offline

COPY src src
RUN ./mvnw -q -B package -DskipTests \
    && cp target/nutrisport-backend-*.jar app.jar

# ---------- Etapa 2: ejecución ----------
FROM eclipse-temurin:21-jre-alpine

RUN addgroup -S nutrisport && adduser -S -G nutrisport -H -s /sbin/nologin nutrisport

WORKDIR /app
COPY --from=build --chown=nutrisport:nutrisport /workspace/app.jar /app/app.jar

USER nutrisport
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
    CMD wget -q -O /dev/null http://localhost:8080/actuator/health || exit 1

ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "/app/app.jar"]
```

- **`FROM maven:3-eclipse-temurin-21 AS build`**: primera etapa, con Maven y Java 21.
- **`COPY pom.xml mvnw` + `dependency:go-offline`**: descarga las dependencias antes de copiar el código.
  Docker guarda cada paso en una *capa*: si solo cambias código Java, no vuelve a descargarlas.
- **`package -DskipTests`**: genera el `.jar`. Los tests no se ejecutan aquí porque necesitan Docker
  (Testcontainers); se ejecutan con `./mvnw test` fuera de la imagen.
- **`FROM eclipse-temurin:21-jre-alpine`**: la segunda etapa solo lleva el entorno de ejecución de Java.
- **`adduser` + `USER nutrisport`**: la aplicación no se ejecuta como `root`.
- **`COPY --from=build`**: copia solo el `.jar`; el resto de la primera etapa se descarta.
- **`HEALTHCHECK`**: Docker comprueba `/actuator/health` (Cloud Run lo ignora y usa su propia sonda).
- **`-XX:MaxRAMPercentage=75`**: Java usa como máximo el 75 % de la memoria del contenedor.

`NutriSport-backend/.dockerignore` indica qué **no** se envía a Docker al construir: `target/`, `.git/`,
la documentación, los `.env` con los secretos, los `docker-compose*.yml` y la carpeta `docker/`. Así la
construcción es más rápida y no se cuelan secretos en la imagen.

### 4.2 Base de datos: `NutriSport-backend/docker/postgres/`

NutriSport crea su esquema con **migraciones de Flyway** (`src/main/resources/db/migration/V1__…sql`
a `V23__…sql`, más `R__categorias.sql` y `R__tipos_actividad.sql`). La imagen de la base de datos lleva el
resultado de aplicarlas, generado por un script. **En esta guía no se despliega**: se usa en tu ordenador
como "caja de herramientas", porque lleva dentro el fichero SQL, el script del administrador y `psql`.

#### `generar-sql-inicial.sh`

Se ejecuta en tu ordenador **antes** de construir la imagen. Hace esto:

1. Arranca un PostgreSQL 16 temporal en Docker.
2. Le aplica las migraciones con la imagen oficial de Flyway, **la misma versión que usa Spring Boot**
   (12.11.0). El resultado es idéntico al que obtendría el backend.
3. Con `--datos-demo`, arranca la imagen del backend con el perfil `local` contra esa base de datos para
   que cargue los **alimentos y recetas de ejemplo** (`src/main/resources/datos/`), y la para.
4. Vuelca todo con `pg_dump` en `docker/postgres/initdb/01-nutrisport.sql` y borra los contenedores
   temporales.

El volcado incluye la tabla **`flyway_schema_history`**: cuando el backend arranca en la nube, Flyway ve que
la base de datos ya está en la última versión y no repite nada. Si más adelante añades una migración
`V24__…`, el backend la aplicará sola al arrancar.

> **Por qué se cargan los datos de ejemplo**: en local, el backend los carga al arrancar con el perfil
> `local`. En la nube se usa el perfil de producción, que no los carga, y la web saldría vacía. (En los
> datos de ejemplo los alérgenos aparecen como revisados; en un entorno real los revisaría un
> administrador.)

#### `02-admin.sh`

El administrador de desarrollo solo lo crea el backend con el perfil `local`. Este script lo crea en la base
de datos con las variables `ADMIN_EMAIL` y `ADMIN_PASS`. La contraseña se guarda cifrada con **BCrypt**
(extensión `pgcrypto`), el mismo formato que comprueba Spring Security, y nunca está dentro de la imagen.

#### `Dockerfile`

```dockerfile
FROM postgres:16-alpine

ENV POSTGRES_DB=nutrisportdb \
    POSTGRES_USER=nutrisport_usr \
    TZ=UTC \
    PGTZ=UTC

COPY initdb/01-nutrisport.sql /docker-entrypoint-initdb.d/01-nutrisport.sql
COPY 02-admin.sh /docker-entrypoint-initdb.d/02-admin.sh

# Por si el repositorio se clonó en Windows con finales de línea CRLF
RUN sed -i 's/\r$//' /docker-entrypoint-initdb.d/*

EXPOSE 5432
```

- **`FROM postgres:16-alpine`**: imagen oficial de PostgreSQL 16, en su variante pequeña Alpine. Su `psql`
  sirve para cargar el SQL en Neon aunque Neon sea la versión 18 (probado).
- **`/docker-entrypoint-initdb.d/`**: en la prueba local, la imagen ejecuta estos ficheros la primera vez que
  arranca. Para Neon los ejecutamos nosotros con `psql` (apartado 8).
- **`sed -i 's/\r$//'`**: quita los finales de línea de Windows (CRLF), que harían fallar el script en Linux.
- **La contraseña no está en la imagen**: se pasa al arrancar con variables de entorno.

### 4.3 Frontend: `NutriSport-frontend/Dockerfile`

```dockerfile
# ---------- Etapa 1: build de Angular ----------
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build:prod

# ---------- Etapa 2: servidor estático + proxy inverso ----------
FROM nginx:alpine
ENV BACKEND_URL=http://nutrisport-backend:8080
ENV FOTOS_URL=http://localhost:9000
RUN rm -f /etc/nginx/conf.d/default.conf && rm -rf /usr/share/nginx/html/*
COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/dist/nutrisport/browser /usr/share/nginx/html
EXPOSE 80
```

- **Etapa 1 (`node:22-alpine`)**: `npm ci` instala exactamente las versiones de `package-lock.json` y
  `npm run build:prod` compila Angular a archivos estáticos (`dist/nutrisport/browser`), incluidas las
  páginas prerenderizadas (`/login`, `/registro`…).
- **Etapa 2 (`nginx:alpine`)**: un servidor web muy ligero. Node no viaja a la imagen final.
- **`rm -rf /usr/share/nginx/html/*`**: borra la página de ejemplo de Nginx. Angular no genera un
  `index.html` para la raíz (su página es `index.csr.html`); sin este borrado, al abrir la web saldría
  "Welcome to nginx!".
- **`/etc/nginx/templates/`**: al arrancar, la imagen oficial de Nginx sustituye `${BACKEND_URL}` y
  `${FOTOS_URL}` por los valores de las variables de entorno. Así **la misma imagen** sirve en local y en
  Cloud Run.

Lo importante de `NutriSport-frontend/nginx/default.conf.template`:

```nginx
location ^~ /api/ {
    proxy_pass ${BACKEND_URL};                       # https://nutrisport-backend-….run.app
    proxy_http_version 1.1;
    proxy_set_header Host              $proxy_host;  # el host del BACKEND, no el del frontend
    proxy_set_header X-Forwarded-Host  $host;
    proxy_ssl_server_name on;                        # SNI: imprescindible para HTTPS con Cloud Run
    proxy_set_header X-Forwarded-For   $remote_addr;
    proxy_set_header X-Forwarded-Proto $scheme;
    client_max_body_size 11m;                        # fotos de hasta 10 MB
    proxy_read_timeout 60s;                          # da tiempo al arranque en frío del backend
}
```

- **`location ^~ /api/`**: todo lo que empieza por `/api/` se reenvía al backend. Angular usa la ruta
  relativa `/api/v1`, así que el navegador solo habla con el frontend. Gracias a eso la cookie de sesión
  (`SameSite=Strict`) y la comprobación de `Origin` del backend funcionan igual que en local.
- **`Host $proxy_host`**: Cloud Run decide a qué servicio va una petición por su nombre de host. Si Nginx
  enviara el del frontend, la petición nunca llegaría al backend (404 de Google).
- **`proxy_ssl_server_name on`**: necesario para conectar por HTTPS con Cloud Run.
- La plantilla también define las **cabeceras de seguridad** (CSP, `X-Frame-Options`…). En la CSP, las
  fotos solo se pueden cargar desde `FOTOS_URL`: en la nube, `https://storage.googleapis.com`.
- **`try_files $uri $uri/index.html /index.csr.html`**: si recargas la página en `/planificador`, Nginx
  devuelve la aplicación y Angular muestra la pantalla correcta.

### 4.4 Configuración por variables de entorno

El backend lee su configuración de `application.properties`, donde muchos valores vienen de variables de
entorno. Spring además convierte cualquier variable en propiedad: `APP_FRONTEND_URL` → `app.frontend-url`,
`APP_TAREAS_ACTIVAS` → `app.tareas.activas`. Así la misma imagen sirve en local y en la nube **sin cambiar
código**, y los secretos no están en el repositorio.

| Contenedor | Variable | Valor en la nube | Para qué |
|---|---|---|---|
| backend | `SPRING_DATASOURCE_URL` | `jdbc:postgresql://ep-….neon.tech/neondb?sslmode=require` | Dirección de la base de datos en Neon |
| backend | `DB_USER` / `DB_PASS` | `neondb_owner` / secreto `nutrisport-db-pass` | Credenciales de Neon |
| backend | `SPRING_DATASOURCE_HIKARI_*` | 5 conexiones como máximo, se cierran tras 1 min sin uso | Gastar menos horas de Neon |
| backend | `JWT_SECRET` | secreto `nutrisport-jwt-secret` | Firma de los tokens (mínimo 32 bytes) |
| backend | `APP_FRONTEND_URL` | URL del frontend en Cloud Run | CORS, comprobación de `Origin`, enlaces de los correos |
| backend | `APP_TAREAS_ACTIVAS` | `false` | Sin tareas programadas (ver 1.1) |
| backend | `APP_CORREO_ASYNC_SINCRONO`, `APP_IA_ASYNC_SINCRONO` | `true` | Correo y análisis de IA dentro de la petición (ver 1.1) |
| backend | `MINIO_USER` / `MINIO_PASS` | ID / secreto de la clave HMAC | Credenciales S3 (en local, las de MinIO) |
| backend | `APP_ALMACENAMIENTO_ENDPOINT`, `…_ENDPOINT_PUBLICO` | `https://storage.googleapis.com` | API S3 de Cloud Storage |
| backend | `APP_ALMACENAMIENTO_REGION` | `auto` | Región para firmar las peticiones S3 en Cloud Storage |
| backend | `APP_ALMACENAMIENTO_BUCKET` | `nutrisport-fotos-NUMERO` | Bucket de las fotos |
| backend | `AWS_REQUEST_CHECKSUM_CALCULATION`, `AWS_RESPONSE_CHECKSUM_VALIDATION` | `WHEN_REQUIRED` | El SDK de AWS añade por defecto unas sumas de comprobación que Cloud Storage no admite |
| backend | `LOGGING_LEVEL_ORG_SPRINGFRAMEWORK_WEB` | `INFO` | Menos log |
| backend | `OFF_BASE_URL`, `OFF_USER_AGENT` | Open Food Facts de producción, con tu correo | Búsqueda de productos |
| frontend | `BACKEND_URL` | URL del backend en Cloud Run, sin `/` final | A dónde reenvía Nginx `/api/` |
| frontend | `FOTOS_URL` | `https://storage.googleapis.com` | Origen de las fotos en la CSP |

---

## 5. Construir y probar en local (gratis)

Probar primero en tu ordenador no cuesta nada y evita gastar en la nube buscando errores.
`docker-compose.gcp.yml` levanta el backend y el frontend con la configuración de la nube (perfil de
producción, sin tareas, correo e IA síncronos), con un PostgreSQL local en lugar de Neon y un MinIO que
hace el papel de Cloud Storage.

Abre **Docker Desktop** y espera a que indique que el motor está en marcha.

### 5.1 Construir la imagen del backend

Se construye la primera porque el script de la base de datos la usa para cargar los datos de ejemplo.

**Dónde:** Git Bash, en la carpeta `NutriSport-backend`

```bash
docker build --platform linux/amd64 -t nutrisport-backend:latest .
```

La primera vez tarda varios minutos (descarga Maven y todas las dependencias).

### 5.2 Generar el SQL inicial de la base de datos

**Dónde:** Git Bash, en la carpeta `NutriSport-backend`

```bash
./docker/postgres/generar-sql-inicial.sh --datos-demo
```

Tarda 1-2 minutos. Debe terminar con algo como:

```
… Datos de desarrollo cargados desde datos/alimentos_desarrollo.csv: 304 alimentos creados, 0 actualizados, 0 errores
… Datos de desarrollo cargados desde datos/recetas_desarrollo.json: 20 recetas creados, 0 actualizados, 0 errores
>> Volcando la base de datos en docker/postgres/initdb/01-nutrisport.sql
>> Listo: 33 tablas en docker/postgres/initdb/01-nutrisport.sql
```

### 5.3 Construir las otras dos imágenes y arrancar

**Dónde:** Git Bash, en la carpeta `NutriSport-backend`

```bash
docker compose -f docker-compose.gcp.yml up -d --build
docker compose -f docker-compose.gcp.yml ps
```

Este comando construye también `nutrisport-db:latest` y `nutrisport-frontend:latest`. Los cuatro servicios
(`db`, `minio`, `backend` y `frontend`) deben aparecer como `Up`, y `db` además como `healthy`. El backend
tarda unos 20-30 segundos en arrancar.

| Servicio | En tu ordenador | Datos de prueba |
|---|---|---|
| `frontend` | <http://localhost:8082> | `BACKEND_URL=http://backend:8080`, `FOTOS_URL=http://localhost:9010` |
| `backend` | <http://localhost:8092> | perfil de producción; contraseñas solo de prueba |
| `db` | (ningún puerto: solo lo ve el backend) | `ADMIN_EMAIL=admin@nutrisport.example`, `ADMIN_PASS=Admin1234!` |
| `minio` | <http://localhost:9010> | Hace de Cloud Storage |

Si algo falla, mira los logs del servicio (`backend`, `db` o `frontend`):

**Dónde:** Git Bash, en la carpeta `NutriSport-backend`

```bash
docker compose -f docker-compose.gcp.yml logs -f backend    # salir con Ctrl+C
```

### 5.4 Pruebas

**Dónde:** Git Bash, en cualquier carpeta

```bash
# 1. Backend vivo: debe responder {"status":"UP"}
curl -s http://localhost:8092/actuator/health; echo

# 2. El frontend responde (200), también una página prerenderizada y una ruta de Angular
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8082/
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8082/login
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8082/planificador

# 3. Login del administrador a través de Nginx (/api/ -> backend): JSON con "accessToken"
curl -s -X POST http://localhost:8082/api/v1/auth/login \
  -H "Content-Type: application/json" -H "Origin: http://localhost:8082" \
  -d '{"email":"admin@nutrisport.example","password":"Admin1234!","mantenerSesion":false}'; echo
```

**Dónde:** navegador

- Abre <http://localhost:8082> y entra con `admin@nutrisport.example` / `Admin1234!`.
- Sube una foto en alguna pantalla que lo permita (por ejemplo, el análisis de una comida): se guarda en
  MinIO, igual que en la nube se guardará en Cloud Storage.

### 5.5 Parar

**Dónde:** Git Bash, en la carpeta `NutriSport-backend`

```bash
docker images --filter "reference=nutrisport-*"            # las tres imágenes y su tamaño
docker compose -f docker-compose.gcp.yml down -v            # para los contenedores y borra los datos de prueba
```

**No borres las imágenes**: `nutrisport-db:latest` hace falta en el apartado 8 y las otras dos en el 7.

---

## 6. Preparar Google Cloud

### 6.1 Iniciar sesión

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud auth login
gcloud projects list
```

Copia el `PROJECT_ID` del proyecto **donde está MotorLab** (no el nombre). No crees un proyecto nuevo.

### 6.2 Variables

Estas variables se usan en todos los comandos siguientes. **Vuelve a ejecutar este bloque cada vez que
abras una terminal nueva.** Cambia `PROJECT_ID` por el tuyo:

**Dónde:** Git Bash, en la carpeta `NutriSport-backend` (usa esta misma terminal para el resto de la guía)

```bash
PROJECT_ID="tu-project-id"
REGION="us-central1"
REPO="$REGION-docker.pkg.dev/$PROJECT_ID/nutrisport"
gcloud config set project "$PROJECT_ID"
PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" --format="value(projectNumber)")
SA="$PROJECT_NUMBER-compute@developer.gserviceaccount.com"
BILLING_ACCOUNT=$(gcloud billing projects describe "$PROJECT_ID" --format="value(billingAccountName)" | sed 's#billingAccounts/##')
BUCKET="nutrisport-fotos-$PROJECT_NUMBER"

# Datos de Neon (a partir del apartado 8.4, cuando exista .env.neon)
[ -f .env.neon ] && { set -a; source .env.neon; set +a; }

echo "Proyecto: $PROJECT_ID ($PROJECT_NUMBER) · Facturación: $BILLING_ACCOUNT · Neon: ${NEON_HOST:-todavía no}"
```

- **`REGION`**: no la saques de `us-central1`: fuera de ahí el bucket deja de ser gratis.
- **`SA`**: la cuenta de servicio por defecto, la que usa Cloud Run (la misma que en MotorLab).
- **`source .env.neon`**: carga los datos de conexión de Neon que guardarás en el apartado 8.4.
- **`HMAC_ID`** (apartado 10) no está aquí: si abres otra terminal, defínelo también a mano.
- Si `BILLING_ACCOUNT` sale vacío, el proyecto no tiene facturación: vincúlala en la consola, en
  **Facturación → Gestionar cuentas de facturación**.

### 6.3 Activar las APIs

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud services enable run.googleapis.com artifactregistry.googleapis.com \
  secretmanager.googleapis.com billingbudgets.googleapis.com storage.googleapis.com
```

Si ya las activaste para MotorLab no pasa nada: el comando no hace nada. Activar una API no cuesta dinero.

### 6.4 Permisos de la cuenta de servicio

Cloud Run tiene que poder descargar imágenes de Artifact Registry y leer los secretos. Si ya lo hiciste para
MotorLab, repetirlo no cambia nada:

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:$SA" --role="roles/artifactregistry.reader"

gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:$SA" --role="roles/secretmanager.secretAccessor"
```

### 6.5 Alertas de presupuesto (muy importante)

Una alerta de presupuesto te envía un **correo** cuando el gasto del mes llega a un porcentaje del importe
que fijes. Si ya creaste el presupuesto de **MotorLab** filtrado por este proyecto, **ya cubre NutriSport**
(es el mismo proyecto). Compruébalo:

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud billing budgets list --billing-account="$BILLING_ACCOUNT" \
  --format="table(displayName,amount.specifiedAmount.units,amount.specifiedAmount.currencyCode)"
```

Si no aparece ninguno, créalo. Como esperamos gastar casi 0 €, fijamos **5 € al mes**: cualquier aviso
significa que algo no está como debería:

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud billing budgets create --billing-account="$BILLING_ACCOUNT" \
  --display-name="Proyecto de clase" --budget-amount=5EUR \
  --filter-projects="projects/$PROJECT_NUMBER" \
  --threshold-rule=percent=0.5 --threshold-rule=percent=0.9 \
  --threshold-rule=percent=1.0
```

- La moneda tiene que ser la de tu cuenta de facturación. Si da error de moneda, usa `--budget-amount=5USD`.
- También se puede crear en la consola: **Facturación → Presupuestos y alertas → Crear presupuesto**.

> **Atención:** una alerta **solo avisa, no apaga nada**. Si te llega un correo, sigue el apartado 14.3.

---

## 7. Subir las imágenes a Artifact Registry

Artifact Registry es el "almacén" de imágenes Docker de Google. Cloud Run descarga las imágenes de ahí.
Usamos un repositorio propio, `nutrisport`, separado del de MotorLab. Solo se suben el **backend** y el
**frontend**: la base de datos está en Neon.

### 7.1 Crear el repositorio y conectar Docker

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud artifacts repositories create nutrisport \
  --repository-format=docker --location="$REGION" --description="Imagenes de NutriSport"

gcloud auth configure-docker "$REGION-docker.pkg.dev"
```

El segundo comando permite que `docker push` se autentique con tu cuenta de Google (si ya lo hiciste para
MotorLab, no cambia nada).

### 7.2 Poner a las imágenes el nombre del repositorio y subirlas

Una imagen se sube al registro que indica su nombre. Las imágenes del apartado 5 ya están construidas para
`linux/amd64` (la arquitectura de los servidores de Google), así que basta con ponerles otro nombre
(`docker tag`) y subirlas:

**Dónde:** Git Bash, en la carpeta `NutriSport-backend` (con las variables del apartado 6.2)

```bash
docker tag nutrisport-backend:latest  "$REPO/nutrisport-backend:1.0"
docker tag nutrisport-frontend:latest "$REPO/nutrisport-frontend:1.0"

docker push "$REPO/nutrisport-backend:1.0"
docker push "$REPO/nutrisport-frontend:1.0"

gcloud artifacts docker images list "$REPO" --include-tags
```

Si no hiciste el apartado 5, construye antes las imágenes con los apartados 5.1, 5.2 y
`docker compose -f docker-compose.gcp.yml build`.

Junto con las de MotorLab pueden pasar un poco de los 0,5 GB gratuitos (unos céntimos al mes). **Borra las
versiones antiguas** cuando subas una nueva (apartado 16) y también las de MotorLab que ya no uses:

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud artifacts docker images list "$REGION-docker.pkg.dev/$PROJECT_ID/motorlab" --include-tags
# Borra las que no estén desplegadas, por ejemplo:
# gcloud artifacts docker images delete "$REGION-docker.pkg.dev/$PROJECT_ID/motorlab/motorlab-backend:1.0" --delete-tags --quiet
```

---

## 8. Base de datos en Neon

Neon arranca la base de datos cuando llega una conexión y la **suspende tras 5 minutos sin uso** (la
primera consulta después de una pausa tarda menos de un segundo más). El SQL inicial y el administrador se
cargan desde tu ordenador con la imagen `nutrisport-db:latest` del apartado 5.

> **Si ya hiciste parte de este apartado** (cuenta, proyecto, `.env.neon` o datos cargados), sáltate lo que
> ya esté: en cada paso se indica cómo comprobarlo.

### 8.1 Crear la cuenta

**Dónde:** navegador

1. Entra en <https://neon.com> y pulsa **Sign up**. Puedes registrarte con la misma cuenta de Google que
   usas en Google Cloud. **No pide tarjeta.**
2. Si al registrarte te pregunta por un plan, elige **Free**.

### 8.2 Crear el proyecto

**Dónde:** navegador (consola de Neon)

1. Pulsa **New project** (la primera vez aparece directamente el formulario).
2. Rellena el formulario con los valores de la tabla de abajo.
3. Pulsa **Create project**. Neon crea una base de datos llamada `neondb` y un usuario `neondb_owner`.

| Campo | Valor | Por qué |
|---|---|---|
| **Project name** | `nutrisport` | Para reconocerlo |
| **Postgres version** | `18` (la que ofrece Neon por defecto) | El SQL se genera con PostgreSQL 16 y se carga sin problemas en la 18; Flyway y el backend también funcionan (probado). Solo las copias de seguridad dependen de la versión (apartado 15) |
| **Cloud provider / Region** | `AWS` · `US East 2 (Ohio)` | La más cercana a `us-central1`: solo añade unos milisegundos a cada consulta. **No** elijas Europa aunque tus usuarios estén en España: quien habla con la base de datos es el backend, que está en EE. UU. |
| **Neon Auth** u otras opciones extra | Desactivadas | NutriSport ya tiene su propio login |

### 8.3 Copiar los datos de conexión

**Dónde:** navegador (consola de Neon, panel del proyecto)

1. Pulsa **Connect** (arriba a la derecha del panel del proyecto).
2. Comprueba que **Branch** es `main`, **Database** es `neondb` y **Role** es `neondb_owner`.
3. **Desactiva *Connection pooling*.** Así el host **no** lleva `-pooler`. El pooler de Neon no se lleva bien
   con Flyway ni con las sentencias preparadas de Hibernate; con 5 conexiones como máximo no hace falta.
4. Pulsa **Show password** y copia la cadena de conexión. Tiene esta forma:

   `postgresql://neondb_owner:CONTRASEÑA@ep-xxxx-xxxx-12345678.c-9.us-east-2.aws.neon.tech/neondb?sslmode=require`

   De ahí necesitas dos datos: el **host** (lo que va entre `@` y `/neondb`) y la **contraseña** (lo que va
   entre `neondb_owner:` y `@`).

### 8.4 Guardar la conexión en `.env.neon`

Guardamos los datos de conexión en un fichero `.env.neon` dentro de `NutriSport-backend`, para no tener
que escribirlos cada vez. **Ese fichero tiene la contraseña: nunca se sube a Git.** Si ya existe
(`ls .env.neon`), sáltate el primer bloque.

Sustituye el host y la contraseña por los tuyos (la contraseña, entre comillas simples):

**Dónde:** Git Bash, en la carpeta `NutriSport-backend`

```bash
if [ -f .env.neon ]; then echo "Ya existe .env.neon: NO se sobrescribe"; else
cat > .env.neon <<'EOF'
NEON_HOST=ep-xxxx-xxxx-12345678.c-9.us-east-2.aws.neon.tech
NEON_USER=neondb_owner
NEON_DB=neondb
NEON_PASS='CONTRASEÑA_DE_NEON'
EOF
fi
```

Si ves `Ya existe .env.neon`, el fichero ya estaba y no se ha tocado. Para corregir un dato, edítalo con un
editor (por ejemplo, `notepad .env.neon`) en lugar de volver a crearlo.

Después, asegúrate de que Git lo ignora y carga las variables:

**Dónde:** Git Bash, en la carpeta `NutriSport-backend`

```bash
grep -qx '.env.neon' .gitignore || printf '\n.env.neon\n' >> .gitignore
git check-ignore .env.neon          # debe mostrar .env.neon

set -a; source .env.neon; set +a
echo "Host: $NEON_HOST · Longitud de la contraseña: ${#NEON_PASS}"
```

- **`.gitignore`**: si `git check-ignore` no muestra nada, el fichero se subiría a Git. No sigas hasta
  arreglarlo.
- **`set -a; source …; set +a`**: convierte cada línea del fichero en una variable de la terminal. El bloque
  del apartado 6.2 ya lo hace solo al abrir una terminal nueva.
- **El host no debe llevar `-pooler`** (paso 8.3).

### 8.5 Cargar el SQL inicial

Este comando arranca un contenedor temporal con la imagen `nutrisport-db:latest`, pero en lugar de arrancar
PostgreSQL ejecuta `psql` contra Neon con el fichero SQL que lleva dentro. Al terminar, el contenedor se
borra solo (`--rm`).

Antes, comprueba si ya está cargado (si sale una tabla con números, **no repitas** la carga):

**Dónde:** Git Bash, en cualquier carpeta (con las variables de `.env.neon` cargadas)

```bash
docker run --rm --entrypoint psql \
  -e PGHOST="$NEON_HOST" -e PGUSER="$NEON_USER" -e PGPASSWORD="$NEON_PASS" \
  -e PGDATABASE="$NEON_DB" -e PGSSLMODE=require \
  nutrisport-db:latest \
  -c "SELECT (SELECT count(*) FROM alimento) AS alimentos, (SELECT count(*) FROM receta) AS recetas;"
```

Si dice `relation "alimento" does not exist`, la base de datos está vacía. Cárgala:

**Dónde:** Git Bash, en cualquier carpeta (Docker Desktop abierto)

```bash
MSYS_NO_PATHCONV=1 docker run --rm --entrypoint psql \
  -e PGHOST="$NEON_HOST" -e PGUSER="$NEON_USER" -e PGPASSWORD="$NEON_PASS" \
  -e PGDATABASE="$NEON_DB" -e PGSSLMODE=require \
  nutrisport-db:latest \
  -v ON_ERROR_STOP=1 -q -f /docker-entrypoint-initdb.d/01-nutrisport.sql
```

| Parte | Qué hace |
|---|---|
| `MSYS_NO_PATHCONV=1` | Evita que Git Bash convierta `/docker-entrypoint-initdb.d/…` en una ruta de Windows |
| `--entrypoint psql` | Ejecuta `psql` en lugar de arrancar un servidor PostgreSQL |
| `PGHOST`, `PGUSER`, `PGPASSWORD`, `PGDATABASE` | Datos de conexión de Neon que `psql` lee del entorno |
| `PGSSLMODE=require` | Conexión cifrada con TLS. Neon no acepta conexiones sin cifrar |
| `-v ON_ERROR_STOP=1` | Se para en el primer error en lugar de seguir y dejar la base de datos a medias |
| `-q` | No muestra una línea por cada sentencia |

Tarda menos de un minuto. Si termina **sin ningún `ERROR`**, ha ido bien (es normal que muestre una pequeña
tabla `set_config` vacía). Si da un error a mitad, vacía la base de datos y repite el comando anterior:

**Dónde:** Git Bash, en cualquier carpeta (solo si la carga falló)

```bash
docker run --rm --entrypoint psql \
  -e PGHOST="$NEON_HOST" -e PGUSER="$NEON_USER" -e PGPASSWORD="$NEON_PASS" \
  -e PGDATABASE="$NEON_DB" -e PGSSLMODE=require \
  nutrisport-db:latest \
  -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"
```

### 8.6 Crear el administrador

Se usa el script `02-admin.sh` de la imagen, que se conecta a Neon. Sustituye **`TU_CORREO`** y
**`CONTRASEÑA_ADMIN`** (la eliges tú: mínimo 8 caracteres y **sin comillas simples**):

**Dónde:** Git Bash, en cualquier carpeta

```bash
MSYS_NO_PATHCONV=1 docker run --rm --entrypoint sh \
  -e PGHOST="$NEON_HOST" -e PGPASSWORD="$NEON_PASS" -e PGSSLMODE=require \
  -e POSTGRES_USER="$NEON_USER" -e POSTGRES_DB="$NEON_DB" \
  -e ADMIN_EMAIL='TU_CORREO' -e ADMIN_PASS='CONTRASEÑA_ADMIN' \
  nutrisport-db:latest /docker-entrypoint-initdb.d/02-admin.sh
```

Debe mostrar `Administrador creado: TU_CORREO`. Si el correo ya existía, no lo cambia. El script activa la
extensión `pgcrypto` (Neon la permite) para cifrar la contraseña con BCrypt, igual que lo hace el backend.

### 8.7 Comprobar los datos

**Dónde:** Git Bash, en cualquier carpeta

```bash
docker run --rm --entrypoint psql \
  -e PGHOST="$NEON_HOST" -e PGUSER="$NEON_USER" -e PGPASSWORD="$NEON_PASS" \
  -e PGDATABASE="$NEON_DB" -e PGSSLMODE=require \
  nutrisport-db:latest \
  -c "SELECT (SELECT count(*) FROM alimento) AS alimentos, (SELECT count(*) FROM receta) AS recetas, (SELECT count(*) FROM usuario) AS usuarios;"
```

Debe salir algo como `304 | 20 | 1`. También puedes ver las tablas en la consola de Neon, en **Tables** o
en **SQL Editor**.

> **Seguridad.** La base de datos de Neon es accesible desde internet, protegida por TLS y por la
> contraseña, que solo está en Neon, en `.env.neon` y en Secret Manager. No la pongas en ficheros que se
> suban a Git ni en capturas. Si se filtrara, cámbiala en Neon (**Roles → neondb_owner → Reset password**),
> actualiza `.env.neon` y el secreto (apartado 9) y vuelve a desplegar el backend.

---

## 9. Secretos (Secret Manager)

Las contraseñas no deben ir en las imágenes ni en el código. Secret Manager las guarda cifradas y Cloud Run
las entrega al backend como variables de entorno. Se cobran a partir de **6 versiones activas por cuenta**:
MotorLab usa 2 y NutriSport usará 3 (la de Neon, el JWT y la clave de Cloud Storage del apartado 10).

La contraseña de Neon se lee de `.env.neon`, así no la copias otra vez. El secreto del JWT se genera
aleatorio con `openssl`. Se envían con `printf '%s'` para que no lleven un salto de línea al final, que
haría que la contraseña no coincidiera:

**Dónde:** Git Bash, en la carpeta `NutriSport-backend` (con las variables de `.env.neon` cargadas)

```bash
JWT_SECRET=$(openssl rand -base64 48 | tr -d '+/=\n')

printf '%s' "$NEON_PASS"  | gcloud secrets create nutrisport-db-pass    --data-file=-
printf '%s' "$JWT_SECRET" | gcloud secrets create nutrisport-jwt-secret --data-file=-
unset JWT_SECRET

gcloud secrets list
```

Si un secreto ya existe (`already exists`), no pasa nada: ya lo creaste. Si cambias la contraseña en Neon,
añade una versión nueva al secreto y vuelve a desplegar el backend (apartado 16):

**Dónde:** Git Bash, en la carpeta `NutriSport-backend` (con el `.env.neon` ya actualizado y cargado)

```bash
printf '%s' "$NEON_PASS" | gcloud secrets versions add nutrisport-db-pass --data-file=-
```

---

## 10. Cloud Storage para las fotos (en lugar de MinIO)

El backend guarda las fotos con el SDK de S3 de AWS. Cloud Storage tiene una **API compatible con S3** en
`https://storage.googleapis.com` que funciona con **claves HMAC** (un *ID de acceso* y un *secreto*, como
el usuario y la contraseña de MinIO).

**Dónde:** Git Bash, en cualquier carpeta

```bash
# Bucket privado en us-central1 (gratis hasta 5 GB), sin acceso público y sin borrado suave
gcloud storage buckets create "gs://$BUCKET" \
  --location="$REGION" --default-storage-class=STANDARD \
  --uniform-bucket-level-access --public-access-prevention \
  --soft-delete-duration=0

# La cuenta de servicio puede leer, escribir y borrar en ESTE bucket (no en otros)
gcloud storage buckets add-iam-policy-binding "gs://$BUCKET" \
  --member="serviceAccount:$SA" --role="roles/storage.admin"

# Clave HMAC de la cuenta de servicio: el ID va como variable normal, el secreto a Secret Manager
HMAC=$(gcloud storage hmac create "$SA" --format="csv[no-heading](metadata.accessId,secret)")
HMAC_ID="${HMAC%%,*}"
printf '%s' "${HMAC#*,}" | gcloud secrets create nutrisport-hmac-secret --data-file=-
unset HMAC
echo "HMAC_ID=$HMAC_ID"
```

- **`--public-access-prevention`**: nadie puede hacer público el bucket por error. Las fotos se ven con
  **URLs prefirmadas** que genera el backend y caducan a los 5 minutos.
- **`--soft-delete-duration=0`**: sin esto, Cloud Storage guarda 7 días las fotos borradas y las cobra.
- **El secreto HMAC solo se muestra al crearlo**: por eso se guarda directamente en Secret Manager.
- **Apunta el `HMAC_ID`** que muestra el último comando (`GOOG1E…`): se usa en el apartado 11 y, si abres
  otra terminal, tendrás que volver a definirlo (`HMAC_ID="GOOG1E…"`). Si lo pierdes, lo ves con
  `gcloud storage hmac list`.

---

## 11. Backend en Cloud Run

### 11.1 Desplegar

Las variables de entorno se preparan en una variable de Git Bash para que se lean mejor. Cambia
`TU_CORREO_DE_CONTACTO` (Open Food Facts lo exige en el `User-Agent`):

**Dónde:** Git Bash, en cualquier carpeta (con las variables del apartado 6.2, `.env.neon` y `HMAC_ID`)

```bash
ENV_BACKEND="SPRING_DATASOURCE_URL=jdbc:postgresql://$NEON_HOST/$NEON_DB?sslmode=require"
ENV_BACKEND+=",DB_USER=$NEON_USER"
ENV_BACKEND+=",SPRING_DATASOURCE_HIKARI_MAXIMUM_POOL_SIZE=5"
ENV_BACKEND+=",SPRING_DATASOURCE_HIKARI_MINIMUM_IDLE=0,SPRING_DATASOURCE_HIKARI_IDLE_TIMEOUT=60000"
ENV_BACKEND+=",APP_TAREAS_ACTIVAS=false"
ENV_BACKEND+=",APP_CORREO_ASYNC_SINCRONO=true,APP_IA_ASYNC_SINCRONO=true"
ENV_BACKEND+=",LOGGING_LEVEL_ORG_SPRINGFRAMEWORK_WEB=INFO"
ENV_BACKEND+=",MINIO_USER=$HMAC_ID"
ENV_BACKEND+=",APP_ALMACENAMIENTO_ENDPOINT=https://storage.googleapis.com"
ENV_BACKEND+=",APP_ALMACENAMIENTO_ENDPOINT_PUBLICO=https://storage.googleapis.com"
ENV_BACKEND+=",APP_ALMACENAMIENTO_REGION=auto,APP_ALMACENAMIENTO_BUCKET=$BUCKET"
ENV_BACKEND+=",APP_ALMACENAMIENTO_INICIALIZAR_BUCKET=false"
ENV_BACKEND+=",AWS_REQUEST_CHECKSUM_CALCULATION=WHEN_REQUIRED,AWS_RESPONSE_CHECKSUM_VALIDATION=WHEN_REQUIRED"
ENV_BACKEND+=",OFF_BASE_URL=https://world.openfoodfacts.org"
ENV_BACKEND+=",OFF_USER_AGENT=NutriSport/1.0 (TU_CORREO_DE_CONTACTO)"

gcloud run deploy nutrisport-backend \
  --image="$REPO/nutrisport-backend:1.0" --region="$REGION" \
  --no-invoker-iam-check --port=8080 \
  --memory=1Gi --cpu=1 --cpu-boost --cpu-throttling \
  --min-instances=0 --max-instances=1 \
  --set-env-vars="$ENV_BACKEND" \
  --set-secrets="DB_PASS=nutrisport-db-pass:latest,JWT_SECRET=nutrisport-jwt-secret:latest,MINIO_PASS=nutrisport-hmac-secret:latest"
```

| Opción | Qué hace |
|---|---|
| `…?sslmode=require` | Obliga a cifrar la conexión con Neon (va por internet) |
| `HIKARI_MAXIMUM_POOL_SIZE=5` | Como máximo 5 conexiones a Neon (por defecto serían 10); de sobra para una instancia |
| `HIKARI_MINIMUM_IDLE=0` + `HIKARI_IDLE_TIMEOUT=60000` | El backend cierra las conexiones que lleven 1 minuto sin usarse. Así Neon puede suspenderse antes y gasta menos horas de cómputo |
| `APP_ALMACENAMIENTO_INICIALIZAR_BUCKET=false` | El bucket ya lo creaste en el apartado 10. Sin esto, en cada arranque el backend lo comprueba **después** de abrir el puerto, cuando Cloud Run ya le ha frenado la CPU, y `/actuator/health` responde `OUT_OF_SERVICE` durante casi un minuto |
| `--no-invoker-iam-check` | El backend es público en internet. Se usa en lugar de `--allow-unauthenticated` porque las organizaciones nuevas de Google Cloud bloquean dar permisos a `allUsers` (lo mismo que en MotorLab) |
| `--memory=1Gi --cpu=1` | NutriSport carga bastantes librerías (Spring AI, SDK de AWS…): con 512 MB podría quedarse sin memoria |
| `--cpu-boost` | Más CPU mientras arranca: el primer acceso tras un rato sin uso tarda menos |
| `--cpu-throttling` | **Facturación por petición**: solo se cobra mientras se atiende una petición |
| `--min-instances=0` / `--max-instances=1` | Sin tráfico no hay instancias (coste 0); como máximo una |
| `--set-secrets` | Cloud Run lee los secretos y se los pasa al backend como variables de entorno |

No hacen falta `--network` ni `--subnet`: el backend sale directamente a internet para llegar a Neon, a
Cloud Storage y a Open Food Facts. `APP_FRONTEND_URL` todavía no se pone: se conoce al desplegar el
frontend (apartado 12.2).

**Arranque en frío.** Con `--min-instances=0`, la primera petición después de un rato sin uso tiene que
arrancar Spring Boot: tarda unos **20-40 segundos**. Las siguientes van rápido. Es el precio de no pagar
nada mientras la web no se usa.

### 11.2 Guardar la URL y comprobar

**Dónde:** Git Bash, en cualquier carpeta

```bash
BACKEND_URL=$(gcloud run services describe nutrisport-backend --region="$REGION" --format="value(status.url)")
echo "$BACKEND_URL"

# Debe responder {"status":"UP"} (la primera vez puede tardar unos segundos)
curl -s "$BACKEND_URL/actuator/health"; echo
```

Si responde `UP`, el backend ha conectado con Neon (Flyway valida la base de datos al arrancar). Si no, mira
el log:

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud run services logs read nutrisport-backend --region="$REGION" --limit=50
```

---

## 12. Frontend en Cloud Run

### 12.1 Desplegar

**Dónde:** Git Bash, en cualquier carpeta (con `BACKEND_URL` del apartado 11.2)

```bash
gcloud run deploy nutrisport-frontend \
  --image="$REPO/nutrisport-frontend:1.0" --region="$REGION" \
  --no-invoker-iam-check --port=80 \
  --memory=256Mi --cpu=1 --cpu-throttling \
  --min-instances=0 --max-instances=1 \
  --set-env-vars="BACKEND_URL=$BACKEND_URL,FOTOS_URL=https://storage.googleapis.com"

FRONTEND_URL=$(gcloud run services describe nutrisport-frontend --region="$REGION" --format="value(status.url)")
echo "$FRONTEND_URL"
```

- **`--port=80`**: Nginx escucha en el 80 (Cloud Run espera por defecto el 8080).
- Nginx arranca en menos de un segundo, así que el frontend casi no tiene arranque en frío.

### 12.2 Decirle al backend cuál es el frontend

**`APP_FRONTEND_URL` es obligatoria**: el backend solo acepta peticiones cuyo `Origin` sea esa URL (CORS y
la comprobación de la cookie de sesión). Sin ella, el login desde la web da **403**. También se usa en los
enlaces de los correos.

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud run services update nutrisport-backend --region="$REGION" \
  --update-env-vars="APP_FRONTEND_URL=$FRONTEND_URL"
```

> Abre siempre la web con **esta** URL (la de `echo "$FRONTEND_URL"`). Cloud Run da a cada servicio dos
> direcciones equivalentes (`…-uc.a.run.app` y `…-NUMERO.us-central1.run.app`); el backend solo acepta una.

### 12.3 ¿Y una dirección `.web.app` con Firebase, como en MotorLab?

**Con NutriSport no funciona bien.** Firebase Hosting elimina todas las cookies de las peticiones que
reenvía a Cloud Run, salvo una llamada `__session`. NutriSport guarda el *refresh token* en la cookie
`ns_refresh`, así que a través de Firebase la sesión se perdería al recargar la página o a los 15 minutos.
Usa la URL de Cloud Run.

---

## 13. Pruebas finales en la nube

**Dónde:** Git Bash, en cualquier carpeta (con `BACKEND_URL` y `FRONTEND_URL` de los apartados 11 y 12)

```bash
# 1. Backend vivo
curl -s "$BACKEND_URL/actuator/health"; echo

# 2. Frontend (200), una página prerenderizada (200) y una ruta de Angular (200)
curl -s -o /dev/null -w "%{http_code}\n" "$FRONTEND_URL/"
curl -s -o /dev/null -w "%{http_code}\n" "$FRONTEND_URL/login"
curl -s -o /dev/null -w "%{http_code}\n" "$FRONTEND_URL/planificador"

# 3. Una ruta de la API sin sesión a través de Nginx: 401 significa que llega al backend
curl -s -o /dev/null -w "%{http_code}\n" "$FRONTEND_URL/api/v1/perfil"

# 4. Login del administrador a través de Nginx: JSON con "accessToken"
curl -s -X POST "$FRONTEND_URL/api/v1/auth/login" -H "Content-Type: application/json" \
  -H "Origin: $FRONTEND_URL" -d '{"email":"TU_CORREO","password":"CONTRASEÑA_ADMIN","mantenerSesion":false}'; echo
```

**Dónde:** navegador

- Abre la URL de `echo "$FRONTEND_URL"` y entra con el administrador del apartado 8.6.
- Comprueba que se ven los alimentos y las recetas de ejemplo.
- Sube una foto (por ejemplo, el análisis de una comida) y comprueba que se ve: así sabes que Cloud Storage
  funciona. También puedes verla en la consola, en **Cloud Storage → Buckets → nutrisport-fotos-…**.

**Registro de usuarios nuevos.** Sin correo configurado, el correo de verificación no sale. Para la
presentación, entra con el administrador o configura Gmail (apartado 18.1). Si solo necesitas verificar una
cuenta de prueba, ejecuta esto (o la misma sentencia en el **SQL Editor** de Neon):

**Dónde:** Git Bash, en cualquier carpeta (con las variables de `.env.neon` cargadas)

```bash
docker run --rm --entrypoint psql \
  -e PGHOST="$NEON_HOST" -e PGUSER="$NEON_USER" -e PGPASSWORD="$NEON_PASS" \
  -e PGDATABASE="$NEON_DB" -e PGSSLMODE=require \
  nutrisport-db:latest \
  -c "UPDATE usuario SET email_verificado_en = now() WHERE email = 'correo@de.prueba';"
```

**Consejo para el día de la presentación.** Abre la web uno o dos minutos antes, para que el backend ya
esté arrancado. Si quieres evitar del todo el arranque en frío durante la presentación, deja una instancia
encendida solo ese rato (unos céntimos por hora) y **vuelve a ponerla a 0 al terminar**:

**Dónde:** Git Bash, en cualquier carpeta

```bash
# Antes de presentar
gcloud run services update nutrisport-backend --region="$REGION" --min-instances=1

# Al terminar (¡no lo olvides!)
gcloud run services update nutrisport-backend --region="$REGION" --min-instances=0
```

---

## 14. Controlar el gasto

### 14.1 Dónde mirar

- **Consola de Google Cloud → Facturación → Informes**: el gasto por servicio y por día. Los datos tardan
  hasta un día.
- **Consola de Google Cloud → Facturación → Créditos**: cuánto crédito te queda y cuándo caduca.
- **Consola de Neon → proyecto `nutrisport` → Usage** (o **Billing → Usage**): horas de cómputo y espacio
  usados este mes.
- Los **correos de alerta** del apartado 6.5.

### 14.2 Revisión rápida (una vez a la semana)

**Dónde:** Git Bash, en cualquier carpeta (con las variables del apartado 6.2)

```bash
# Servicios de Cloud Run: los de NutriSport y los de MotorLab
gcloud run services list --region="$REGION"

# Instancias mínimas: no debe salir nada, o 0
for s in nutrisport-backend nutrisport-frontend; do
  echo -n "$s: "; gcloud run services describe $s --region="$REGION" \
    --format="value(spec.template.metadata.annotations)" | tr ';' '\n' | grep -i minScale || echo "0"
done

# Solo la VM de MotorLab (NutriSport no tiene VM)
gcloud compute instances list --format="table(name,zone.basename(),machineType.basename(),status)"

# Imágenes guardadas: una versión de cada
gcloud artifacts docker images list "$REPO" --include-tags

# Espacio ocupado por las fotos
gcloud storage du -s "gs://$BUCKET"
```

En Neon, el plan **Free no cobra nunca**: si un mes se agotaran las horas de cómputo, Neon suspendería la
base de datos hasta el mes siguiente (el backend daría error de conexión), pero no llegaría ninguna factura.

### 14.3 Qué hacer si llega una alerta

1. Mira en **Facturación → Informes** qué servicio está gastando.
2. Las causas más probables, y cómo arreglarlas:

| Causa | Solución |
|---|---|
| `--min-instances` se quedó en 1 | `gcloud run services update … --min-instances=0` |
| Tareas programadas activadas (apartado 18.3) | Vuelve a `APP_TAREAS_ACTIVAS=false`, `--min-instances=0` y `--cpu-throttling` |
| Muchas versiones de imágenes | Borra las antiguas (apartado 16) |
| Más de 6 versiones de secretos | Destruye las versiones viejas (apartado 19.1) |
| Mucho tráfico | Revisa los logs de Cloud Run; `--max-instances=1` ya limita el gasto |

3. Si no sabes qué es y quieres parar el gasto ya, pausa NutriSport (apartado 19.1).

---

## 15. Copias de seguridad (gratis)

`pg_dump` se ejecuta en tu ordenador con la imagen oficial `postgres:18-alpine`. **No sirve
`nutrisport-db:latest`**: lleva `pg_dump` 16, y `pg_dump` se niega a copiar un servidor más nuevo que él
(`aborting because of server version mismatch`). Si tu proyecto de Neon es de otra versión, cambia `18`
por esa versión en los dos comandos de este apartado.

La carpeta de copias se monta dentro del contenedor con `-v`; `pwd -W` da su ruta en formato de Windows,
que es la que entiende Docker Desktop:

**Dónde:** Git Bash, en la carpeta `NutriSport-backend` (con las variables de `.env.neon` cargadas)

```bash
mkdir -p ../copias-nutrisport
COPIAS="$(cd ../copias-nutrisport && pwd -W)"

MSYS_NO_PATHCONV=1 docker run --rm --entrypoint pg_dump \
  -e PGHOST="$NEON_HOST" -e PGUSER="$NEON_USER" -e PGPASSWORD="$NEON_PASS" \
  -e PGDATABASE="$NEON_DB" -e PGSSLMODE=require \
  -v "$COPIAS:/copias" postgres:18-alpine \
  -Fc --no-owner --no-privileges -f "/copias/nutrisport-$(date +%F).dump"

ls -lh ../copias-nutrisport
```

La copia se guarda **fuera del repositorio** (`../copias-nutrisport`): contiene datos personales y de salud
y **no debe subirse a Git**.

**Para restaurar** una copia (sustituye `ARCHIVO.dump`; borra y vuelve a crear las tablas que haya en la
copia):

**Dónde:** Git Bash, en la carpeta `NutriSport-backend` (con las variables de `.env.neon` cargadas)

```bash
COPIAS="$(cd ../copias-nutrisport && pwd -W)"

MSYS_NO_PATHCONV=1 docker run --rm --entrypoint pg_restore \
  -e PGHOST="$NEON_HOST" -e PGUSER="$NEON_USER" -e PGPASSWORD="$NEON_PASS" \
  -e PGDATABASE="$NEON_DB" -e PGSSLMODE=require \
  -v "$COPIAS:/copias" postgres:18-alpine \
  --clean --if-exists --no-owner --no-privileges -d "$NEON_DB" /copias/ARCHIVO.dump
```

Además, Neon guarda un historial corto de cambios: si borras algo por error, en la consola de Neon puedes
usar **Restore** (o **Backup & Restore**) para volver la rama `main` a un momento de las últimas horas.

Las fotos de Cloud Storage no entran en la copia; si las quieres, descárgalas con
`gcloud storage cp --recursive "gs://$BUCKET" ../copias-nutrisport/fotos` (desde la carpeta
`NutriSport-backend`).

---

## 16. Actualizar una versión

Cada vez que cambies el código: construye con una etiqueta nueva, súbela, despliégala y **borra la
anterior** para no pagar almacenamiento.

**Backend:**

**Dónde:** Git Bash, en la carpeta `NutriSport-backend` (con las variables del apartado 6.2)

```bash
docker build --platform linux/amd64 -t "$REPO/nutrisport-backend:1.1" .
docker push "$REPO/nutrisport-backend:1.1"
gcloud run deploy nutrisport-backend --image="$REPO/nutrisport-backend:1.1" --region="$REGION"

# Cuando compruebes que la nueva funciona, borra la anterior
gcloud artifacts docker images delete "$REPO/nutrisport-backend:1.0" --delete-tags --quiet
```

**Frontend:**

**Dónde:** Git Bash, en la carpeta `NutriSport-backend` (con las variables del apartado 6.2)

```bash
docker build --platform linux/amd64 -t "$REPO/nutrisport-frontend:1.1" ../NutriSport-frontend
docker push "$REPO/nutrisport-frontend:1.1"
gcloud run deploy nutrisport-frontend --image="$REPO/nutrisport-frontend:1.1" --region="$REGION"
gcloud artifacts docker images delete "$REPO/nutrisport-frontend:1.0" --delete-tags --quiet
```

`gcloud run deploy` con solo `--image` conserva las variables y los secretos del despliegue anterior.

**Cambios en la base de datos.** No hay que tocar Neon: crea la migración nueva (`V24__….sql`) como
siempre y despliega el backend. **Flyway la aplica sola al arrancar**, sin borrar datos.

**Empezar la base de datos de cero** (se pierden todos los datos de NutriSport): vacíala con el comando de
"solo si la carga falló" del apartado 8.5, repite los pasos 8.5 y 8.6 (si añadiste migraciones, antes
regenera el SQL con el 5.2 y reconstruye la imagen con `docker compose -f docker-compose.gcp.yml build db`)
y vuelve a arrancar el backend:

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud run services update nutrisport-backend --region="$REGION" --update-env-vars="REINICIO=$(date +%s)"
```

---

## 17. Problemas frecuentes

| Síntoma | Causa probable | Solución |
|---|---|---|
| `CONSUMER_SUSPENDED` | Google ha suspendido el proyecto | Apartado 0.2; no crees cuentas nuevas para saltártelo |
| `generar-sql-inicial.sh`: `No existe la imagen nutrisport-backend:latest` | No has construido el backend | Apartado 5.1 |
| `docker compose`: `ports are not available` | Otro programa usa 8082, 8092 o 9010 | Páralo o cambia el primer número de `ports:` en `docker-compose.gcp.yml` |
| Variables vacías (`$REGION`, `$REPO`, `$NEON_HOST`, `$HMAC_ID`…) | Has abierto una terminal nueva | Repite el bloque del apartado 6.2 desde `NutriSport-backend` (y `HMAC_ID=…`) |
| Error con rutas (`C:/Program Files/Git/...` aparece en un argumento) | Git Bash convierte en rutas de Windows los argumentos que empiezan por `/` | Pon `MSYS_NO_PATHCONV=1` delante del comando |
| La primera visita tarda 20-40 s | Arranque en frío del backend | Es normal; ver el consejo del apartado 13 |
| La primera consulta tras un rato tarda 1 s más | Neon se estaba despertando | Es normal |
| `/actuator/health` responde `{"status":"OUT_OF_SERVICE"}` (503) justo después de desplegar | El backend aún está terminando tareas de arranque con la CPU frenada | Espera un minuto y repite; para evitarlo, `APP_ALMACENAMIENTO_INICIALIZAR_BUCKET=false` (apartado 11.1) |
| `password authentication failed for user "neondb_owner"` | La contraseña del secreto o de `.env.neon` no es la de Neon | Copia la de **Connect**, corrige `.env.neon`, añade una versión al secreto (apartado 9) y vuelve a desplegar |
| `SSL` / `connection requires a valid client certificate` / `endpoint ID is not specified` | Falta `sslmode=require` o el host está mal copiado | Revisa `.env.neon` y `SPRING_DATASOURCE_URL` (apartado 11.1) |
| `prepared statement "S_1" already exists` o Flyway se queda bloqueado | Estás usando el host con `-pooler` | Copia el host con *Connection pooling* desactivado (8.3) |
| `Your project has exceeded the compute time quota` o `endpoint is disabled` | Se han agotado las horas gratuitas de Neon del mes | Espera al mes siguiente; revisa que el backend tenga `--min-instances=0` y `HIKARI_MINIMUM_IDLE=0` |
| `invalid command \restrict` al cargar el SQL | Has usado un `psql` antiguo instalado en tu ordenador | Usa el `docker run … nutrisport-db:latest` del apartado 8.5 |
| `pg_dump: error: aborting because of server version mismatch` | El `pg_dump` es más antiguo que el PostgreSQL de Neon | Usa `postgres:VERSIÓN-alpine` con la versión de Neon, como en el apartado 15 |
| `Validate failed: Migrations have failed validation` | El SQL cargado en Neon se generó con otras migraciones | Regenera el SQL (5.2), reconstruye la imagen y empieza la base de datos de cero (16) |
| `app.jwt.secret debe tener al menos … bytes` | `JWT_SECRET` corto o vacío | Revisa el secreto `nutrisport-jwt-secret` |
| Login devuelve **403** desde la web | `APP_FRONTEND_URL` no coincide con la URL con la que abres la web | Repite el 12.2 con la URL exacta de la barra del navegador |
| La web muestra **"Welcome to nginx!"** | La imagen del frontend conserva la página de ejemplo de Nginx | El Dockerfile del frontend debe tener `rm -rf /usr/share/nginx/html/*` (apartado 4.3); reconstruye y despliega una versión nueva (16) |
| `/api/…` devuelve **404** de Google | Nginx no envía el host del backend (imagen antigua del frontend) | Reconstruye el frontend con la plantilla actual (`proxy_set_header Host $proxy_host`) |
| `/api/…` devuelve **502** | `BACKEND_URL` mal escrita o con `/` al final | `gcloud run services update nutrisport-frontend --region="$REGION" --update-env-vars=BACKEND_URL=...` |
| Las fotos no se suben (503) o el log dice `SignatureDoesNotMatch` / `InvalidArgument` | Clave HMAC, bucket o variables `AWS_*_CHECKSUM_*` mal | Revisa `MINIO_USER`, el secreto `nutrisport-hmac-secret`, `APP_ALMACENAMIENTO_BUCKET` y las variables `AWS_*` |
| Las fotos se suben pero no se ven | La CSP no permite su origen | El frontend debe tener `FOTOS_URL=https://storage.googleapis.com` |
| `Setting IAM policy failed` / `organization policy` | La organización prohíbe dar permisos a `allUsers` | Usa `--no-invoker-iam-check`, como en 11.1 y 12.1 |
| No llega el correo de verificación | El correo no está configurado | Apartado 18.1, o verifica la cuenta a mano (apartado 13) |

Logs del backend en la nube:

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud run services logs read nutrisport-backend --region="$REGION" --limit=50
```

---

## 18. Opciones del backend

### 18.1 Correo con Gmail (gratis)

Crea una **contraseña de aplicación** en tu cuenta de Google (<https://myaccount.google.com/apppasswords>;
necesita la verificación en dos pasos) y guárdala como secreto. Es una versión de secreto más (la 6.ª con
MotorLab: sigue siendo gratis):

**Dónde:** Git Bash, en cualquier carpeta

```bash
printf '%s' 'CONTRASEÑA_DE_APLICACION_SIN_ESPACIOS' | gcloud secrets create nutrisport-mail-pass --data-file=-

gcloud run services update nutrisport-backend --region="$REGION" \
  --update-env-vars="MAIL_HOST=smtp.gmail.com,MAIL_PORT=587,MAIL_USER=tu-cuenta@gmail.com,MAIL_FROM=tu-cuenta@gmail.com" \
  --update-secrets="MAIL_PASS=nutrisport-mail-pass:latest"
```

Cloud Run permite salir por el puerto 587. Los correos se envían dentro de la petición
(`APP_CORREO_ASYNC_SINCRONO=true`): el registro tarda 1-3 s más, pero el correo no se queda a medias.

### 18.2 Asistente de IA real (cuesta dinero fuera de Google)

Por defecto la IA funciona en **modo simulado** (gratis). El modo real cobra cada mensaje en la API de
Anthropic, aparte de Google Cloud. Si lo activas para la presentación, guarda la clave como secreto y
desactívalo después:

**Dónde:** Git Bash, en cualquier carpeta

```bash
printf '%s' 'TU_CLAVE' | gcloud secrets create nutrisport-ia-api-key --data-file=-
gcloud run services update nutrisport-backend --region="$REGION" \
  --update-env-vars="APP_IA_MODO=real" --update-secrets="IA_API_KEY=nutrisport-ia-api-key:latest"

# Volver al modo simulado
gcloud run services update nutrisport-backend --region="$REGION" --update-env-vars="APP_IA_MODO=simulado"
```

Los límites diarios del backend (`app.ia.limite-mensajes-diario=50`, `app.ia.limite-analisis-diario=20`
por usuario) acotan lo que se puede gastar.

### 18.3 Tareas programadas

Si necesitas una de las tareas (por ejemplo, importar el catálogo de TheMealDB), actívalas un rato con
una instancia encendida y vuelve a apagarlas:

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud run services update nutrisport-backend --region="$REGION" \
  --update-env-vars="APP_TAREAS_ACTIVAS=true" --min-instances=1 --no-cpu-throttling
# … espera a que termine (míralo en el log) y después:
gcloud run services update nutrisport-backend --region="$REGION" \
  --update-env-vars="APP_TAREAS_ACTIVAS=false" --min-instances=0 --cpu-throttling
```

Una hora así cuesta unos céntimos. Dejarlo un mes, unos 40 €: **no lo olvides**. Mientras esté encendido,
Neon tampoco se suspende y gasta horas de su plan gratuito.

---

## 19. Pausar o borrar

| | Pausar | Borrar todo |
|---|---|---|
| Para qué | Dejar de usar la web unas semanas y volver a arrancarla igual | El proyecto ha terminado |
| Datos de la base de datos | Se conservan en Neon | Se pierden (salvo la copia del apartado 15) |
| Volver a arrancar | Dos comandos (19.1) | Repetir la guía desde el apartado 7 |
| Gasto mientras tanto | 0 € o unos céntimos al mes | 0 € |

**MotorLab no se ve afectado** en ningún caso: solo se tocan los recursos que empiezan por `nutrisport`.

### 19.1 Pausar sin borrar nada

**Dónde:** Git Bash, en cualquier carpeta (con las variables del apartado 6.2)

```bash
gcloud run services update nutrisport-frontend --region="$REGION" --scaling=0
gcloud run services update nutrisport-backend --region="$REGION" --scaling=0
```

- **`--scaling=0`** desactiva el servicio: nadie puede arrancarlo desde internet, así que no hay ningún gasto
  aunque alguien visite la URL. Se conservan la URL, la imagen, las variables y los secretos.
- **Neon no necesita nada**: sin conexiones se suspende solo a los 5 minutos y no gasta horas.

Qué se conserva mientras está en pausa:

| Recurso | Coste en pausa |
|---|---|
| Servicios de Cloud Run (URL, variables, secretos) | 0 € (no hay instancias) |
| Base de datos en Neon | 0 € (plan Free; suspendida no gasta horas de cómputo) |
| Imágenes de Artifact Registry | 0 € si entre todas ocupan menos de 0,5 GB; si no, céntimos |
| Fotos en Cloud Storage | 0 € hasta 5 GB |
| Secretos | 0 € hasta 6 versiones activas en total |

Para no pasar de 6 versiones de secretos, destruye las versiones viejas que ya no uses:

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud secrets list
gcloud secrets versions list nutrisport-db-pass
# Destruir una versión vieja (cambia 1 por su número; nunca la última)
gcloud secrets versions destroy 1 --secret=nutrisport-db-pass --quiet
```

**Volver a arrancar:**

**Dónde:** Git Bash, en cualquier carpeta (con las variables del apartado 6.2)

```bash
gcloud run services update nutrisport-backend --region="$REGION" --scaling=auto
gcloud run services update nutrisport-frontend --region="$REGION" --scaling=auto
```

Neon se despierta solo con la primera conexión. Espera 1-2 minutos y repite las pruebas del apartado 13
(define antes `BACKEND_URL` y `FRONTEND_URL` con los comandos de los apartados 11.2 y 12.1).

### 19.2 Borrar todo NutriSport

Haz antes una copia de seguridad (apartado 15).

**Dónde:** Git Bash, en cualquier carpeta (con las variables del apartado 6.2)

```bash
gcloud run services delete nutrisport-frontend --region="$REGION" --quiet
gcloud run services delete nutrisport-backend --region="$REGION" --quiet

gcloud storage rm --recursive "gs://$BUCKET"
gcloud artifacts repositories delete nutrisport --location="$REGION" --quiet
gcloud secrets delete nutrisport-db-pass --quiet
gcloud secrets delete nutrisport-jwt-secret --quiet
gcloud secrets delete nutrisport-hmac-secret --quiet
# Solo si los creaste (apartado 18)
# gcloud secrets delete nutrisport-mail-pass --quiet
# gcloud secrets delete nutrisport-ia-api-key --quiet
```

Para borrar la clave HMAC de NutriSport (la que apuntaste en el apartado 10):

**Dónde:** Git Bash, en cualquier carpeta

```bash
gcloud storage hmac update "$HMAC_ID" --deactivate
gcloud storage hmac delete "$HMAC_ID"
```

**Borrar la base de datos de Neon:**

**Dónde:** navegador (consola de Neon)

1. Abre el proyecto `nutrisport` y ve a **Settings** (abajo del menú del proyecto).
2. Al final de la página, en **Delete project**, pulsa **Delete** y escribe el nombre del proyecto para
   confirmar. Se borran todos los datos y **no se pueden recuperar** (salvo la copia del apartado 15).

Por último, borra `.env.neon` de tu ordenador (tiene la contraseña) y comprueba en **Facturación →
Informes**, uno o dos días después, que el gasto diario es 0 €.
