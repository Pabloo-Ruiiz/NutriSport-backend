package com.nutrisport.recetas.servicio;

import com.nutrisport.catalogo.entidad.Visibilidad;
import com.nutrisport.comun.excepcion.ProveedorNoDisponibleException;
import com.nutrisport.almacenamiento.AlmacenamientoServicio;
import com.nutrisport.integracion.imagenia.GeneradorImagenIaServicio;
import com.nutrisport.integracion.pexels.FotoExternaDto;
import com.nutrisport.integracion.pexels.PexelsServicio;
import com.nutrisport.recetas.entidad.Receta;
import com.nutrisport.recetas.repositorio.RecetaRepositorio;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * Fotos reales para las recetas públicas sin imagen (Pexels). Cada receta se busca una sola vez
 * ({@code imagen_buscada}): por su nombre y, si no hay resultado, por lo que va antes de " con " ("Pollo a la
 * plancha con arroz" → "Pollo a la plancha"). Se guarda la foto con su autoría.
 * <p>
 * Solo recetas públicas: el nombre de una receta privada es del usuario y no se envía fuera. Las de TheMealDB ya
 * tienen su foto. Si Pexels no está disponible (cupo, caída), se para y se reintenta en la próxima pasada.
 * <p>
 * Después, las recetas del catálogo de NutriSport que siguen sin foto (sin clave de Pexels o sin resultado) reciben
 * una imagen generada con IA a partir de su nombre ({@link GeneradorImagenIaServicio}). Se guarda en el
 * almacenamiento ({@code recetas/{id}.jpg}) y se sirve en {@code /api/v1/recetas/{id}/imagen}, así que no depende
 * del servicio de IA una vez generada.
 */
@Service
public class FotosRecetasServicio {

    /** Recetas por pasada (el cupo de Pexels es de 200/h y cada receta puede hacer dos búsquedas). */
    static final int POR_PASADA = 40;
    static final String FUENTE = "PEXELS";
    /** Fuente de las imágenes generadas con IA. */
    public static final String FUENTE_IA = "IA";
    /**
     * Imágenes generadas por pasada: el plan gratuito de Pollinations permite una cada 45 s por IP, así que se genera
     * una por pasada y la tarea pasa cada minuto.
     */
    static final int POR_PASADA_IA = 1;
    /** Recetas candidatas que se miran por pasada, para saltar las que están esperando tras un fallo. */
    static final int CANDIDATAS_IA = 20;
    /** Tras un fallo, la receta espera este tiempo y mientras tanto se generan las siguientes. */
    static final Duration ESPERA_TRAS_FALLO = Duration.ofMinutes(10);
    private static final Logger LOG = LoggerFactory.getLogger(FotosRecetasServicio.class);

    private final PexelsServicio pexels;
    private final GeneradorImagenIaServicio imagenIa;
    private final AlmacenamientoServicio almacenamiento;
    private final RecetaRepositorio recetaRepositorio;
    private final TransactionTemplate transaccion;
    private final Clock reloj;
    /** Recetas cuya imagen falló hace poco y hasta cuándo esperan (en memoria: al reiniciar se reintentan). */
    private final Map<UUID, Instant> esperaHasta = new ConcurrentHashMap<>();

    public FotosRecetasServicio(PexelsServicio pexels, GeneradorImagenIaServicio imagenIa,
            AlmacenamientoServicio almacenamiento, RecetaRepositorio recetaRepositorio,
            PlatformTransactionManager transacciones, Clock reloj) {
        this.reloj = reloj;
        this.pexels = pexels;
        this.imagenIa = imagenIa;
        this.almacenamiento = almacenamiento;
        this.recetaRepositorio = recetaRepositorio;
        this.transaccion = new TransactionTemplate(transacciones);
    }

    /** Clave en el almacenamiento de la imagen generada de una receta. */
    public static String claveImagenIa(UUID recetaId) {
        return "recetas/" + recetaId + ".jpg";
    }

    /** Busca fotos en Pexels para las recetas pendientes; devuelve cuántas han recibido foto. Sin clave, no hace nada. */
    public int completarPendientes() {
        if (!pexels.configurado()) {
            return 0;
        }
        List<UUID> pendientes = transaccion.execute(estado -> recetaRepositorio
                .sinFotoPorBuscar(Visibilidad.PUBLICO, PageRequest.of(0, POR_PASADA)).stream()
                .map(Receta::getId).toList());
        int conFoto = 0;
        for (UUID id : pendientes == null ? List.<UUID>of() : pendientes) {
            try {
                if (Boolean.TRUE.equals(transaccion.execute(estado -> asignar(id)))) {
                    conFoto++;
                }
            } catch (ProveedorNoDisponibleException e) {
                LOG.info("Pexels no está disponible: se seguirá en la próxima pasada ({} con foto)", conFoto);
                break;
            }
        }
        if (conFoto > 0) {
            LOG.info("Fotos de Pexels asignadas a {} recetas", conFoto);
        }
        return conFoto;
    }

    /**
     * Genera con IA la imagen de la siguiente receta del catálogo sin foto ({@link #POR_PASADA_IA}); devuelve cuántas
     * han recibido imagen. Si el servicio falla, la receta sigue sin foto y se reintenta en la próxima pasada.
     */
    public int generarConIa() {
        if (!imagenIa.activa()) {
            return 0;
        }
        Instant ahora = reloj.instant();
        esperaHasta.values().removeIf(hasta -> !hasta.isAfter(ahora));
        List<UUID> candidatas = transaccion.execute(estado ->
                recetaRepositorio.catalogoSinImagen(PageRequest.of(0, CANDIDATAS_IA)));
        List<UUID> pendientes = (candidatas == null ? List.<UUID>of() : candidatas).stream()
                .filter(id -> !esperaHasta.containsKey(id))
                .limit(POR_PASADA_IA)
                .toList();
        int generadas = 0;
        for (UUID id : pendientes) {
            Receta receta = recetaRepositorio.findById(id).orElse(null);
            if (receta == null || receta.getImagenUrl() != null) {
                continue;
            }
            Optional<GeneradorImagenIaServicio.ImagenGenerada> imagen =
                    imagenIa.generar(receta.getNombre(), receta.getDescripcion(), semilla(id));
            if (imagen.isEmpty()) {
                // Que una receta que falla no bloquee a las demás: espera y se sigue con las siguientes
                esperaHasta.put(id, ahora.plus(ESPERA_TRAS_FALLO));
                continue;
            }
            try {
                almacenamiento.guardar(claveImagenIa(id), imagen.get().bytes(), imagen.get().tipo());
            } catch (RuntimeException e) {
                LOG.warn("No se ha podido guardar la imagen generada de la receta {}: {}", id, e.getMessage());
                break;
            }
            // La versión en la URL evita que el navegador muestre una imagen anterior de la misma receta
            String url = "/api/v1/recetas/" + id + "/imagen?v=" + System.currentTimeMillis() / 1000;
            Boolean asignada = transaccion.execute(estado -> recetaRepositorio.findById(id)
                    .filter(r -> r.getImagenUrl() == null)
                    .map(r -> {
                        r.setImagenConCredito(url, null, null, FUENTE_IA, null);
                        r.setImagenBuscada(true);
                        return true;
                    })
                    .orElse(false));
            if (Boolean.TRUE.equals(asignada)) {
                generadas++;
            }
        }
        if (generadas > 0) {
            LOG.info("Imágenes generadas con IA para {} recetas del catálogo", generadas);
        }
        return generadas;
    }

    /** Semilla estable por receta: la misma receta da siempre la misma imagen. */
    static long semilla(UUID id) {
        return Math.floorMod(id.getMostSignificantBits() ^ id.getLeastSignificantBits(), 1_000_000_000L);
    }

    private boolean asignar(UUID id) {
        Receta receta = recetaRepositorio.findById(id).orElse(null);
        if (receta == null || receta.getImagenUrl() != null) {
            return false;
        }
        Optional<FotoExternaDto> foto = Optional.empty();
        for (String consulta : consultas(receta.getNombre())) {
            foto = pexels.buscarFoto(consulta);
            if (foto.isPresent()) {
                break;
            }
        }
        foto.ifPresent(f -> receta.setImagenConCredito(f.url(), f.autor(), f.autorUrl(), FUENTE, f.paginaUrl()));
        receta.setImagenBuscada(true);
        recetaRepositorio.save(receta);
        return foto.isPresent();
    }

    /** El nombre y, si lleva " con ", lo que va antes (el plato principal). */
    static List<String> consultas(String nombre) {
        List<String> consultas = new ArrayList<>();
        String limpio = nombre == null ? "" : nombre.strip();
        if (limpio.isEmpty()) {
            return consultas;
        }
        consultas.add(limpio);
        int con = limpio.toLowerCase(java.util.Locale.ROOT).indexOf(" con ");
        if (con > 2) {
            consultas.add(limpio.substring(0, con).strip());
        }
        return consultas;
    }
}
