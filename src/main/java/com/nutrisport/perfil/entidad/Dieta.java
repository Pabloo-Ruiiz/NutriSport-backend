package com.nutrisport.perfil.entidad;

/**
 * Dieta del usuario (CHECK ck_preferencia_alimentaria_dieta de V20). No hay dietas "sin gluten" ni
 * "sin lactosa": son alergias o intolerancias.
 */
public enum Dieta {
    VEGETARIANA,
    VEGANA,
    PESCETARIANA,
    /** Solo como preferencia blanda. */
    HALAL,
    /** Solo como preferencia blanda. */
    KOSHER,
    MEDITERRANEA,
    OMNIVORA,
    FLEXITARIANA,
    ALTA_PROTEINA,
    PALEO,
    /** Con su descripción en {@code detalle}. */
    PERSONALIZADA;

    /** Las que se comprueban con los datos de alimentos y recetas; el resto solo se admiten como PREFERENCIA. */
    public boolean seFiltra() {
        return this == VEGETARIANA || this == VEGANA || this == PESCETARIANA;
    }
}
