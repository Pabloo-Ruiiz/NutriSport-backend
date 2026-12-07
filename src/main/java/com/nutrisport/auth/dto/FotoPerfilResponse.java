package com.nutrisport.auth.dto;

import io.swagger.v3.oas.annotations.media.Schema;

/** Foto de perfil como data URL, o null si la cuenta no tiene. */
public record FotoPerfilResponse(
        @Schema(description = "data:image/…;base64,…; null si no hay foto", nullable = true)
        String foto) {
}
