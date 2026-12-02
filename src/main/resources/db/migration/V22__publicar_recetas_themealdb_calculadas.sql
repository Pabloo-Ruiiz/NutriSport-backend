-- Las recetas de TheMealDB se importaban sin publicar y no aparecían en el catálogo ni se podían añadir a comidas
-- y menús. Desde ahora se publican al importarlas si su cálculo es COMPLETO o APROXIMADO; esto publica, una sola
-- vez, las que ya estaban importadas y calculadas. Las INCOMPLETO las recalcula y publica la tarea del catálogo.
UPDATE receta
   SET publicada = true
 WHERE origen = 'THEMEALDB'
   AND publicada = false
   AND estado_nutricional IN ('COMPLETO', 'APROXIMADO');
