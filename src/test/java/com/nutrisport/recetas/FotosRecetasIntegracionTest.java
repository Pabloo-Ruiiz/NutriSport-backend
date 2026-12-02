package com.nutrisport.recetas;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.nutrisport.IntegracionBase;
import com.nutrisport.catalogo.entidad.Visibilidad;
import com.nutrisport.integracion.pexels.FotoExternaDto;
import com.nutrisport.integracion.pexels.PexelsServicio;
import com.nutrisport.recetas.entidad.EstadoNutricional;
import com.nutrisport.recetas.entidad.OrigenReceta;
import com.nutrisport.recetas.entidad.Receta;
import com.nutrisport.recetas.repositorio.RecetaRepositorio;
import com.nutrisport.recetas.servicio.FotosRecetasServicio;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.bean.override.mockito.MockitoBean;

/**
 * Fotos reales para las recetas sin imagen: solo las públicas (el nombre de una privada no sale de la aplicación),
 * una sola búsqueda por receta y con la autoría guardada.
 */
class FotosRecetasIntegracionTest extends IntegracionBase {

    private static final FotoExternaDto FOTO = new FotoExternaDto("https://images.pexels.com/photos/1/l.jpeg",
            "Ana Foto", "https://www.pexels.com/@ana", "https://www.pexels.com/photo/1/");

    @MockitoBean
    private PexelsServicio pexels;

    private final FotosRecetasServicio fotos;
    private final RecetaRepositorio recetaRepositorio;
    private final JdbcTemplate jdbc;

    @Autowired
    FotosRecetasIntegracionTest(FotosRecetasServicio fotos, RecetaRepositorio recetaRepositorio, JdbcTemplate jdbc) {
        this.fotos = fotos;
        this.recetaRepositorio = recetaRepositorio;
        this.jdbc = jdbc;
    }

    @BeforeEach
    @AfterEach
    void limpiar() {
        jdbc.execute("TRUNCATE receta, usuario CASCADE");
    }

    @Test
    void lasPublicasSinImagenRecibenUnaFotoConSuAutoriaYLasPrivadasNoSeEnvian() {
        Receta publica = receta("Pollo a la plancha con arroz", Visibilidad.PUBLICO);
        Receta sinResultado = receta("Plato rarísimo", Visibilidad.PUBLICO);
        Receta privada = receta("Tortitas de la abuela Carmen", Visibilidad.PRIVADO);
        when(pexels.configurado()).thenReturn(true);
        when(pexels.buscarFoto(anyString())).thenReturn(Optional.empty());
        when(pexels.buscarFoto("Pollo a la plancha")).thenReturn(Optional.of(FOTO));

        assertThat(fotos.completarPendientes()).isEqualTo(1);

        Receta conFoto = recetaRepositorio.findById(publica.getId()).orElseThrow();
        assertThat(conFoto.getImagenUrl()).isEqualTo(FOTO.url());
        assertThat(conFoto.getImagenAutor()).isEqualTo("Ana Foto");
        assertThat(conFoto.getImagenFuente()).isEqualTo("PEXELS");
        // La que no tiene resultado queda marcada (no se vuelve a buscar) y sin imagen
        Receta buscada = recetaRepositorio.findById(sinResultado.getId()).orElseThrow();
        assertThat(buscada.isImagenBuscada()).isTrue();
        assertThat(buscada.getImagenUrl()).isNull();
        // La privada no se ha enviado a Pexels
        verify(pexels, never()).buscarFoto("Tortitas de la abuela Carmen");
        assertThat(recetaRepositorio.findById(privada.getId()).orElseThrow().isImagenBuscada()).isFalse();

        // Segunda pasada: ya no queda nada que buscar
        assertThat(fotos.completarPendientes()).isZero();
    }

    @Test
    void sinClaveNoSeBuscaNada() {
        receta("Pollo a la plancha", Visibilidad.PUBLICO);
        when(pexels.configurado()).thenReturn(false);

        assertThat(fotos.completarPendientes()).isZero();
        verify(pexels, never()).buscarFoto(anyString());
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
}
