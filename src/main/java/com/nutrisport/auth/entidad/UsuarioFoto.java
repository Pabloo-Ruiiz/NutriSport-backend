package com.nutrisport.auth.entidad;

import com.nutrisport.comun.entidad.EntidadBase;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import java.util.UUID;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

/** Foto de perfil de una cuenta (tabla {@code usuario_foto}, una por usuario). */
@Entity
@Table(name = "usuario_foto")
public class UsuarioFoto extends EntidadBase {

    @Column(name = "usuario_id", nullable = false, updatable = false)
    private UUID usuarioId;

    /** image/jpeg, image/png o image/webp. */
    @Column(name = "tipo_mime", nullable = false, length = 20)
    private String tipoMime;

    @JdbcTypeCode(SqlTypes.VARBINARY)
    @Column(name = "imagen", nullable = false)
    private byte[] imagen;

    protected UsuarioFoto() {
    }

    public UsuarioFoto(UUID usuarioId) {
        this.usuarioId = usuarioId;
    }

    public UUID getUsuarioId() {
        return usuarioId;
    }

    public String getTipoMime() {
        return tipoMime;
    }

    public byte[] getImagen() {
        return imagen;
    }

    public void cambiar(String tipoMime, byte[] imagen) {
        this.tipoMime = tipoMime;
        this.imagen = imagen;
    }
}
