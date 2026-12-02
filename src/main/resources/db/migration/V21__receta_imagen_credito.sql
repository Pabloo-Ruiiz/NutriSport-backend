-- Fotos reales de las recetas sin imagen (Pexels): autoría y si ya se buscó, para no repetir la búsqueda.
ALTER TABLE receta
    ADD COLUMN imagen_autor     varchar(120) NULL,
    ADD COLUMN imagen_autor_url varchar(300) NULL,
    ADD COLUMN imagen_fuente    varchar(20)  NULL,
    ADD COLUMN imagen_fuente_url varchar(300) NULL,
    ADD COLUMN imagen_buscada   boolean      NOT NULL DEFAULT false;

COMMENT ON COLUMN receta.imagen_autor IS 'Autor de la foto (p. ej. fotógrafo de Pexels); nulo si es de TheMealDB o propia';
COMMENT ON COLUMN receta.imagen_fuente IS 'PEXELS si la foto viene del banco de fotos';
COMMENT ON COLUMN receta.imagen_buscada IS 'true si ya se buscó una foto para la receta (haya o no resultado)';
