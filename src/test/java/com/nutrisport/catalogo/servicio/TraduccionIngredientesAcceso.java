package com.nutrisport.catalogo.servicio;

import java.util.Collection;

/** Acceso de los tests al diccionario (visible solo en el paquete). */
public final class TraduccionIngredientesAcceso {

    private TraduccionIngredientesAcceso() {
    }

    public static Collection<String> valores() {
        return TraduccionIngredientes.DICCIONARIO.values();
    }
}
