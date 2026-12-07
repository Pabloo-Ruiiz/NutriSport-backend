package com.nutrisport.recetas.web;

import com.nutrisport.almacenamiento.AlmacenamientoServicio;
import com.nutrisport.catalogo.entidad.Visibilidad;
import com.nutrisport.comun.excepcion.RecursoNoEncontradoException;
import com.nutrisport.integracion.imagenia.GeneradorImagenIaServicio;
import com.nutrisport.recetas.repositorio.RecetaRepositorio;
import com.nutrisport.recetas.servicio.FotosRecetasServicio;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.Duration;
import java.util.UUID;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Imagen generada con IA de una receta pública del catálogo. Es pública (sin token) porque la pide la etiqueta
 * {@code <img>} del navegador, que no envía la cabecera Authorization; solo sirve imágenes de recetas públicas.
 */
@RestController
@RequestMapping("/api/v1/recetas")
@Tag(name = "Recetas")
public class ImagenRecetaController {

    private final RecetaRepositorio recetaRepositorio;
    private final AlmacenamientoServicio almacenamiento;

    public ImagenRecetaController(RecetaRepositorio recetaRepositorio, AlmacenamientoServicio almacenamiento) {
        this.recetaRepositorio = recetaRepositorio;
        this.almacenamiento = almacenamiento;
    }

    @GetMapping("/{id}/imagen")
    @Operation(summary = "Imagen generada con IA de una receta pública",
            description = "Sin autenticación. 404 si la receta no es pública o no tiene imagen generada con IA.")
    public ResponseEntity<byte[]> imagen(@PathVariable UUID id) {
        boolean conImagenIa = recetaRepositorio.findById(id)
                .filter(r -> r.getVisibilidad() == Visibilidad.PUBLICO)
                .filter(r -> FotosRecetasServicio.FUENTE_IA.equals(r.getImagenFuente()))
                .isPresent();
        if (!conImagenIa) {
            throw new RecursoNoEncontradoException("La receta no tiene imagen");
        }
        byte[] bytes = almacenamiento.descargar(FotosRecetasServicio.claveImagenIa(id));
        String tipo = GeneradorImagenIaServicio.tipoImagen(bytes);
        return ResponseEntity.ok()
                .contentType(tipo == null ? MediaType.IMAGE_JPEG : MediaType.parseMediaType(tipo))
                .cacheControl(CacheControl.maxAge(Duration.ofDays(30)).cachePublic())
                .body(bytes);
    }
}
