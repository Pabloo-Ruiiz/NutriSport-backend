package com.nutrisport.recetas;

import static org.assertj.core.api.Assertions.assertThat;

import com.nutrisport.recetas.servicio.FotosRecetasServicioPrueba;
import org.junit.jupiter.api.Test;

/** Consultas que se envían a Pexels por receta: el nombre y el plato principal (lo que va antes de " con "). */
class FotosRecetasServicioTest {

    @Test
    void lasConsultasSonElNombreYElPlatoPrincipal() {
        assertThat(FotosRecetasServicioPrueba.consultas("Pollo a la plancha con arroz y brócoli"))
                .containsExactly("Pollo a la plancha con arroz y brócoli", "Pollo a la plancha");
        assertThat(FotosRecetasServicioPrueba.consultas("Hummus")).containsExactly("Hummus");
        assertThat(FotosRecetasServicioPrueba.consultas("  ")).isEmpty();
    }
}
