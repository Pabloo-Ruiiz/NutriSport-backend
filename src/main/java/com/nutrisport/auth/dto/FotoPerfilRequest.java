package com.nutrisport.auth.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Foto de perfil nueva como data URL (JPEG, PNG o WebP en base64, como mucho 512 KB de imagen). */
public record FotoPerfilRequest(
        @Schema(description = "data:image/jpeg;base64,… (también image/png o image/webp)",
                example = "data:image/jpeg;base64,/9j/4AAQSkZJRgABAQ…")
        @NotBlank
        @Size(max = 700_000)
        String foto) {
}
