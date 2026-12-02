package com.nutrisport.recetas.servicio;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * Catálogo de recetas: a los 30 s de arrancar y después cada día, recalcula las de TheMealDB pendientes y después
 * importa las que falten ({@link CatalogoRecetasServicio}). Con {@code app.recetas.importar-themealdb=false} solo
 * recalcula.
 */
@Component
public class CatalogoRecetasTarea {

    private final CatalogoRecetasServicio catalogo;

    public CatalogoRecetasTarea(CatalogoRecetasServicio catalogo) {
        this.catalogo = catalogo;
    }

    @Scheduled(initialDelay = 30_000, fixedDelay = 86_400_000)
    public void mantener() {
        catalogo.recalcularPendientes();
        catalogo.importarTheMealDb();
    }
}
