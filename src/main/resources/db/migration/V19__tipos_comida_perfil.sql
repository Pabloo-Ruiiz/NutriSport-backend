-- Comidas del día que elige el usuario en su perfil (tantas como comidas_por_dia). Las usan el panel
-- ("Comidas de hoy") y el planificador para sus franjas y el reparto de energía y macros.
-- Los perfiles existentes reciben las franjas por defecto de su número de comidas (las mismas que el
-- planificador usaba hasta ahora), así nada cambia para ellos hasta que las editen.

CREATE TABLE perfil_deportivo_tipo_comida (
    perfil_id   uuid        NOT NULL,
    tipo_comida varchar(15) NOT NULL,
    CONSTRAINT pk_perfil_deportivo_tipo_comida PRIMARY KEY (perfil_id, tipo_comida),
    CONSTRAINT fk_perfil_deportivo_tipo_comida_perfil
        FOREIGN KEY (perfil_id) REFERENCES perfil_deportivo (id) ON DELETE CASCADE,
    CONSTRAINT ck_perfil_deportivo_tipo_comida CHECK (tipo_comida IN
        ('DESAYUNO', 'MEDIA_MANANA', 'COMIDA', 'MERIENDA', 'PRE_ENTRENO', 'POST_ENTRENO', 'CENA'))
);

COMMENT ON TABLE perfil_deportivo_tipo_comida IS
    'Franjas de comida elegidas en el perfil (MEDIA_MANANA = almuerzo). Sin filas: las de por defecto de comidas_por_dia.';

INSERT INTO perfil_deportivo_tipo_comida (perfil_id, tipo_comida)
SELECT p.id, f.tipo_comida
FROM perfil_deportivo p
JOIN (VALUES
    (3, 'DESAYUNO'), (3, 'COMIDA'), (3, 'CENA'),
    (4, 'DESAYUNO'), (4, 'COMIDA'), (4, 'MERIENDA'), (4, 'CENA'),
    (5, 'DESAYUNO'), (5, 'MEDIA_MANANA'), (5, 'COMIDA'), (5, 'MERIENDA'), (5, 'CENA'),
    (6, 'DESAYUNO'), (6, 'MEDIA_MANANA'), (6, 'COMIDA'), (6, 'MERIENDA'), (6, 'POST_ENTRENO'), (6, 'CENA')
) AS f (comidas, tipo_comida) ON f.comidas = p.comidas_por_dia;
