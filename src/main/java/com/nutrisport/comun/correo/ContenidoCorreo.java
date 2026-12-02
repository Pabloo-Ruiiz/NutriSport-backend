package com.nutrisport.comun.correo;

/**
 * Textos de un correo de la cuenta. Rellenan los huecos de {@code correo/plantilla.html} (todos se
 * escapan al pintarse, ver {@link PlantillaCorreo}) y forman la versión en texto plano.
 *
 * @param asunto         asunto del correo
 * @param preencabezado  texto de vista previa que muestra la bandeja de entrada junto al asunto
 * @param etiqueta       rótulo corto sobre el título ("Verificación de cuenta")
 * @param titulo         título principal
 * @param saludo         primera línea ("Hola, Ana:")
 * @param parrafo        explicación de por qué llega el correo y qué hacer
 * @param boton          texto del botón principal
 * @param enlace         destino del botón (también se muestra como enlace de respaldo)
 * @param detalle        información clave destacada (caducidad, consecuencias…)
 * @param nota           nota de seguridad al final ("Si no has sido tú…")
 * @param motivo         por qué recibe el correo (pie)
 */
public record ContenidoCorreo(
        String asunto,
        String preencabezado,
        String etiqueta,
        String titulo,
        String saludo,
        String parrafo,
        String boton,
        String enlace,
        String detalle,
        String nota,
        String motivo) {

    /** Versión en texto plano, para los clientes que no muestran HTML. */
    public String textoPlano() {
        return """
                %s

                %s

                %s:
                %s

                %s

                %s

                El equipo de NutriSport AI
                """.formatted(saludo, parrafo, boton, enlace, detalle, nota);
    }
}
