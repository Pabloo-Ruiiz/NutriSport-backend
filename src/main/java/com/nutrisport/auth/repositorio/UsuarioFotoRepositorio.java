package com.nutrisport.auth.repositorio;

import com.nutrisport.auth.entidad.UsuarioFoto;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

/** Acceso a la tabla {@code usuario_foto}. */
public interface UsuarioFotoRepositorio extends JpaRepository<UsuarioFoto, UUID> {

    Optional<UsuarioFoto> findByUsuarioId(UUID usuarioId);

    /** Devuelve cuántas fotos se han borrado (0 o 1). */
    @Modifying
    @Query("delete from UsuarioFoto f where f.usuarioId = :usuarioId")
    int borrarDeUsuario(@Param("usuarioId") UUID usuarioId);
}
