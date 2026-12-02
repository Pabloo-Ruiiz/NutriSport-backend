package com.nutrisport.recetas.servicio;

import com.nutrisport.catalogo.entidad.Visibilidad;
import com.nutrisport.comun.excepcion.ProveedorNoDisponibleException;
import com.nutrisport.integracion.pexels.FotoExternaDto;
import com.nutrisport.integracion.pexels.PexelsServicio;
import com.nutrisport.recetas.entidad.Receta;
import com.nutrisport.recetas.repositorio.RecetaRepositorio;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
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
 */
@Service
public class FotosRecetasServicio {

    /** Recetas por pasada (el cupo de Pexels es de 200/h y cada receta puede hacer dos búsquedas). */
    static final int POR_PASADA = 40;
    static final String FUENTE = "PEXELS";
    private static final Logger LOG = LoggerFactory.getLogger(FotosRecetasServicio.class);

    private final PexelsServicio pexels;
    private final RecetaRepositorio recetaRepositorio;
    private final TransactionTemplate transaccion;

    public FotosRecetasServicio(PexelsServicio pexels, RecetaRepositorio recetaRepositorio,
            PlatformTransactionManager transacciones) {
        this.pexels = pexels;
        this.recetaRepositorio = recetaRepositorio;
        this.transaccion = new TransactionTemplate(transacciones);
    }

    /** Busca fotos para las recetas pendientes; devuelve cuántas han recibido foto. Sin clave, no hace nada. */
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
