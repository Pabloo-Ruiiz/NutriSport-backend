package com.nutrisport.recetas.dto;

/**
 * Autoría de la foto de una receta cuando viene de un banco de fotos (Pexels pide enlazar a Pexels y, si se puede,
 * al fotógrafo).
 *
 * @param autor     nombre del fotógrafo
 * @param autorUrl  perfil del fotógrafo
 * @param fuente    nombre del banco de fotos ("Pexels")
 * @param fuenteUrl página de la foto en el banco de fotos
 */
public record CreditoImagen(String autor, String autorUrl, String fuente, String fuenteUrl) {
}
