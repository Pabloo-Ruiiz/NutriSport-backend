package com.nutrisport.menus.recomendacion;

import com.nutrisport.comidas.entidad.FranjasDelDia;
import com.nutrisport.comidas.entidad.TipoComida;
import java.math.BigDecimal;
import java.util.EnumMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Reparto de la energía del día entre las franjas según las comidas al día del perfil (§4.5), en el orden en que se
 * comen:
 * <table>
 * <caption>Porcentaje del día por franja</caption>
 * <tr><th>Comidas</th><th>Reparto</th></tr>
 * <tr><td>3</td><td>DESAYUNO 25 · COMIDA 40 · CENA 35</td></tr>
 * <tr><td>4</td><td>DESAYUNO 25 · COMIDA 35 · MERIENDA 15 · CENA 25</td></tr>
 * <tr><td>5</td><td>DESAYUNO 20 · MEDIA_MANANA 10 · COMIDA 30 · MERIENDA 15 · CENA 25</td></tr>
 * <tr><td>6</td><td>como 5 + POST_ENTRENO 10, restado a la comida (COMIDA 20)</td></tr>
 * </table>
 * Los porcentajes de cada reparto suman 100.
 *
 * <p>Si el usuario elige sus franjas en el perfil ({@link #de(List)}) y no son las de por defecto, el día se reparte
 * en proporción a un peso por franja: desayuno 25, almuerzo 10, comida 35, merienda 15, pre-entreno 10,
 * post-entreno 10 y cena 30.
 */
public final class RepartoFranjas {

    public static final int MINIMO_COMIDAS = 3;
    public static final int MAXIMO_COMIDAS = 6;

    private RepartoFranjas() {
    }

    /**
     * @return un mapa nuevo (se puede modificar) de franja → porcentaje del día, en orden cronológico
     * @throws IllegalArgumentException si las comidas al día no están entre 3 y 6
     */
    public static LinkedHashMap<TipoComida, BigDecimal> de(int comidasPorDia) {
        LinkedHashMap<TipoComida, BigDecimal> reparto = new LinkedHashMap<>();
        switch (comidasPorDia) {
            case 3 -> {
                reparto.put(TipoComida.DESAYUNO, pct(25));
                reparto.put(TipoComida.COMIDA, pct(40));
                reparto.put(TipoComida.CENA, pct(35));
            }
            case 4 -> {
                reparto.put(TipoComida.DESAYUNO, pct(25));
                reparto.put(TipoComida.COMIDA, pct(35));
                reparto.put(TipoComida.MERIENDA, pct(15));
                reparto.put(TipoComida.CENA, pct(25));
            }
            case 5 -> {
                reparto.put(TipoComida.DESAYUNO, pct(20));
                reparto.put(TipoComida.MEDIA_MANANA, pct(10));
                reparto.put(TipoComida.COMIDA, pct(30));
                reparto.put(TipoComida.MERIENDA, pct(15));
                reparto.put(TipoComida.CENA, pct(25));
            }
            case 6 -> {
                reparto.put(TipoComida.DESAYUNO, pct(20));
                reparto.put(TipoComida.MEDIA_MANANA, pct(10));
                reparto.put(TipoComida.COMIDA, pct(20));
                reparto.put(TipoComida.MERIENDA, pct(15));
                reparto.put(TipoComida.POST_ENTRENO, pct(10));
                reparto.put(TipoComida.CENA, pct(25));
            }
            default -> throw new IllegalArgumentException(
                    "Las comidas al día deben estar entre " + MINIMO_COMIDAS + " y " + MAXIMO_COMIDAS + ": "
                            + comidasPorDia);
        }
        return reparto;
    }

    /** Peso de cada franja para repartir una selección que no es la de por defecto. */
    private static final Map<TipoComida, Integer> PESOS = new EnumMap<>(Map.of(
            TipoComida.DESAYUNO, 25, TipoComida.MEDIA_MANANA, 10, TipoComida.COMIDA, 35, TipoComida.MERIENDA, 15,
            TipoComida.PRE_ENTRENO, 10, TipoComida.POST_ENTRENO, 10, TipoComida.CENA, 30));

    /**
     * Reparto para las franjas elegidas en el perfil, en el orden del día. Si son las de por defecto de su número,
     * es el mismo de {@link #de(int)}; si no, proporcional a {@link #PESOS} en enteros que suman 100 (el resto del
     * redondeo va a la franja de más peso).
     *
     * @throws IllegalArgumentException si no son de 3 a 6 franjas elegibles distintas
     */
    public static LinkedHashMap<TipoComida, BigDecimal> de(List<TipoComida> tipos) {
        if (tipos == null || !FranjasDelDia.esValida(tipos, tipos.size()) || tipos.size() < MINIMO_COMIDAS
                || tipos.size() > MAXIMO_COMIDAS) {
            throw new IllegalArgumentException("Franjas no válidas: " + tipos);
        }
        List<TipoComida> ordenadas = FranjasDelDia.ordenar(tipos);
        if (ordenadas.equals(FranjasDelDia.porDefecto(ordenadas.size()))) {
            return de(ordenadas.size());
        }
        int total = ordenadas.stream().mapToInt(PESOS::get).sum();
        LinkedHashMap<TipoComida, BigDecimal> reparto = new LinkedHashMap<>();
        int asignado = 0;
        TipoComida mayor = ordenadas.get(0);
        for (TipoComida tipo : ordenadas) {
            int porcentaje = PESOS.get(tipo) * 100 / total;
            reparto.put(tipo, pct(porcentaje));
            asignado += porcentaje;
            if (PESOS.get(tipo) > PESOS.get(mayor)) {
                mayor = tipo;
            }
        }
        reparto.put(mayor, reparto.get(mayor).add(pct(100 - asignado)));
        return reparto;
    }

    private static BigDecimal pct(int valor) {
        return BigDecimal.valueOf(valor);
    }
}
