package com.nutrisport.integracion.pexels;

/**
 * Una foto de Pexels.
 *
 * @param url       imagen apaisada lista para mostrar ({@code src.landscape}, o {@code src.large})
 * @param autor     fotógrafo
 * @param autorUrl  perfil del fotógrafo en Pexels
 * @param paginaUrl página de la foto en Pexels
 */
public record FotoExternaDto(String url, String autor, String autorUrl, String paginaUrl) {
}
