package com.nutrisport.integracion.pexels;

import com.nutrisport.integracion.comun.EstadoProveedor;
import com.nutrisport.integracion.comun.IntegracionProperties;
import com.nutrisport.integracion.comun.LimitadorProveedor;
import com.nutrisport.integracion.comun.LlamadaProveedor;
import com.nutrisport.integracion.comun.OperacionProveedor;
import com.nutrisport.integracion.comun.ProveedorExterno;
import java.time.Clock;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

/**
 * Cliente de Pexels (https://www.pexels.com/api/documentation/): busca una foto apaisada de un plato por texto
 * ({@code GET /search?query=&orientation=landscape&locale=es-ES}). La clave va en la cabecera Authorization. Sin
 * clave no está configurado y no llama a nada.
 * <p>
 * Las reglas de cada llamada (cupo de 200/h, disponibilidad, reintento, caídas) son las comunes de
 * {@link LlamadaProveedor}; si no se puede llamar, lanza {@code ProveedorNoDisponibleException}.
 */
@Service
public class PexelsServicio {

    static final int RESULTADOS = 5;
    static final int LONGITUD_MAXIMA = 100;

    private final RestClient cliente;
    private final boolean configurado;
    private final LlamadaProveedor llamada;

    @Autowired
    public PexelsServicio(RestClient.Builder constructor, IntegracionProperties propiedades,
            LimitadorProveedor limitador, EstadoProveedor estadoProveedor, Clock reloj) {
        this(constructor, propiedades, limitador, estadoProveedor, reloj, LlamadaProveedor.ESPERA_REINTENTO);
    }

    PexelsServicio(RestClient.Builder constructor, IntegracionProperties propiedades, LimitadorProveedor limitador,
            EstadoProveedor estadoProveedor, Clock reloj, Duration esperaReintento) {
        IntegracionProperties.Proveedor pexels = propiedades.de(ProveedorExterno.PEXELS);
        this.llamada = new LlamadaProveedor(ProveedorExterno.PEXELS, limitador, estadoProveedor, reloj,
                esperaReintento);
        this.configurado = pexels.baseUrl() != null && pexels.apiKey() != null;
        RestClient.Builder constructorCliente = constructor.clone()
                .requestFactory(LlamadaProveedor.fabricaConTimeouts(pexels));
        if (configurado) {
            constructorCliente.baseUrl(pexels.baseUrl().replaceAll("/+$", ""))
                    .defaultHeader(HttpHeaders.AUTHORIZATION, pexels.apiKey());
        }
        this.cliente = constructorCliente.build();
    }

    /** Si hay clave: sin ella no se busca nada. */
    public boolean configurado() {
        return configurado;
    }

    /** La primera foto apaisada para el texto (en castellano), o vacío si no hay ninguna. */
    public Optional<FotoExternaDto> buscarFoto(String texto) {
        if (!configurado) {
            throw llamada.sinConfiguracion("la clave de Pexels (PEXELS_API_KEY)");
        }
        String limpio = texto == null ? "" : texto.strip();
        if (limpio.isEmpty()) {
            return Optional.empty();
        }
        String consulta = limpio.length() > LONGITUD_MAXIMA ? limpio.substring(0, LONGITUD_MAXIMA) : limpio;
        Map<String, Object> cuerpo = llamada.obtener(OperacionProveedor.BUSQUEDA, cliente, uri -> uri
                .path("/search")
                .queryParam("query", "{q}")
                .queryParam("per_page", RESULTADOS)
                .queryParam("orientation", "landscape")
                .queryParam("locale", "es-ES")
                .build(consulta));
        return cuerpo == null ? Optional.empty() : primeraFoto(cuerpo);
    }

    @SuppressWarnings("unchecked")
    static Optional<FotoExternaDto> primeraFoto(Map<String, Object> cuerpo) {
        if (!(cuerpo.get("photos") instanceof List<?> fotos)) {
            return Optional.empty();
        }
        for (Object elemento : fotos) {
            if (!(elemento instanceof Map<?, ?> foto) || !(foto.get("src") instanceof Map<?, ?> src)) {
                continue;
            }
            Object url = src.get("landscape") != null ? src.get("landscape") : src.get("large");
            if (url instanceof String texto && texto.startsWith("https://")) {
                return Optional.of(new FotoExternaDto(texto, texto(foto.get("photographer")),
                        texto(foto.get("photographer_url")), texto(foto.get("url"))));
            }
        }
        return Optional.empty();
    }

    private static String texto(Object valor) {
        return valor instanceof String texto && !texto.isBlank() ? texto.strip() : null;
    }
}
