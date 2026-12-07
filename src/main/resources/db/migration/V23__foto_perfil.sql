-- V23: foto de perfil de la cuenta (una por usuario). Va en su propia tabla para que los listados de
-- usuarios no carguen la imagen; se borra con la cuenta.
CREATE TABLE usuario_foto (
    id             uuid        NOT NULL,
    usuario_id     uuid        NOT NULL,
    tipo_mime      varchar(20) NOT NULL,
    imagen         bytea       NOT NULL,
    creado_en      timestamptz NOT NULL,
    actualizado_en timestamptz NOT NULL,
    CONSTRAINT pk_usuario_foto PRIMARY KEY (id),
    CONSTRAINT uk_usuario_foto_usuario UNIQUE (usuario_id),
    CONSTRAINT fk_usuario_foto_usuario FOREIGN KEY (usuario_id) REFERENCES usuario (id) ON DELETE CASCADE,
    CONSTRAINT ck_usuario_foto_tipo CHECK (tipo_mime IN ('image/jpeg', 'image/png', 'image/webp'))
);

COMMENT ON TABLE usuario_foto IS
    'Foto de perfil de la cuenta (imagen cuadrada pequeña). La ven el propio usuario y los administradores.';
