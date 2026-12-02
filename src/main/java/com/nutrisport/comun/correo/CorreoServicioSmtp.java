package com.nutrisport.comun.correo;

import java.io.IOException;
import java.nio.charset.StandardCharsets;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ClassPathResource;
import org.springframework.mail.MailException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.JavaMailSenderImpl;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClientException;

import com.nutrisport.comun.config.AsyncConfig;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;

/**
 * Envía los correos de la cuenta a buzones reales (Gmail) en HTML con la marca de NutriSport AI y
 * su versión en texto plano. El diseño está en {@code correo/plantilla.html}; la cabecera con el
 * logotipo y el isotipo del pie van incrustados en el mensaje (cid), así se ven sin descargar nada.
 * <p>
 * Canal de envío, por orden (como en MotorLab):
 * <ol>
 *   <li>API de Gmail por HTTPS, si GMAIL_CLIENT_ID, GMAIL_CLIENT_SECRET y GMAIL_REFRESH_TOKEN existen.</li>
 *   <li>SMTP (Gmail: smtp.gmail.com:587 con una contraseña de aplicación), si MAIL_HOST está definido.</li>
 *   <li>Si no hay ninguno, no se envía: se avisa en el log (y, con MAIL_ENLACE_EN_LOG=true, el enlace).</li>
 * </ol>
 * Los enlaces llevan el token en el fragmento ({@code #token=...}): el navegador no lo envía al
 * servidor, así que no queda en los logs de acceso ni en la cabecera Referer.
 * <p>
 * El envío es asíncrono: el registro no espera a Google. Si falla, se registra sin el token ni el
 * contenido y no se propaga; el usuario puede pedir el reenvío.
 */
@Service
public class CorreoServicioSmtp implements CorreoServicio {

    private static final Logger LOG = LoggerFactory.getLogger(CorreoServicioSmtp.class);

    static final String NOMBRE_REMITENTE = "NutriSport AI";
    private static final String CID_CABECERA = "cabecera";
    private static final String CID_ISOTIPO = "isotipo";

    private final ObjectProvider<JavaMailSender> proveedorSmtp;
    private final GmailApiClient gmail;
    private final PlantillaCorreo plantilla;
    private final String hostSmtp;
    private final String remitente;
    private final String urlFrontend;
    private final boolean enlaceEnLog;

    public CorreoServicioSmtp(
            ObjectProvider<JavaMailSender> proveedorSmtp,
            GmailApiClient gmail,
            PlantillaCorreo plantilla,
            @Value("${spring.mail.host:}") String hostSmtp,
            @Value("${app.correo.remitente:}") String remitente,
            @Value("${spring.mail.username:}") String usuarioSmtp,
            @Value("${app.frontend-url}") String urlFrontend,
            @Value("${app.correo.enlace-en-log:false}") boolean enlaceEnLog) {
        this.proveedorSmtp = proveedorSmtp;
        this.gmail = gmail;
        this.plantilla = plantilla;
        this.hostSmtp = hostSmtp;
        // MAIL_FROM vacío en el .env: se envía como la cuenta autenticada (Gmail no admite otro remitente)
        this.remitente = remitente.isBlank() ? usuarioSmtp : remitente;
        // Sin barra final para no generar "//" en los enlaces
        this.urlFrontend = urlFrontend.endsWith("/") ? urlFrontend.substring(0, urlFrontend.length() - 1) : urlFrontend;
        this.enlaceEnLog = enlaceEnLog;
    }

    @Override
    @Async(AsyncConfig.EJECUTOR_CORREO)
    public void enviarVerificacion(String email, String nombre, String token) {
        enviar("verificación de email", email, verificacion(nombre, token));
    }

    @Override
    @Async(AsyncConfig.EJECUTOR_CORREO)
    public void enviarAvisoCuentaExistente(String email) {
        enviar("aviso de cuenta existente", email, avisoCuentaExistente());
    }

    @Override
    @Async(AsyncConfig.EJECUTOR_CORREO)
    public void enviarRecuperacion(String email, String nombre, String token) {
        enviar("recuperación de contraseña", email, recuperacion(nombre, token));
    }

    @Override
    @Async(AsyncConfig.EJECUTOR_CORREO)
    public void enviarCambioEmail(String nuevoEmail, String nombre, String token) {
        enviar("confirmación de cambio de email", nuevoEmail, cambioEmail(nombre, token));
    }

    ContenidoCorreo verificacion(String nombre, String token) {
        return new ContenidoCorreo(
                "Confirma tu email para activar tu cuenta de NutriSport AI",
                "Un último paso: confirma tu email y empieza a planificar tu nutrición deportiva.",
                "Verificación de cuenta",
                "Confirma tu email",
                saludo(nombre),
                "Gracias por unirte a NutriSport AI. Confirma tu dirección de email para activar tu cuenta y empezar "
                        + "a planificar tu alimentación, tus entrenamientos y tus objetivos.",
                "Verificar mi email",
                enlace("/verificar-email", token),
                "El enlace es válido durante 24 horas y solo se puede usar una vez. Si caduca, puedes pedir uno "
                        + "nuevo desde la aplicación.",
                "Si no has creado una cuenta en NutriSport AI, ignora este mensaje: no se activará nada.",
                "Recibes este correo porque se ha creado una cuenta de NutriSport AI con esta dirección.");
    }

