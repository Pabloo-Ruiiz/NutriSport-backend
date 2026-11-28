package com.nutrisport.menus.recomendacion;

import com.nutrisport.comidas.entidad.FranjasDelDia;
import com.nutrisport.comidas.entidad.TipoComida;
import com.nutrisport.perfil.servicio.RestriccionesUsuario;
import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Set;
import java.util.UUID;

/**
 * Datos del usuario que el motor necesita para generar sus días (§4.5).
 *
 * @param restricciones    restricciones estrictas (filtro duro); nulas = ninguna
 * @param recetasFavoritas recetas que puntúan como favoritas (−15)
 * @param tiempoMaxMin     tiempo máximo de cocina del perfil en minutos; nulo = sin límite
 * @param comidasPorDia    comidas al día del perfil (3 a 6)
 * @param tiposComida      franjas elegidas en el perfil, tantas como comidas; nulas = las de por defecto
 *                         ({@link FranjasDelDia#porDefecto(int)}). Fijan las franjas y el reparto ({@link RepartoFranjas})
 */
public record ContextoGeneracion(RestriccionesUsuario restricciones, Set<UUID> recetasFavoritas, Integer tiempoMaxMin,
        int comidasPorDia, List<TipoComida> tiposComida) {

    public ContextoGeneracion {
        restricciones = restricciones == null ? RestriccionesUsuario.NINGUNA : restricciones;
        recetasFavoritas = recetasFavoritas == null ? Set.of() : Set.copyOf(recetasFavoritas);
        if (comidasPorDia < RepartoFranjas.MINIMO_COMIDAS || comidasPorDia > RepartoFranjas.MAXIMO_COMIDAS) {
            throw new IllegalArgumentException("Las comidas al día deben estar entre 3 y 6: " + comidasPorDia);
        }
        tiposComida = FranjasDelDia.esValida(tiposComida, comidasPorDia) ? FranjasDelDia.ordenar(tiposComida)
                : FranjasDelDia.porDefecto(comidasPorDia);
    }

    /** Con las franjas por defecto de su número de comidas. */
    public ContextoGeneracion(RestriccionesUsuario restricciones, Set<UUID> recetasFavoritas, Integer tiempoMaxMin,
            int comidasPorDia) {
        this(restricciones, recetasFavoritas, tiempoMaxMin, comidasPorDia, null);
    }

    /** Franja → porcentaje del día, en orden cronológico. */
    public LinkedHashMap<TipoComida, BigDecimal> reparto() {
        return RepartoFranjas.de(tiposComida);
    }

    public boolean esFavorita(UUID recetaId) {
        return recetaId != null && recetasFavoritas.contains(recetaId);
    }
}
