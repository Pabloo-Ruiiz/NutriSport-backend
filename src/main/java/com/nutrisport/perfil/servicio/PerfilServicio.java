package com.nutrisport.perfil.servicio;

import com.nutrisport.actividad.repositorio.TipoActividadRepositorio;
import com.nutrisport.auth.entidad.Usuario;
import com.nutrisport.auth.repositorio.UsuarioRepositorio;
import com.nutrisport.auth.seguridad.SeguridadUtils;
import com.nutrisport.comidas.entidad.FranjasDelDia;
import com.nutrisport.comidas.entidad.TipoComida;
import com.nutrisport.comun.dto.ErrorCampo;
import com.nutrisport.comun.excepcion.PeticionInvalidaException;
import com.nutrisport.comun.excepcion.RecursoNoEncontradoException;
import com.nutrisport.perfil.dto.ObjetivosCalculados;
import com.nutrisport.perfil.dto.ObjetivosManualesRequest;
import com.nutrisport.perfil.dto.ObjetivosResponse;
import com.nutrisport.perfil.dto.PerfilRequest;
import com.nutrisport.perfil.dto.PerfilResponse;
import com.nutrisport.perfil.dto.PreferenciaDto;
import com.nutrisport.perfil.dto.PreferenciasRequest;
import com.nutrisport.perfil.entidad.Dieta;
import com.nutrisport.perfil.entidad.ObjetivoDeportivo;
import com.nutrisport.perfil.entidad.PerfilDeportivo;
import com.nutrisport.perfil.entidad.PreferenciaAlimentaria;
import com.nutrisport.perfil.entidad.Severidad;
import com.nutrisport.perfil.mapper.PerfilMapper;
import com.nutrisport.perfil.repositorio.PerfilDeportivoRepositorio;
import com.nutrisport.perfil.repositorio.PreferenciaAlimentariaRepositorio;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Clock;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Perfil deportivo y preferencias alimentarias del usuario autenticado (§3.B y §7.2). Todas las
 * operaciones actúan sobre el usuario del token, nunca sobre un id recibido. Los objetivos base se
 * calculan con {@link CalculadoraObjetivos} salvo que el usuario los haya fijado a mano.
 */
@Service
@Transactional
public class PerfilServicio {

    static final String PERFIL_NO_ENCONTRADO = "PERFIL_NO_ENCONTRADO";
    private static final String DATOS_NO_VALIDOS = "La petición contiene datos no válidos";

    private final PerfilDeportivoRepositorio perfilRepositorio;
    private final PreferenciaAlimentariaRepositorio preferenciaRepositorio;
    private final UsuarioRepositorio usuarioRepositorio;
    private final SeguridadUtils seguridadUtils;
    private final PerfilMapper perfilMapper;
    private final CalculadoraObjetivos calculadoraObjetivos;
    private final Clock reloj;
    private final TipoActividadRepositorio tipoActividadRepositorio;
    private final ObjetivoDiarioServicio objetivoDiarioServicio;

    public PerfilServicio(PerfilDeportivoRepositorio perfilRepositorio,
            PreferenciaAlimentariaRepositorio preferenciaRepositorio, UsuarioRepositorio usuarioRepositorio,
            SeguridadUtils seguridadUtils, PerfilMapper perfilMapper, CalculadoraObjetivos calculadoraObjetivos,
            Clock reloj, TipoActividadRepositorio tipoActividadRepositorio,
            ObjetivoDiarioServicio objetivoDiarioServicio) {
        this.perfilRepositorio = perfilRepositorio;
        this.preferenciaRepositorio = preferenciaRepositorio;
        this.usuarioRepositorio = usuarioRepositorio;
        this.seguridadUtils = seguridadUtils;
        this.perfilMapper = perfilMapper;
        this.calculadoraObjetivos = calculadoraObjetivos;
        this.reloj = reloj;
        this.tipoActividadRepositorio = tipoActividadRepositorio;
        this.objetivoDiarioServicio = objetivoDiarioServicio;
    }

    /** Perfil del usuario; 404 {@code PERFIL_NO_ENCONTRADO} si aún no lo ha creado. */
    @Transactional(readOnly = true)
    public PerfilResponse obtener() {
        return perfilMapper.aRespuesta(perfilActual());
    }

