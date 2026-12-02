package com.nutrisport.catalogo;

import static org.assertj.core.api.Assertions.assertThat;

import com.nutrisport.catalogo.servicio.TraduccionIngredientes;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.Set;
import java.util.stream.Collectors;
import org.junit.jupiter.api.Test;

/** Ingredientes de TheMealDB (en inglés) → alimentos del catálogo (en castellano). */
class TraduccionIngredientesTest {

    @Test
    void traduceLosNombresHabitualesConDescriptoresYPlurales() {
        assertThat(TraduccionIngredientes.traducir("Chicken Breast")).first().isEqualTo("Pechuga de pollo cruda");
        assertThat(TraduccionIngredientes.traducir("Red Onions")).first().isEqualTo("Cebolla");
        assertThat(TraduccionIngredientes.traducir("Chopped Tomatoes")).first()
                .isEqualTo("Tomate triturado en conserva");
        assertThat(TraduccionIngredientes.traducir("Garlic Clove")).first().isEqualTo("Ajo");
        assertThat(TraduccionIngredientes.traducir("Extra Virgin Olive Oil")).first()
                .isEqualTo("Aceite de oliva virgen extra");
        assertThat(TraduccionIngredientes.traducir("Large Free Range Eggs")).first().isEqualTo("Huevo crudo");
        assertThat(TraduccionIngredientes.traducir("Basmati Rice")).first().isEqualTo("Arroz blanco crudo");
    }

    @Test
    void noTraducePorLaUltimaPalabraLoQueEsOtraCosa() {
        assertThat(TraduccionIngredientes.traducir("Coconut Milk")).isEmpty();
        assertThat(TraduccionIngredientes.traducir("Fish Sauce")).isEmpty();
        assertThat(TraduccionIngredientes.traducir("Cumin")).isEmpty();
        assertThat(TraduccionIngredientes.traducir("")).isEmpty();
    }

    @Test
    void cadaTraduccionApuntaAUnAlimentoDelCatalogo() throws IOException {
        Set<String> catalogo;
        try (InputStream csv = getClass().getResourceAsStream("/datos/alimentos_desarrollo.csv")) {
            assertThat(csv).isNotNull();
            catalogo = Arrays.stream(new String(csv.readAllBytes(), StandardCharsets.UTF_8).split("\\R"))
                    .skip(1)
                    .map(linea -> linea.split(";", 2)[0])
                    .collect(Collectors.toSet());
        }
        Set<String> nombres = Set.copyOf(TraduccionIngredientesPrueba.valores());
        assertThat(catalogo).containsAll(nombres);
    }
}
