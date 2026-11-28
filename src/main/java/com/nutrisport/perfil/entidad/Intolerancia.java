package com.nutrisport.perfil.entidad;

/**
 * Intolerancia alimentaria (CHECK ck_preferencia_alimentaria_intolerancia de V20). Solo LACTOSA y GLUTEN se pueden
 * filtrar con los datos de los alimentos y las recetas; el resto se guardan como preferencia.
 */
public enum Intolerancia {
    LACTOSA,
    /** Gluten o celiaquía: se filtra como el alérgeno GLUTEN. */
    GLUTEN,
    FRUCTOSA,
    SORBITOL,
    HISTAMINA;

    /** Si se puede comprobar con los datos de alimentos y recetas (y, por tanto, ser ESTRICTA). */
    public boolean seFiltra() {
        return this == LACTOSA || this == GLUTEN;
    }
}
