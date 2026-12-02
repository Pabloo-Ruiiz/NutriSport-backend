package com.nutrisport.recetas.servicio;

import java.util.List;

/** Acceso de los tests a lo que es del paquete en FotosRecetasServicio. */
public final class FotosRecetasServicioPrueba {

    private FotosRecetasServicioPrueba() {
    }

    public static List<String> consultas(String nombre) {
        return FotosRecetasServicio.consultas(nombre);
    }
}