    /**
     * Crea el perfil si no existe o lo actualiza si ya existe (upsert). Si los objetivos no son
     * manuales, los recalcula con los datos nuevos.
     */
    public PerfilResponse guardar(PerfilRequest peticion) {
        validarFechaCompeticion(peticion);
        validarTiposComida(peticion);
        UUID usuarioId = seguridadUtils.usuarioActualId();
        PerfilDeportivo perfil = perfilRepositorio.findByUsuarioId(usuarioId)
                .orElseGet(() -> nuevoPerfil(usuarioId));
        validarDeportePrincipal(peticion.deportePrincipal(), perfil.getDeportePrincipal());
        perfilMapper.actualizar(peticion, perfil);
        perfil.setTiposComida(tiposComida(peticion, perfil));
        perfil = perfilRepositorio.save(perfil);
        if (!perfil.isObjetivosManuales()) {
            aplicarObjetivosCalculados(perfil, calcular(perfil));
        }
        objetivoDiarioServicio.recalcularDesdeHoy(usuarioId);
        return perfilMapper.aRespuesta(perfil);
    }

    /**
     * Sincroniza el peso actual del perfil con el último pesaje (lo llama el seguimiento de peso). Si los
     * objetivos no son manuales, los recalcula; en cualquier caso recalcula los objetivos diarios de hoy y
     * de los días futuros. Si el usuario aún no tiene perfil, no hace nada.
     */
    public void actualizarPesoActual(UUID usuarioId, BigDecimal pesoKg) {
        perfilRepositorio.findByUsuarioId(usuarioId).ifPresent(perfil -> {
            perfil.setPesoActualKg(pesoKg);
            if (!perfil.isObjetivosManuales()) {
                aplicarObjetivosCalculados(perfil, calcular(perfil));
            }
            objetivoDiarioServicio.recalcularDesdeHoy(usuarioId);
        });
    }

    // ---------------------------------------------------------------------------------------------
    // Objetivos
    // ---------------------------------------------------------------------------------------------

    /** Objetivos vigentes, desglose del cálculo automático y avisos; 404 si no hay perfil. */
    @Transactional(readOnly = true)
    public ObjetivosResponse obtenerObjetivos() {
        return respuestaObjetivos(perfilActual());
    }

    /** Fija objetivos manuales: dejan de recalcularse. Los avisos no impiden guardarlos. */
    public ObjetivosResponse fijarObjetivosManuales(ObjetivosManualesRequest peticion) {
        PerfilDeportivo perfil = perfilActual();
        perfil.setObjetivoKcal(peticion.kcal());
        perfil.setObjetivoProteinaG(peticion.proteinaG());
        perfil.setObjetivoCarbohidratosG(peticion.carbohidratosG());
        perfil.setObjetivoGrasaG(peticion.grasaG());
        perfil.setObjetivosManuales(true);
        objetivoDiarioServicio.recalcularDesdeHoy(perfil.getUsuario().getId());
        return respuestaObjetivos(perfil);
    }

    /** Vuelve al cálculo automático y recalcula los objetivos con los datos actuales del perfil. */
    public ObjetivosResponse volverACalculoAutomatico() {
        PerfilDeportivo perfil = perfilActual();
        perfil.setObjetivosManuales(false);
        aplicarObjetivosCalculados(perfil, calcular(perfil));
        objetivoDiarioServicio.recalcularDesdeHoy(perfil.getUsuario().getId());
        return respuestaObjetivos(perfil);
    }

    private ObjetivosResponse respuestaObjetivos(PerfilDeportivo perfil) {
        ObjetivosCalculados desglose = calcular(perfil);
        List<String> avisos = perfil.isObjetivosManuales()
                ? calculadoraObjetivos.avisosObjetivosManuales(perfil.getSexo(), perfil.getObjetivoKcal(),
                        perfil.getObjetivoProteinaG(), perfil.getObjetivoCarbohidratosG(), perfil.getObjetivoGrasaG())
                : desglose.avisos();
        return new ObjetivosResponse(escalaColumna(perfil.getObjetivoKcal()),
                escalaColumna(perfil.getObjetivoProteinaG()), escalaColumna(perfil.getObjetivoCarbohidratosG()),
                escalaColumna(perfil.getObjetivoGrasaG()), perfil.isObjetivosManuales(), desglose, avisos);
    }

    /** Un decimal, como las columnas numeric(7,1): el JSON es igual venga el valor de la BD o no. */
    private static BigDecimal escalaColumna(BigDecimal valor) {
        return valor == null ? null : valor.setScale(1, RoundingMode.HALF_UP);
    }

    private ObjetivosCalculados calcular(PerfilDeportivo perfil) {
        return calculadoraObjetivos.calcular(perfil, LocalDate.now(reloj));
    }