    ContenidoCorreo avisoCuentaExistente() {
        return new ContenidoCorreo(
                "Ya tienes una cuenta en NutriSport AI",
                "Alguien ha intentado registrarse con tu email. Si has sido tú, inicia sesión.",
                "Aviso de seguridad",
                "Ya tienes una cuenta",
                "Hola:",
                "Alguien ha intentado crear una cuenta en NutriSport AI con este email, pero ya existe una cuenta "
                        + "con esta dirección. Si has sido tú, inicia sesión con tu contraseña.",
                "Iniciar sesión",
                urlFrontend + "/login",
                "¿No recuerdas tu contraseña? En la pantalla de inicio de sesión pulsa «¿Has olvidado tu "
                        + "contraseña?» y te enviaremos un enlace para crear una nueva.",
                "Si no has sido tú, ignora este mensaje: nadie puede entrar en tu cuenta sin tu contraseña.",
                "Recibes este correo porque alguien ha intentado registrarse con esta dirección.");
    }

    ContenidoCorreo recuperacion(String nombre, String token) {
        return new ContenidoCorreo(
                "Restablece tu contraseña de NutriSport AI",
                "Hemos recibido una solicitud para cambiar tu contraseña.",
                "Seguridad de la cuenta",
                "Restablece tu contraseña",
                saludo(nombre),
                "Hemos recibido una solicitud para restablecer la contraseña de tu cuenta. Pulsa el botón para "
                        + "elegir una nueva.",
                "Elegir nueva contraseña",
                enlace("/restablecer-password", token),
                "El enlace es válido durante 30 minutos y solo se puede usar una vez. Al cambiar la contraseña se "
                        + "cerrarán tus demás sesiones.",
                "Si no has pedido este cambio, ignora este mensaje: tu contraseña actual sigue siendo válida.",
                "Recibes este correo porque se ha pedido restablecer la contraseña de tu cuenta.");
    }

    ContenidoCorreo cambioEmail(String nombre, String token) {
        return new ContenidoCorreo(
                "Confirma tu nuevo email en NutriSport AI",
                "Confirma esta dirección para usarla en tu cuenta de NutriSport AI.",
                "Cambio de email",
                "Confirma tu nuevo email",
                saludo(nombre),
                "Has pedido usar esta dirección como nuevo email de tu cuenta de NutriSport AI. Confírmalo para "
                        + "completar el cambio.",
                "Confirmar nuevo email",
                enlace("/verificar-email", token),
                "El enlace es válido durante 24 horas y solo se puede usar una vez. Hasta que lo confirmes, "
                        + "seguirás entrando con tu email anterior.",
                "Si no has pedido este cambio, ignora este mensaje: tu cuenta seguirá con su email actual.",
                "Recibes este correo porque se ha pedido usar esta dirección en una cuenta de NutriSport AI.");
    }

    private static String saludo(String nombre) {
        return nombre == null || nombre.isBlank() ? "Hola:" : "Hola, " + nombre.strip() + ":";
    }

    /** El token va en el fragmento, nunca en la ruta ni en la query. */
    private String enlace(String ruta, String token) {
        return urlFrontend + ruta + "#token=" + token;
    }

    private void enviar(String tipo, String destinatario, ContenidoCorreo contenido) {
        boolean porApiGmail = gmail.configurado();
        // Con la API de Gmail, JavaMailSenderImpl solo construye el mensaje: no abre ninguna conexión SMTP
        JavaMailSender smtp = porApiGmail
                ? new JavaMailSenderImpl()
                : hostSmtp.isBlank() ? null : proveedorSmtp.getIfAvailable();

        if (smtp == null) {
            LOG.warn("Correo sin configurar (MAIL_HOST o GMAIL_*): no se envía el correo de {}", tipo);
            enlaceAlLog(tipo, contenido);
            return;
        }

        try {
            MimeMessage mensaje = smtp.createMimeMessage();
            MimeMessageHelper ayudante = new MimeMessageHelper(mensaje, true, StandardCharsets.UTF_8.name());
            ayudante.setFrom(remitente, NOMBRE_REMITENTE);
            ayudante.setTo(destinatario);
            ayudante.setSubject(contenido.asunto());
            ayudante.setText(contenido.textoPlano(), plantilla.html(contenido));
            ayudante.addInline(CID_CABECERA, new ClassPathResource("correo/cabecera.png"), "image/png");
            ayudante.addInline(CID_ISOTIPO, new ClassPathResource("correo/isotipo.png"), "image/png");
            if (porApiGmail) {
                gmail.enviar(mensaje);
            } else {
                smtp.send(mensaje);
            }
            LOG.info("Correo de {} enviado", tipo);
        } catch (MailException | MessagingException | IOException | RestClientException e) {
            // Sin la excepción completa: su mensaje puede incluir el destinatario o el contenido (con el token)
            LOG.error("No se pudo enviar el correo de {} ({})", tipo, e.getClass().getSimpleName());
            enlaceAlLog(tipo, contenido);
        }
    }

    /** Solo para desarrollo: el enlace da acceso a la cuenta y no debe acabar en logs reales. */
    private void enlaceAlLog(String tipo, ContenidoCorreo contenido) {
        if (enlaceEnLog) {
            LOG.warn("[MAIL_ENLACE_EN_LOG] Enlace del correo de {}: {}", tipo, contenido.enlace());
        }
    }
}
