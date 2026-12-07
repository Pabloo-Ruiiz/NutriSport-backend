package com.nutrisport.asistente.herramientas;

import com.nutrisport.auth.entidad.EstadoUsuario;
import com.nutrisport.auth.entidad.Rol;
import com.nutrisport.auth.repositorio.UsuarioRepositorio;
import com.nutrisport.catalogo.entidad.Visibilidad;
import com.nutrisport.recetas.entidad.EstadoNutricional;
import com.nutrisport.recetas.entidad.OrigenReceta;
import jakarta.persistence.EntityManager;
import java.util.UUID;
import org.springframework.ai.chat.model.ToolContext;
import org.springframework.ai.tool.annotation.Tool;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Herramientas de <b>solo lectura</b> del asistente para una cuenta con el rol ADMIN: el estado del catálogo y de las
 * cuentas, siempre como <b>recuentos</b>. Nunca devuelven nombres, emails ni datos de salud de nadie (§8.3).
 * <p>
 * Seguridad: como en {@link HerramientasAsistente}, el usuario sale solo del contexto de la herramienta; además, cada
 * herramienta comprueba que esa cuenta tiene el rol ADMIN, así que aunque se ofrecieran por error a un deportista no
 * devolverían nada. Cada una anota su nombre en {@code "herramientasUsadas"}.
 */
@Component
public class HerramientasAdmin {

    private static final String SOLO_ADMIN = "Esta consulta solo está disponible para cuentas de administración";

    /**
     * Estado del catálogo público.
     *
     * @param alimentosActivos              alimentos públicos activos
     * @param alimentosSinRevisarAlergenos  alimentos públicos activos con los alérgenos sin revisar
     * @param alimentosDesactivados         alimentos públicos desactivados (ya usados, no se pueden borrar)
     * @param categorias                    categorías de alimentos y de recetas
     * @param recetasPublicadas             recetas del catálogo visibles en el planificador
     * @param recetasSinPublicar            recetas del catálogo creadas o importadas sin publicar
     * @param recetasImportadasDeTheMealDb  recetas del catálogo importadas de TheMealDB
     * @param recetasCalculoAproximado      recetas del catálogo con algún ingrediente estimado
     * @param recetasCalculoIncompleto      recetas del catálogo sin cálculo nutricional válido
     * @param mapeosSinRevisar              emparejamientos ingrediente → alimento pendientes de revisión
     */
    public record EstadoCatalogo(long alimentosActivos, long alimentosSinRevisarAlergenos, long alimentosDesactivados,
            long categorias, long recetasPublicadas, long recetasSinPublicar, long recetasImportadasDeTheMealDb,
            long recetasCalculoAproximado, long recetasCalculoIncompleto, long mapeosSinRevisar) {
    }

    /** Recuentos de cuentas por estado y rol (sin ningún dato personal). */
    public record ResumenUsuarios(long total, long activas, long bloqueadas, long eliminadas, long administradores,
            long deportistas, long emailSinVerificar) {
    }

    private final EntityManager em;
    private final UsuarioRepositorio usuarioRepositorio;

    public HerramientasAdmin(EntityManager em, UsuarioRepositorio usuarioRepositorio) {
        this.em = em;
        this.usuarioRepositorio = usuarioRepositorio;
    }

    @Tool(name = "estadoCatalogo", description = "Recuentos del catálogo público de NutriSport: alimentos activos, "
            + "alimentos con los alérgenos sin revisar, desactivados, categorías, recetas publicadas y sin publicar, "
            + "importadas de TheMealDB, con cálculo nutricional aproximado o incompleto y emparejamientos de "
            + "ingredientes sin revisar. Úsala para cualquier pregunta sobre el estado o las tareas pendientes del "
            + "catálogo.")
    @Transactional(readOnly = true)
    public EstadoCatalogo estadoCatalogo(ToolContext contexto) {
        comprobarAdmin(contexto);
        HerramientasAsistente.registrarUso(contexto, "estadoCatalogo");
        String alimentos = "select count(a) from Alimento a where a.visibilidad = :publico";
        String recetas = "select count(r) from Receta r where r.visibilidad = :publico";
        return new EstadoCatalogo(
                contar(alimentos + " and a.activo = true"),
                contar(alimentos + " and a.activo = true and a.alergenosRevisados = false"),
                contar(alimentos + " and a.activo = false"),
                em.createQuery("select count(c) from Categoria c", Long.class).getSingleResult(),
                contar(recetas + " and r.publicada = true"),
                contar(recetas + " and r.publicada = false"),
                contarRecetas(recetas + " and r.origen = :valor", OrigenReceta.THEMEALDB),
                contarRecetas(recetas + " and r.estadoNutricional = :valor", EstadoNutricional.APROXIMADO),
                contarRecetas(recetas + " and r.estadoNutricional = :valor", EstadoNutricional.INCOMPLETO),
                em.createQuery("select count(m) from MapeoIngrediente m where m.revisado = false", Long.class)
                        .getSingleResult());
    }

    @Tool(name = "resumenUsuarios", description = "Recuentos de las cuentas de NutriSport: total, activas, "
            + "bloqueadas, eliminadas, administradores, deportistas y con el email sin verificar. Nunca da nombres, "
            + "emails ni datos de salud. Úsala para preguntas sobre cuántos usuarios hay o en qué estado están.")
    @Transactional(readOnly = true)
    public ResumenUsuarios resumenUsuarios(ToolContext contexto) {
        comprobarAdmin(contexto);
        HerramientasAsistente.registrarUso(contexto, "resumenUsuarios");
        String base = "select count(u) from Usuario u";
        return new ResumenUsuarios(
                em.createQuery(base, Long.class).getSingleResult(),
                contarUsuarios(base + " where u.estado = :valor", EstadoUsuario.ACTIVO),
                contarUsuarios(base + " where u.estado = :valor", EstadoUsuario.BLOQUEADO),
                contarUsuarios(base + " where u.estado = :valor", EstadoUsuario.ELIMINADO),
                contarUsuarios(base + " where :valor member of u.roles", Rol.ADMIN),
                contarUsuarios(base + " where :valor member of u.roles", Rol.DEPORTISTA),
                em.createQuery(base + " where u.emailVerificadoEn is null and u.estado <> :eliminado", Long.class)
                        .setParameter("eliminado", EstadoUsuario.ELIMINADO).getSingleResult());
    }

    // ---------------------------------------------------------------------------------------------

    private void comprobarAdmin(ToolContext contexto) {
        UUID usuarioId = HerramientasAsistente.usuarioId(contexto);
        boolean admin = usuarioRepositorio.findById(usuarioId).map(u -> u.tieneRol(Rol.ADMIN)).orElse(false);
        if (!admin) {
            throw new IllegalStateException(SOLO_ADMIN);
        }
    }

    private long contar(String jpql) {
        return em.createQuery(jpql, Long.class).setParameter("publico", Visibilidad.PUBLICO).getSingleResult();
    }

    private long contarRecetas(String jpql, Object valor) {
        return em.createQuery(jpql, Long.class).setParameter("publico", Visibilidad.PUBLICO)
                .setParameter("valor", valor).getSingleResult();
    }

    private long contarUsuarios(String jpql, Object valor) {
        return em.createQuery(jpql, Long.class).setParameter("valor", valor).getSingleResult();
    }
}