    private static void aplicarObjetivosCalculados(PerfilDeportivo perfil, ObjetivosCalculados calculados) {
        perfil.setObjetivoKcal(calculados.kcal());
        perfil.setObjetivoProteinaG(calculados.proteinaG());
        perfil.setObjetivoCarbohidratosG(calculados.carbohidratosG());
        perfil.setObjetivoGrasaG(calculados.grasaG());
    }

    // ---------------------------------------------------------------------------------------------
    // Preferencias
    // ---------------------------------------------------------------------------------------------

    @Transactional(readOnly = true)
    public List<PreferenciaDto> obtenerPreferencias() {
        return perfilMapper.aDtos(preferenciaRepositorio.findByUsuarioId(seguridadUtils.usuarioActualId()));
    }

    /** Sustituye la lista completa: borra las preferencias actuales y crea las recibidas. */
    public List<PreferenciaDto> reemplazarPreferencias(PreferenciasRequest peticion) {
        validarPreferencias(peticion.preferencias());
        UUID usuarioId = seguridadUtils.usuarioActualId();
        preferenciaRepositorio.deleteByUsuarioId(usuarioId);
        // El borrado masivo limpia el contexto de persistencia: la referencia se obtiene después
        Usuario usuario = usuarioRepositorio.getReferenceById(usuarioId);
        List<PreferenciaAlimentaria> nuevas = peticion.preferencias().stream()
                .map(dto -> {
                    PreferenciaAlimentaria preferencia = perfilMapper.aEntidad(dto);
                    preferencia.setUsuario(usuario);
                    preferencia.setDetalle(dto.detalle() == null ? null : dto.detalle().strip());
                    return preferencia;
                })
                .toList();
        return perfilMapper.aDtos(preferenciaRepositorio.saveAll(nuevas));
    }

    private PerfilDeportivo perfilActual() {
        return perfilRepositorio.findByUsuarioId(seguridadUtils.usuarioActualId())
                .orElseThrow(() -> new RecursoNoEncontradoException(PERFIL_NO_ENCONTRADO,
                        "Todavía no has completado tu perfil deportivo"));
    }

    private PerfilDeportivo nuevoPerfil(UUID usuarioId) {
        PerfilDeportivo perfil = new PerfilDeportivo();
        perfil.setUsuario(usuarioRepositorio.getReferenceById(usuarioId));
        return perfil;
    }

    /**
     * El deporte principal debe ser un tipo de actividad activo del catálogo; se admite uno desactivado
     * si es el que el perfil ya tenía, para no obligar a cambiarlo al editar otros datos.
     */
    private void validarDeportePrincipal(String codigo, String codigoActual) {
        boolean valido = tipoActividadRepositorio.existsByCodigoAndActivoTrue(codigo)
                || (codigo.equals(codigoActual) && tipoActividadRepositorio.existsById(codigo));
        if (!valido) {
            throw new PeticionInvalidaException(DATOS_NO_VALIDOS, List.of(new ErrorCampo("deportePrincipal",
                    "No es un tipo de actividad del catálogo")));
        }
    }

    /** Si se envían franjas, tienen que ser exactamente {@code comidasPorDia} franjas elegibles distintas. */
    private static void validarTiposComida(PerfilRequest peticion) {
        if (peticion.tiposComida() != null && peticion.comidasPorDia() != null
                && !FranjasDelDia.esValida(peticion.tiposComida(), peticion.comidasPorDia())) {
            throw new PeticionInvalidaException(DATOS_NO_VALIDOS, List.of(new ErrorCampo("tiposComida",
                    "Elige exactamente " + peticion.comidasPorDia() + " comidas distintas")));
        }
    }

    /**
     * Franjas que se guardan: las enviadas; si no se envían (clientes anteriores), las que ya tenía si siguen
     * cuadrando con sus comidas al día, o las de por defecto.
     */
    private static Set<TipoComida> tiposComida(PerfilRequest peticion, PerfilDeportivo perfil) {
        if (peticion.tiposComida() != null) {
            return EnumSet.copyOf(peticion.tiposComida());
        }
        Set<TipoComida> actuales = perfil.getTiposComida();
        return FranjasDelDia.esValida(actuales, peticion.comidasPorDia()) ? EnumSet.copyOf(actuales)
                : EnumSet.copyOf(FranjasDelDia.porDefecto(peticion.comidasPorDia()));
    }

    private static void validarFechaCompeticion(PerfilRequest peticion) {
        if (peticion.objetivo() == ObjetivoDeportivo.COMPETICION && peticion.fechaCompeticion() == null) {
            throw new PeticionInvalidaException(DATOS_NO_VALIDOS, List.of(new ErrorCampo("fechaCompeticion",
                    "Es obligatoria si el objetivo es preparar una competición")));
        }
    }

