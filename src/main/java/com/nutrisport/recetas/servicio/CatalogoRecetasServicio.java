package com.nutrisport.recetas.servicio;

import com.nutrisport.comun.excepcion.ProveedorNoDisponibleException;
import com.nutrisport.integracion.themealdb.RecetaExternaDto;
import com.nutrisport.integracion.themealdb.TheMealDbServicio;
import com.nutrisport.recetas.repositorio.RecetaRepositorio;
import java.util.List;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;

/**
 * Mantiene el catálogo de recetas con muchas recetas utilizables:
 * <ol>
 * <li><b>Recalcular</b> las de TheMealDB que quedaron INCOMPLETO (p. ej. importadas antes de poder emparejar sus
 * ingredientes en inglés): se vuelven a calcular y se publican si el cálculo pasa a COMPLETO o APROXIMADO.</li>
 * <li><b>Importar</b> el catálogo de TheMealDB por letras ({@code search.php?f=a…z}, una llamada por letra, dentro
 * de su cupo): cada receta nueva se guarda, se calcula y se publica si el cálculo vale.</li>
 * </ol>
 * Si TheMealDB no está disponible, se para y se sigue en la próxima pasada.
 */
@Service
public class CatalogoRecetasServicio {

    /** Recetas que se recalculan como mucho en una pasada. */
    static final int RECALCULO_POR_PASADA = 150;
    /** Espera máxima por cupo (TheMealDB: 30/min) antes de dar la pasada por terminada. */
    static final long ESPERA_MAXIMA_CUPO_S = 30;
    static final int INTENTOS_POR_LETRA = 3;
    private static final Logger LOG = LoggerFactory.getLogger(CatalogoRecetasServicio.class);

    private final RecetaRepositorio recetaRepositorio;
    private final CalculoNutricionalServicio calculo;
    private final RecetaServicio recetaServicio;
    private final TheMealDbServicio theMealDb;
    private final boolean importarTheMealDb;

    public CatalogoRecetasServicio(RecetaRepositorio recetaRepositorio, CalculoNutricionalServicio calculo,
            RecetaServicio recetaServicio, TheMealDbServicio theMealDb,
            @Value("${app.recetas.importar-themealdb:true}") boolean importarTheMealDb) {
        this.recetaRepositorio = recetaRepositorio;
        this.calculo = calculo;
        this.recetaServicio = recetaServicio;
        this.theMealDb = theMealDb;
        this.importarTheMealDb = importarTheMealDb;
    }

    /** Cómo se espera a que haya cupo (en segundos). Por defecto, dormir el hilo de la tarea. */
    private java.util.function.LongConsumer esperar = segundos -> {
        try {
            Thread.sleep(segundos * 1000 + 200);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    };

    /** Para los tests: sustituye la espera por cupo (p. ej. por reiniciar el limitador). */
    public void usarEspera(java.util.function.LongConsumer espera) {
        this.esperar = espera;
    }

    /** Recalcula las de TheMealDB INCOMPLETO; devuelve cuántas quedan publicadas. */
    public int recalcularPendientes() {
        List<UUID> ids = recetaRepositorio.theMealDbPorRecalcular(PageRequest.of(0, RECALCULO_POR_PASADA));
        int publicadas = 0;
        for (UUID id : ids) {
            try {
                calculo.calcular(id);
                if (recetaServicio.publicarSiCalculada(id)) {
                    publicadas++;
                }
            } catch (RuntimeException e) {
                LOG.warn("No se ha podido recalcular la receta {}: {}", id, e.toString());
            }
        }
        if (publicadas > 0) {
            LOG.info("Recetas de TheMealDB recalculadas y publicadas: {} de {}", publicadas, ids.size());
        }
        return publicadas;
    }

    /** Importa las recetas de TheMealDB que aún no están, letra a letra; devuelve cuántas se han importado. */
    public int importarTheMealDb() {
        if (!importarTheMealDb) {
            return 0;
        }
        int importadas = 0;
        for (char letra = 'a'; letra <= 'z'; letra++) {
            List<RecetaExternaDto> recetas = porLetra(letra);
            if (recetas == null) {
                LOG.info("TheMealDB no está disponible: se seguirá importando en la próxima pasada");
                break;
            }
            for (RecetaExternaDto receta : recetas) {
                try {
                    if (recetaServicio.importarExterna(receta) != null) {
                        importadas++;
                    }
                } catch (RuntimeException e) {
                    LOG.warn("No se ha podido importar la receta {} de TheMealDB: {}", receta.idMeal(), e.toString());
                }
            }
        }
        if (importadas > 0) {
            LOG.info("Recetas importadas de TheMealDB: {}", importadas);
        }
        return importadas;
    }

    /**
     * Las recetas de una letra. Si falta cupo por poco tiempo, espera y lo reintenta; null si TheMealDB no está
     * disponible (caído o sin cupo para rato).
     */
    private List<RecetaExternaDto> porLetra(char letra) {
        for (int intento = 1; intento <= INTENTOS_POR_LETRA; intento++) {
            try {
                return theMealDb.buscarPorLetra(letra);
            } catch (ProveedorNoDisponibleException e) {
                if (e.getSegundosReintento() > ESPERA_MAXIMA_CUPO_S || intento == INTENTOS_POR_LETRA) {
                    return null;
                }
                esperar.accept(Math.max(1, e.getSegundosReintento()));
            }
        }
        return null;
    }
}
