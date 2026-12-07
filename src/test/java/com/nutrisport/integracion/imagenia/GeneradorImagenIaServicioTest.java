package com.nutrisport.integracion.imagenia;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.web.client.RestClient;

class GeneradorImagenIaServicioTest {

    @Test
    void elPromptPideUnaFotoRealistaDelPlatoSinCaracteresQueRompanLaUrl() {
        String prompt = GeneradorImagenIaServicio.prompt("Batido de fresa / plátano?", "Con leche #fría y avena.");
        assertThat(prompt)
                .startsWith("Professional realistic food photography of the Spanish recipe \"Batido de fresa plátano\"")
                .contains("(Con leche fría y avena.)")
                .contains("no text")
                .doesNotContain("/", "?", "#");
        assertThat(GeneradorImagenIaServicio.prompt("Hummus", null)).doesNotContain("(");
    }

    @Test
    void reconoceJpegPngYWebpYDescartaLoDemas() {
        assertThat(GeneradorImagenIaServicio.tipoImagen(conCabecera(0xFF, 0xD8))).isEqualTo("image/jpeg");
        assertThat(GeneradorImagenIaServicio.tipoImagen(conCabecera(0x89, 'P', 'N', 'G'))).isEqualTo("image/png");
        assertThat(GeneradorImagenIaServicio.tipoImagen(conCabecera('R', 'I', 'F', 'F', 0, 0, 0, 0, 'W', 'E', 'B', 'P')))
                .isEqualTo("image/webp");
        assertThat(GeneradorImagenIaServicio.tipoImagen(conCabecera('<', 'h', 't', 'm', 'l'))).isNull();
        assertThat(GeneradorImagenIaServicio.tipoImagen(new byte[] {(byte) 0xFF, (byte) 0xD8})).isNull();
        assertThat(GeneradorImagenIaServicio.tipoImagen(null)).isNull();
    }

    @Test
    void desactivadaNoLlamaANada() {
        GeneradorImagenIaServicio servicio = new GeneradorImagenIaServicio(RestClient.builder(), false,
                "http://localhost:1", 1000);
        assertThat(servicio.activa()).isFalse();
        assertThat(servicio.generar("Batido de fresa", null, 1)).isEmpty();
    }

    private static byte[] conCabecera(int... inicio) {
        byte[] bytes = new byte[GeneradorImagenIaServicio.TAMANO_MINIMO];
        for (int i = 0; i < inicio.length; i++) {
            bytes[i] = (byte) inicio[i];
        }
        return bytes;
    }
}
