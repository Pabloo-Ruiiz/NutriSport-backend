package com.nutrisport.auth.servicio;

import com.nutrisport.auth.dto.FotoPerfilResponse;
import com.nutrisport.auth.entidad.UsuarioFoto;
import com.nutrisport.auth.repositorio.UsuarioFotoRepositorio;
import com.nutrisport.auth.repositorio.UsuarioRepositorio;
import com.nutrisport.auth.seguridad.SeguridadUtils;
import com.nutrisport.comun.dto.ErrorCampo;
import com.nutrisport.comun.excepcion.PeticionInvalidaException;
import com.nutrisport.comun.excepcion.RecursoNoEncontradoException;
import java.util.Base64;
import java.util.List;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Foto de perfil de las cuentas (tabla {@code usuario_foto}). Se recibe y se devuelve como data URL
 * (JPEG, PNG o WebP en base64); se guarda la imagen en binario. Se comprueba que el contenido sea de verdad
 * del tipo declarado y que no pase de {@link #MAX_BYTES}.
 */
@Service
@Transactional
public class FotoPerfilServicio {

    /** Tamaño máximo de la imagen (la aplicación envía un JPEG cuadrado de 320 px, de unos 30 KB). */
    public static final int MAX_BYTES = 512 * 1024;

    private static final Pattern DATA_URL =
            Pattern.compile("^data:(image/(?:jpeg|png|webp));base64,([A-Za-z0-9+/=\\s]+)$");

    private final UsuarioFotoRepositorio fotoRepositorio;
    private final UsuarioRepositorio usuarioRepositorio;
    private final SeguridadUtils seguridadUtils;

    public FotoPerfilServicio(UsuarioFotoRepositorio fotoRepositorio, UsuarioRepositorio usuarioRepositorio,
            SeguridadUtils seguridadUtils) {
        this.fotoRepositorio = fotoRepositorio;
        this.usuarioRepositorio = usuarioRepositorio;
        this.seguridadUtils = seguridadUtils;
    }

    // ---- Usuario autenticado

    @Transactional(readOnly = true)
    public FotoPerfilResponse obtenerPropia() {
        return obtener(seguridadUtils.usuarioActualId());
    }

    public FotoPerfilResponse guardarPropia(String dataUrl) {
        return guardar(seguridadUtils.usuarioActualId(), dataUrl);
    }

    public void eliminarPropia() {
        eliminar(seguridadUtils.usuarioActualId());
    }

    // ---- Cualquier usuario (administración)

    /** La foto del usuario, o {@code foto = null} si no tiene. 404 si el usuario no existe. */
    @Transactional(readOnly = true)
    public FotoPerfilResponse obtener(UUID usuarioId) {
        if (!usuarioRepositorio.existsById(usuarioId)) {
            throw new RecursoNoEncontradoException("El usuario no existe");
        }
        return new FotoPerfilResponse(fotoRepositorio.findByUsuarioId(usuarioId)
                .map(f -> "data:" + f.getTipoMime() + ";base64," + Base64.getEncoder().encodeToString(f.getImagen()))
                .orElse(null));
    }

    /** Guarda (o sustituye) la foto del usuario y la devuelve. 400 si no es una imagen válida. */
    public FotoPerfilResponse guardar(UUID usuarioId, String dataUrl) {
        Matcher m = DATA_URL.matcher(dataUrl == null ? "" : dataUrl.strip());
        if (!m.matches()) {
            throw invalida("Debe ser una imagen JPEG, PNG o WebP en formato data URL");
        }
        String tipo = m.group(1);
        byte[] imagen;
        try {
            imagen = Base64.getMimeDecoder().decode(m.group(2));
        } catch (IllegalArgumentException e) {
            throw invalida("La imagen no está bien codificada");
        }
        if (imagen.length == 0) {
            throw invalida("La imagen está vacía");
        }
        if (imagen.length > MAX_BYTES) {
            throw invalida("La imagen no puede pasar de 512 KB");
        }
        if (!coincideTipo(tipo, imagen)) {
            throw invalida("El contenido no es una imagen " + tipo.substring("image/".length()).toUpperCase());
        }
        UsuarioFoto foto = fotoRepositorio.findByUsuarioId(usuarioId).orElseGet(() -> new UsuarioFoto(usuarioId));
        foto.cambiar(tipo, imagen);
        fotoRepositorio.save(foto);
        return new FotoPerfilResponse("data:" + tipo + ";base64," + Base64.getEncoder().encodeToString(imagen));
    }

    /** Borra la foto del usuario (si no tiene, no hace nada). */
    public void eliminar(UUID usuarioId) {
        fotoRepositorio.borrarDeUsuario(usuarioId);
    }

    /** Firma de los primeros bytes según el tipo declarado. */
    static boolean coincideTipo(String tipo, byte[] b) {
        return switch (tipo) {
            case "image/jpeg" -> b.length > 3 && (b[0] & 0xFF) == 0xFF && (b[1] & 0xFF) == 0xD8 && (b[2] & 0xFF) == 0xFF;
            case "image/png" -> b.length > 8 && (b[0] & 0xFF) == 0x89 && b[1] == 'P' && b[2] == 'N' && b[3] == 'G';
            case "image/webp" -> b.length > 12 && b[0] == 'R' && b[1] == 'I' && b[2] == 'F' && b[3] == 'F'
                    && b[8] == 'W' && b[9] == 'E' && b[10] == 'B' && b[11] == 'P';
            default -> false;
        };
    }

    private static PeticionInvalidaException invalida(String mensaje) {
        return new PeticionInvalidaException("La petición contiene datos no válidos",
                List.of(new ErrorCampo("foto", mensaje)));
    }
}
