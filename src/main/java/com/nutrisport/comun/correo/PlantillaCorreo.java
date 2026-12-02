package com.nutrisport.comun.correo;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Component;
import org.springframework.web.util.HtmlUtils;

/**
 * Pinta {@code correo/plantilla.html} con un {@link ContenidoCorreo}.
 * <p>
 * Todos los valores se escapan (el nombre lo escribe el usuario) y los huecos {@code {{clave}}} se
 * sustituyen en una sola pasada: un valor que contenga {@code {{enlace}}} se queda como texto y no
 * se vuelve a interpretar.
 */
@Component
public class PlantillaCorreo {

    static final String RUTA = "correo/plantilla.html";
    private static final Pattern HUECO = Pattern.compile("\\{\\{(\\w+)}}");

    private final String plantilla;

    public PlantillaCorreo() {
        try {
            this.plantilla = new ClassPathResource(RUTA).getContentAsString(StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new UncheckedIOException("No se encuentra la plantilla de correo " + RUTA, e);
        }
    }

    public String html(ContenidoCorreo c) {
        Map<String, String> valores = Map.ofEntries(
                Map.entry("preencabezado", c.preencabezado()),
                Map.entry("etiqueta", c.etiqueta()),
                Map.entry("titulo", c.titulo()),
                Map.entry("saludo", c.saludo()),
                Map.entry("parrafo", c.parrafo()),
                Map.entry("boton", c.boton()),
                Map.entry("enlace", c.enlace()),
                Map.entry("detalle", c.detalle()),
                Map.entry("nota", c.nota()),
                Map.entry("motivo", c.motivo()));

        Matcher hueco = HUECO.matcher(plantilla);
        StringBuilder html = new StringBuilder(plantilla.length() + 1024);
        while (hueco.find()) {
            String valor = valores.get(hueco.group(1));
            if (valor == null) {
                throw new IllegalStateException("Hueco sin valor en la plantilla de correo: " + hueco.group(1));
            }
            hueco.appendReplacement(html, Matcher.quoteReplacement(HtmlUtils.htmlEscape(valor, "UTF-8")));
        }
        hueco.appendTail(html);
        return html.toString();
    }
}
