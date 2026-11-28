-- Más opciones de preferencias alimentarias (paso «Tu alimentación» y Mi perfil):
-- - Intolerancias: gluten/celiaquía (se filtra como el alérgeno GLUTEN), fructosa, sorbitol e histamina.
-- - Dietas: mediterránea, omnívora, flexitariana, alta en proteínas, paleo y personalizada.
-- - detalle: texto libre para una alergia o intolerancia que no está en la lista (sin código) y para la
--   descripción de la dieta personalizada. Lo que no se puede filtrar se guarda como PREFERENCIA (lo
--   comprueba el servicio).
-- Las filas existentes siguen siendo válidas: todas tienen su código y detalle nulo.

ALTER TABLE preferencia_alimentaria
    ADD COLUMN detalle varchar(80) NULL;

ALTER TABLE preferencia_alimentaria
    DROP CONSTRAINT ck_preferencia_alimentaria_intolerancia,
    DROP CONSTRAINT ck_preferencia_alimentaria_dieta,
    DROP CONSTRAINT ck_preferencia_alimentaria_coherencia;

ALTER TABLE preferencia_alimentaria
    ADD CONSTRAINT ck_preferencia_alimentaria_intolerancia
        CHECK (intolerancia IN ('LACTOSA', 'GLUTEN', 'FRUCTOSA', 'SORBITOL', 'HISTAMINA')),
    ADD CONSTRAINT ck_preferencia_alimentaria_dieta
        CHECK (dieta IN ('VEGETARIANA', 'VEGANA', 'PESCETARIANA', 'HALAL', 'KOSHER', 'MEDITERRANEA', 'OMNIVORA',
                         'FLEXITARIANA', 'ALTA_PROTEINA', 'PALEO', 'PERSONALIZADA')),
    ADD CONSTRAINT ck_preferencia_alimentaria_detalle
        CHECK (detalle IS NULL OR length(btrim(detalle)) BETWEEN 1 AND 80),
    ADD CONSTRAINT ck_preferencia_alimentaria_coherencia CHECK (
        (tipo = 'ALERGIA' AND ((alergeno IS NOT NULL) <> (detalle IS NOT NULL)))
        OR (tipo = 'INTOLERANCIA' AND ((intolerancia IS NOT NULL) <> (detalle IS NOT NULL)))
        OR (tipo = 'DIETA' AND dieta IS NOT NULL AND (detalle IS NULL OR dieta = 'PERSONALIZADA'))
        OR (tipo IN ('RECHAZO', 'FAVORITO') AND detalle IS NULL
            AND (alimento_id IS NOT NULL OR categoria_id IS NOT NULL))
    );
