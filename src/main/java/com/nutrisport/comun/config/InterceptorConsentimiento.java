package com.nutrisport.comun.config;

import com.nutrisport.auth.entidad.Rol;
import com.nutrisport.auth.seguridad.UsuarioAutenticado;
import com.nutrisport.comun.excepcion.AccesoDenegadoException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

/**
 * Bloquea las funciones que tratan datos de salud si el usuario ha revocado el consentimiento
 * (§3.A y §8.3): {@code 403 CONSENTIMIENTO_REVOCADO}. Las rutas se registran en {@link WebConfig}.
 * <p>
 * El estado del consentimiento viene del {@link UsuarioAutenticado} que el filtro JWT carga de la base
 * de datos en cada petición, así que la revocación surte efecto en la petición siguiente.
 */
@Component
public class InterceptorConsentimiento implements HandlerInterceptor {

    @Override
    public boolean preHandle(HttpServletRequest peticion, HttpServletResponse respuesta, Object manejador) {
        Authentication autenticacion = SecurityContextHolder.getContext().getAuthentication();
        // Sin usuario autenticado no hay nada que comprobar: la seguridad ya responde 401
        if (autenticacion != null && autenticacion.getPrincipal() instanceof UsuarioAutenticado usuario
                && !usuario.isConsentimientoVigente() && !asistenteDeAdministracion(peticion, usuario)) {
            throw new AccesoDenegadoException("CONSENTIMIENTO_REVOCADO",
                    "Has revocado el consentimiento para tratar tus datos de salud. "
                            + "Vuelve a darlo en tu cuenta para usar esta función");
        }
        return true;
    }

    /**
     * El asistente de una cuenta con el rol ADMIN es el del panel de administración: no trata datos de salud
     * (AsistenteServicio), así que no depende del consentimiento.
     */
    private static boolean asistenteDeAdministracion(HttpServletRequest peticion, UsuarioAutenticado usuario) {
        return usuario.getRoles().contains(Rol.ADMIN) && peticion.getRequestURI().contains("/api/v1/asistente");
    }
}
