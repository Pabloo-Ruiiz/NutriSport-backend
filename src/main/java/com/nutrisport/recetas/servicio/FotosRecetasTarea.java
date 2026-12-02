package com.nutrisport.recetas.servicio;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * Busca fotos reales (Pexels) para las recetas públicas sin imagen: al minuto de arrancar y después cada hora, como
 * mucho {@link FotosRecetasServicio#POR_PASADA} recetas por pasada. Sin {@code PEXELS_API_KEY} no hace nada.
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
}
