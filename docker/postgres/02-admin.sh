#!/bin/sh
# Crea el administrador de NutriSport la primera vez que arranca la base de datos.
#
# La imagen oficial de postgres ejecuta este script (después de 01-nutrisport.sql) solo cuando el volumen de
# datos está vacío. Lee ADMIN_EMAIL y ADMIN_PASS del entorno del contenedor: la contraseña nunca está en la
# imagen. Se guarda cifrada con BCrypt (pgcrypto), el mismo formato que usa Spring Security
# (BCryptPasswordEncoder acepta los hash $2a$ que genera pgcrypto).
#
# El usuario queda igual que el que crea el backend en local (InicializadorAdmin): roles ADMIN y DEPORTISTA,
# email ya verificado y consentimiento de datos de salud aceptado con la versión CONSENTIMIENTO_VERSION
# (por defecto la de app.consentimiento.version en application.properties).
set -e

if [ -z "${ADMIN_EMAIL:-}" ] || [ -z "${ADMIN_PASS:-}" ]; then
    echo "ADMIN_EMAIL o ADMIN_PASS vacíos: no se crea el administrador"
    exit 0
fi

psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" \
    -v email="$ADMIN_EMAIL" -v pass="$ADMIN_PASS" -v version="${CONSENTIMIENTO_VERSION:-2026-11}" <<'EOSQL'
CREATE EXTENSION IF NOT EXISTS pgcrypto;

WITH nuevo AS (
    INSERT INTO usuario (id, email, password_hash, nombre, estado, email_verificado_en,
                         mayor_edad_declarada_en, consentimiento_salud_en, consentimiento_salud_version,
                         creado_en, actualizado_en)
    VALUES (gen_random_uuid(), lower(trim(:'email')), crypt(:'pass', gen_salt('bf', 12)), 'Administrador',
            'ACTIVO', now(), now(), now(), :'version', now(), now())
    ON CONFLICT (email) DO NOTHING
    RETURNING id
)
INSERT INTO usuario_rol (usuario_id, rol)
SELECT nuevo.id, roles.rol FROM nuevo CROSS JOIN (VALUES ('ADMIN'), ('DEPORTISTA')) AS roles(rol);
EOSQL

echo "Administrador creado: $ADMIN_EMAIL"
