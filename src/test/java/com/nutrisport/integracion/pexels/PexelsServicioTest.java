package com.nutrisport.integracion.pexels;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.nutrisport.comun.excepcion.ProveedorNoDisponibleException;
import com.nutrisport.integracion.ServidorHttpFalso;
import com.nutrisport.integracion.ServidorHttpFalso.Peticion;
import com.nutrisport.integracion.ServidorHttpFalso.Respuesta;
import com.nutrisport.integracion.comun.EstadoProveedor;
import com.nutrisport.integracion.comun.IntegracionProperties;
import com.nutrisport.integracion.comun.LimitadorProveedor;
import java.time.Clock;
import java.time.Duration;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.web.client.RestClient;

/** Cliente de Pexels contra un servidor HTTP local: búsqueda con la clave en la cabecera y primera foto. */
class PexelsServicioTest {

    private final ServidorHttpFalso servidor = new ServidorHttpFalso();
    private final EstadoProveedor estado = new EstadoProveedor(Clock.systemUTC());

    @AfterEach
    void cerrar() {
        servidor.close();
    }

    @Test
    void buscaEnCastellanoConLaClaveEnLaCabeceraYDevuelveLaPrimeraFotoApaisada() {
        servidor.encolar(Respuesta.json("""
                {"photos": [
                  {"url": "https://www.pexels.com/photo/1/", "photographer": "Ana Foto",
                   "photographer_url": "https://www.pexels.com/@ana",
                   "src": {"landscape": "https://images.pexels.com/photos/1/l.jpeg", "large": "https://x/1.jpeg"}},
                  {"url": "https://www.pexels.com/photo/2/", "src": {"large": "https://images.pexels.com/2.jpeg"}}
                ]}"""));

        FotoExternaDto foto = servicio("clave-secreta").buscarFoto("Pollo a la plancha con arroz").orElseThrow();

        assertThat(foto).isEqualTo(new FotoExternaDto("https://images.pexels.com/photos/1/l.jpeg", "Ana Foto",
                "https://www.pexels.com/@ana", "https://www.pexels.com/photo/1/"));
        Peticion peticion = servidor.recibidas().get(0);
        assertThat(peticion.ruta()).isEqualTo("/v1/search");
        assertThat(peticion.parametro("query")).isEqualTo("Pollo a la plancha con arroz");
        assertThat(peticion.parametro("locale")).isEqualTo("es-ES");
        assertThat(peticion.parametro("orientation")).isEqualTo("landscape");
        assertThat(peticion.cabecera("Authorization")).isEqualTo("clave-secreta");
    }

    @Test
    void sinFotosDevuelveVacio() {
        servidor.encolar(Respuesta.json("{\"photos\": []}"));
        assertThat(servicio("clave").buscarFoto("Plato rarísimo")).isEmpty();
    }

    @Test
    void sinClaveNoEstaConfiguradoYNoLlama() {
        PexelsServicio sinClave = servicio(null);
        assertThat(sinClave.configurado()).isFalse();
        assertThatThrownBy(() -> sinClave.buscarFoto("Pollo")).isInstanceOf(ProveedorNoDisponibleException.class);
        assertThat(servidor.recibidas()).isEmpty();
    }

    private PexelsServicio servicio(String clave) {
        IntegracionProperties propiedades = new IntegracionProperties(null, null, null,
                new IntegracionProperties.Proveedor(servidor.url() + "/v1", null, null, null, null, clave, 1000, 300));
        return new PexelsServicio(RestClient.builder(), propiedades, new LimitadorProveedor(), estado,
                Clock.systemUTC(), Duration.ZERO);
    }
}
