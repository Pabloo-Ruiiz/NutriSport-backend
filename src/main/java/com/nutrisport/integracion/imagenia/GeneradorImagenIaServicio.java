package com.nutrisport.integracion.imagenia;

import java.time.Duration;
import java.util.Locale;
import java.util.Optional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.HttpServerErrorException;
import org.springframework.web.client.ResourceAccessException;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

/**
 * Genera con IA la foto de un plato a partir de su nombre, con Pollinations.ai
 * ({@code GET https://image.pollinations.ai/prompt/{texto}}, gratuito y sin clave). Solo se envía el nombre y la
 * descripción de recetas públicas del catálogo, nunca datos de usuarios.
 * <p>
 * La misma semilla y el mismo texto dan la misma imagen. Con {@code app.imagen-ia.activa=false} (p. ej. en los tests)
 * no llama a nada.
 */
@Service
public class GeneradorImagenIaServicio {

    static final int ANCHO = 1024;
    static final int ALTO = 768;
    /** Una imagen real pesa decenas de KB: menos es una respuesta de error. */
    static final int TAMANO_MINIMO = 5_000;
    static final int LONGITUD_MAXIMA_DESCRIPCION = 180;
    private static final Logger LOG = LoggerFactory.getLogger(GeneradorImagenIaServicio.class);

    private final RestClient cliente;
    private final boolean activa;

    public GeneradorImagenIaServicio(RestClient.Builder constructor,
            @Value("${app.imagen-ia.activa:true}") boolean activa,
            @Value("${app.imagen-ia.base-url:https://image.pollinations.ai}") String baseUrl,
            @Value("${app.imagen-ia.timeout-lectura-ms:90000}") long timeoutLecturaMs) {
        SimpleClientHttpRequestFactory fabrica = new SimpleClientHttpRequestFactory();
        fabrica.setConnectTimeout(Duration.ofSeconds(10));
        fabrica.setReadTimeout(Duration.ofMillis(timeoutLecturaMs));
        this.activa = activa;
        this.cliente = constructor.clone().requestFactory(fabrica).baseUrl(baseUrl.replaceAll("/+$", "")).build();
    }

    public boolean activa() {
        return activa;
    }

    /**
     * Foto generada del plato, o vacío si el servicio falla o no devuelve una imagen.
     *
     * @param nombre      nombre de la receta (en castellano)
     * @param descripcion descripción de la receta, opcional
     * @param semilla     semilla fija para que la imagen sea reproducible
     */
    public Optional<ImagenGenerada> generar(String nombre, String descripcion, long semilla) {
        if (!activa || nombre == null || nombre.isBlank()) {
            return Optional.empty();
        }
        String texto = prompt(nombre, descripcion);
        try {
            byte[] bytes = cliente.get()
                    .uri(uri -> uri.path("/prompt/{texto}")
                            .queryParam("width", ANCHO)
                            .queryParam("height", ALTO)
                            .queryParam("seed", semilla)
                            .queryParam("model", "flux")
                            .queryParam("nologo", true)
                            .queryParam("private", true)
                            .build(texto))
                    .retrieve()
                    .body(byte[].class);
            String tipo = tipoImagen(bytes);
            if (tipo == null) {
                LOG.warn("La IA de imágenes no ha devuelto una imagen válida para «{}»", nombre);
                return Optional.empty();
            }
            return Optional.of(new ImagenGenerada(bytes, tipo));
        } catch (HttpClientErrorException e) {
            if (e.getStatusCode().value() == 402 || e.getStatusCode().value() == 429) {
                LOG.info("Límite del plan gratuito de la IA de imágenes: «{}» se generará en la próxima pasada", nombre);
            } else {
                LOG.warn("No se ha podido generar la imagen de «{}» con IA: {}", nombre, e.getStatusCode());
            }
            return Optional.empty();
        } catch (HttpServerErrorException e) {
            // 502/503/504: el servicio gratuito está saturado en ese momento
            LOG.info("La IA de imágenes está saturada ({}): «{}» se reintentará más tarde", e.getStatusCode().value(),
                    nombre);
            return Optional.empty();
        } catch (ResourceAccessException e) {
            LOG.info("La IA de imágenes no ha respondido a tiempo: «{}» se reintentará más tarde", nombre);
            return Optional.empty();
        } catch (RestClientException e) {
            LOG.warn("No se ha podido generar la imagen de «{}» con IA: {}", nombre, e.getClass().getSimpleName());
            return Optional.empty();
        }
    }

    /**
     * Petición para el modelo: fotografía gastronómica realista del plato. Se quitan los caracteres que romperían la
     * ruta de la URL.
     */
    static String prompt(String nombre, String descripcion) {
        StringBuilder texto = new StringBuilder("Professional realistic food photography of the Spanish recipe \"")
                .append(limpiar(nombre)).append('"');
        if (descripcion != null && !descripcion.isBlank()) {
            String corta = limpiar(descripcion);
            if (corta.length() > LONGITUD_MAXIMA_DESCRIPCION) {
                corta = corta.substring(0, LONGITUD_MAXIMA_DESCRIPCION).replaceAll("\\s+\\S*$", "");
            }
            texto.append(" (").append(corta).append(')');
        }
        return texto.append(", exactly that dish or drink, freshly served and appetizing, natural soft daylight, "
                + "shallow depth of field, high detail, editorial cookbook style, no text, no watermark, no people")
                .toString();
    }

    private static String limpiar(String texto) {
        return texto.replaceAll("[^\\p{L}\\p{N} ,.'-]", " ").replaceAll("\\s+", " ").strip();
    }

    /** "image/jpeg", "image/png" o "image/webp" según los primeros bytes; null si no es una imagen. */
    public static String tipoImagen(byte[] bytes) {
        if (bytes == null || bytes.length < TAMANO_MINIMO) {
            return null;
        }
        if ((bytes[0] & 0xFF) == 0xFF && (bytes[1] & 0xFF) == 0xD8) {
            return "image/jpeg";
        }
        if ((bytes[0] & 0xFF) == 0x89 && bytes[1] == 'P' && bytes[2] == 'N' && bytes[3] == 'G') {
            return "image/png";
        }
        String cabecera = new String(bytes, 0, 12, java.nio.charset.StandardCharsets.ISO_8859_1);
        if (cabecera.startsWith("RIFF") && cabecera.substring(8).toUpperCase(Locale.ROOT).equals("WEBP")) {
            return "image/webp";
        }
        return null;
    }

    /** Bytes de la imagen y su tipo MIME. */
    public record ImagenGenerada(byte[] bytes, String tipo) {
    }
}
