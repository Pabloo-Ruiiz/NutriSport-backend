package com.nutrisport.recetas.servicio;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * Fotos para las recetas públicas sin imagen. Busca en Pexels (con {@code PEXELS_API_KEY}) al minuto de arrancar y
 * después cada hora, y genera con IA una imagen por minuto para las del catálogo de NutriSport que sigan sin foto (el
 * plan gratuito de Pollinations permite una cada 45 s). Sin recetas pendientes, la pasada de IA es solo una consulta.
 */
@Component
public class FotosRecetasTarea {

    private final FotosRecetasServicio fotos;

    public FotosRecetasTarea(FotosRecetasServicio fotos) {
        this.fotos = fotos;
    }

    @Scheduled(initialDelay = 60_000, fixedDelay = 3_600_000)
    public void completar() {
        fotos.completarPendientes();
    }

    @Scheduled(initialDelay = 90_000, fixedDelay = 60_000)
    public void generarConIa() {
        fotos.generarConIa();
    }
}
