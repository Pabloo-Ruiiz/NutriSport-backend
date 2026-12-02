package com.nutrisport.catalogo;

import com.nutrisport.catalogo.servicio.TraduccionIngredientesAcceso;
import java.util.Collection;

/** Valores del diccionario para los tests. */
final class TraduccionIngredientesPrueba {

    private TraduccionIngredientesPrueba() {
    }

    static Collection<String> valores() {
        return TraduccionIngredientesAcceso.valores();
    }
}
