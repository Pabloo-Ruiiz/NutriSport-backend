package com.nutrisport.comidas.entidad;

import java.util.Collection;
import java.util.List;

/**
 * Comidas del día que el usuario puede elegir en su perfil (Desayuno, Almuerzo, Comida, Merienda, Cena,
 * Pre-entreno y Post-entreno) y su orden en el día. "Almuerzo" es {@link TipoComida#MEDIA_MANANA}.
 * {@link TipoComida#OTRO} no es una franja elegible.
 */
public final class FranjasDelDia {

    /** Orden en el día de las franjas elegibles. */
    public static final List<TipoComida> ORDEN = List.of(TipoComida.DESAYUNO, TipoComida.MEDIA_MANANA,
            TipoComida.COMIDA, TipoComida.MERIENDA, TipoComida.PRE_ENTRENO, TipoComida.POST_ENTRENO, TipoComida.CENA);

    private FranjasDelDia() {
    }

    /**
     * Franjas por defecto para un número de comidas: las de siempre (perfiles anteriores a poder elegirlas).
     * 3: desayuno, comida y cena · 4: + merienda · 5: + almuerzo · 6: + post-entreno.
     *
     * @throws IllegalArgumentException si no está entre 3 y 6
     */
    public static List<TipoComida> porDefecto(int comidasPorDia) {
        return switch (comidasPorDia) {
            case 3 -> List.of(TipoComida.DESAYUNO, TipoComida.COMIDA, TipoComida.CENA);
            case 4 -> List.of(TipoComida.DESAYUNO, TipoComida.COMIDA, TipoComida.MERIENDA, TipoComida.CENA);
            case 5 -> List.of(TipoComida.DESAYUNO, TipoComida.MEDIA_MANANA, TipoComida.COMIDA, TipoComida.MERIENDA,
                    TipoComida.CENA);
            case 6 -> List.of(TipoComida.DESAYUNO, TipoComida.MEDIA_MANANA, TipoComida.COMIDA, TipoComida.MERIENDA,
                    TipoComida.POST_ENTRENO, TipoComida.CENA);
            default -> throw new IllegalArgumentException("Las comidas al día deben estar entre 3 y 6: " + comidasPorDia);
        };
    }

    /** Las franjas sin repetir y en el orden del día. */
    public static List<TipoComida> ordenar(Collection<TipoComida> tipos) {
        return ORDEN.stream().filter(tipos::contains).toList();
    }

    /** Si la selección es válida para ese número de comidas: tantas franjas elegibles distintas como comidas. */
    public static boolean esValida(Collection<TipoComida> tipos, int comidasPorDia) {
        return tipos != null && tipos.size() == comidasPorDia && ORDEN.containsAll(tipos)
                && tipos.stream().distinct().count() == tipos.size();
    }
}
