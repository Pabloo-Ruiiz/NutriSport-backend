package com.nutrisport.recetas;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.nutrisport.IntegracionBase;
import com.nutrisport.catalogo.entidad.Visibilidad;
import com.nutrisport.integracion.imagenia.GeneradorImagenIaServicio;
import com.nutrisport.integracion.imagenia.GeneradorImagenIaServicio.ImagenGenerada;
import com.nutrisport.integracion.pexels.PexelsServicio;
import com.nutrisport.recetas.entidad.EstadoNutricional;
import com.nutrisport.recetas.entidad.OrigenReceta;
import com.nutrisport.recetas.entidad.Receta;
import com.nutrisport.recetas.repositorio.RecetaRepositorio;
import com.nutrisport.recetas.servicio.FotosRecetasServicio;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

/**
 * Imágenes generadas con IA para las recetas del catálogo sin foto (con la IA de imágenes simulada y MinIO real):
 * se guardan, se sirven sin token y las recetas privadas no se envían.
 */
@AutoConfigureMockMvc
class ImagenesIaRecetasIntegracionTest extends IntegracionBase {

    private static final byte[] JPEG = jpeg();

    @MockitoBean
    private PexelsServicio pexels;
    @MockitoBean
    private GeneradorImagenIaServicio imagenIa;

    @Autowired
    private FotosRecetasServicio fotos;
    @Autowired
    private RecetaRepositorio recetaRepositorio;
    @Autowired
    private JdbcTemplate jdbc;
    @Autowired
    private MockMvc mockMvc;

    @BeforeEach
    @AfterEach
    void limpiar() {
        jdbc.execute("TRUNCATE receta, usuario CASCADE");
    }

    @Test
    void lasRecetasDelCatalogoSinFotoRecibenUnaImagenGeneradaQueSeSirveSinToken() throws Exception {
        Receta batido = receta("Batido de fresa", Visibilidad.PUBLICO);
        Receta privada = receta("Tortitas de la abuela Carmen", Visibilidad.PRIVADO);
        when(pexels.configurado()).thenReturn(false);
        when(imagenIa.activa()).thenReturn(true);
        when(imagenIa.generar(eq("Batido de fresa"), any(), anyLong()))
                .thenReturn(Optional.of(new ImagenGenerada(JPEG, "image/jpeg")));

        assertThat(fotos.generarConIa()).isEqualTo(1);

        Receta conImagen = recetaRepositorio.findById(batido.getId()).orElseThrow();
        assertThat(conImagen.getImagenUrl()).startsWith("/api/v1/recetas/" + batido.getId() + "/imagen?v=");
        assertThat(conImagen.getImagenFuente()).isEqualTo(FotosRecetasServicio.FUENTE_IA);
        verify(imagenIa, never()).generar(eq("Tortitas de la abuela Carmen"), any(), anyLong());
        assertThat(recetaRepositorio.findById(privada.getId()).orElseThrow().getImagenUrl()).isNull();

        // La imagen se sirve sin token, con caché
        mockMvc.perform(get("/api/v1/recetas/{id}/imagen", batido.getId()))
                .andExpect(status().isOk())
                .andExpect(content().contentType("image/jpeg"))
                .andExpect(content().bytes(JPEG))
                .andExpect(header().string("Cache-Control", org.hamcrest.Matchers.containsString("max-age")));
        // Una receta sin imagen generada (o privada) no
        mockMvc.perform(get("/api/v1/recetas/{id}/imagen", privada.getId())).andExpect(status().isNotFound());

        // Segunda pasada: ya no queda nada que generar
        assertThat(fotos.generarConIa()).isZero();
    }

    @Test
    void siLaIaFallaConUnaRecetaEsaEsperaYSeSigueConLaSiguiente() {
        Receta chuletas = receta("Chuletas de cordero", Visibilidad.PUBLICO);
        Receta batido = receta("Batido de fresa", Visibilidad.PUBLICO);
        when(imagenIa.activa()).thenReturn(true);
        when(imagenIa.generar(eq("Chuletas de cordero"), any(), anyLong())).thenReturn(Optional.empty());
        when(imagenIa.generar(eq("Batido de fresa"), any(), anyLong()))
                .thenReturn(Optional.of(new ImagenGenerada(JPEG, "image/jpeg")));

        // Una por pasada: primero la más antigua, que falla y se queda sin imagen
        assertThat(fotos.generarConIa()).isZero();
        assertThat(recetaRepositorio.findById(chuletas.getId()).orElseThrow().getImagenUrl()).isNull();

        // En la siguiente pasada no se vuelve a intentar con ella, sino con la siguiente
        assertThat(fotos.generarConIa()).isEqualTo(1);
        assertThat(recetaRepositorio.findById(batido.getId()).orElseThrow().getImagenUrl()).isNotNull();
        verify(imagenIa, org.mockito.Mockito.times(1)).generar(eq("Chuletas de cordero"), any(), anyLong());
    }

    private Receta receta(String nombre, Visibilidad visibilidad) {
        Receta receta = new Receta();
        receta.setOrigen(OrigenReceta.PROPIA);
        receta.setNombre(nombre);
        receta.setVisibilidad(visibilidad);
        if (visibilidad == Visibilidad.PRIVADO) {
            receta.setPropietario(crearUsuarioYToken().usuario());
        }
        receta.setPublicada(visibilidad == Visibilidad.PUBLICO);
        receta.setFranjasAptas(List.of("COMIDA"));
        receta.setEstadoNutricional(EstadoNutricional.INCOMPLETO);
        return recetaRepositorio.saveAndFlush(receta);
    }

    private static byte[] jpeg() {
        byte[] bytes = new byte[8_000];
        Arrays.fill(bytes, (byte) 7);
        bytes[0] = (byte) 0xFF;
        bytes[1] = (byte) 0xD8;
        return bytes;
    }
}