    /**
     * Cada preferencia debe llevar el dato que corresponde a su tipo y ninguno de los otros (CHECK
     * ck_preferencia_alimentaria_coherencia de V20). Una alergia o intolerancia lleva su código o, si no está en la
     * lista, un {@code detalle}; la dieta PERSONALIZADA puede llevar {@code detalle}. Lo que no se puede comprobar
     * con los datos (alergias e intolerancias personalizadas, fructosa, sorbitol, histamina y las dietas que no
     * filtran) solo se admite como PREFERENCIA (§3.B).
     */
    private static void validarPreferencias(List<PreferenciaDto> preferencias) {
        List<ErrorCampo> errores = new ArrayList<>();
        for (int i = 0; i < preferencias.size(); i++) {
            PreferenciaDto p = preferencias.get(i);
            String prefijo = "preferencias[" + i + "].";
            boolean conAlergeno = p.alergeno() != null;
            boolean conIntolerancia = p.intolerancia() != null;
            boolean conDieta = p.dieta() != null;
            boolean conAlimentoOCategoria = p.alimentoId() != null || p.categoriaId() != null;
            boolean conDetalle = p.detalle() != null && !p.detalle().isBlank();
            if (p.detalle() != null && !conDetalle) {
                errores.add(new ErrorCampo(prefijo + "detalle", "Escribe el detalle o no lo envíes"));
            }
            boolean estricta = p.severidad() == Severidad.ESTRICTA;
            switch (p.tipo()) {
                case ALERGIA -> {
                    exigir(conAlergeno != conDetalle, prefijo + "alergeno",
                            "Indica el alérgeno o, si no está en la lista, el detalle (no los dos)", errores);
                    prohibir(conIntolerancia || conDieta || conAlimentoOCategoria, prefijo,
                            "Una alergia solo admite el alérgeno o el detalle", errores);
                    soloPreferencia(conDetalle && !conAlergeno && estricta, prefijo,
                            "Una alergia personalizada no se puede filtrar: guárdala como PREFERENCIA", errores);
                }
                case INTOLERANCIA -> {
                    exigir(conIntolerancia != conDetalle, prefijo + "intolerancia",
                            "Indica la intolerancia o, si no está en la lista, el detalle (no los dos)", errores);
                    prohibir(conAlergeno || conDieta || conAlimentoOCategoria, prefijo,
                            "Una intolerancia solo admite la intolerancia o el detalle", errores);
                    boolean filtrable = conIntolerancia && p.intolerancia().seFiltra();
                    soloPreferencia(!filtrable && estricta, prefijo,
                            "Esta intolerancia no se puede filtrar: guárdala como PREFERENCIA", errores);
                }
                case DIETA -> {
                    exigir(conDieta, prefijo + "dieta", "Es obligatoria en una dieta", errores);
                    prohibir(conAlergeno || conIntolerancia || conAlimentoOCategoria, prefijo,
                            "Una dieta solo admite la dieta", errores);
                    if (conDetalle && p.dieta() != Dieta.PERSONALIZADA) {
                        errores.add(new ErrorCampo(prefijo + "detalle", "Solo la dieta personalizada admite detalle"));
                    }
                    soloPreferencia(conDieta && !p.dieta().seFiltra() && estricta, prefijo,
                            "Esta dieta no se puede filtrar: guárdala como PREFERENCIA", errores);
                }
                case RECHAZO, FAVORITO -> {
                    exigir(conAlimentoOCategoria, prefijo + "alimentoId", "Indica un alimento o una categoría",
                            errores);
                    prohibir(conAlergeno || conIntolerancia || conDieta || conDetalle, prefijo,
                            "Un rechazo o favorito solo admite alimento o categoría", errores);
                }
            }
        }
        if (!errores.isEmpty()) {
            throw new PeticionInvalidaException(DATOS_NO_VALIDOS, errores);
        }
    }

    private static void soloPreferencia(boolean incumple, String prefijo, String mensaje, List<ErrorCampo> errores) {
        if (incumple) {
            errores.add(new ErrorCampo(prefijo + "severidad", mensaje));
        }
    }

    private static void exigir(boolean presente, String campo, String mensaje, List<ErrorCampo> errores) {
        if (!presente) {
            errores.add(new ErrorCampo(campo, mensaje));
        }
    }

    private static void prohibir(boolean sobrante, String prefijo, String mensaje, List<ErrorCampo> errores) {
        if (sobrante) {
            errores.add(new ErrorCampo(prefijo + "tipo", mensaje));
        }
    }
}
