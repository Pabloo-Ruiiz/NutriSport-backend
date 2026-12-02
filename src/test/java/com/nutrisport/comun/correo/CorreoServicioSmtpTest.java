package com.nutrisport.comun.correo;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import java.util.List;
import java.util.Properties;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;
import org.springframework.mail.MailSendException;
import org.springframework.mail.javamail.JavaMailSender;

import jakarta.mail.Session;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

/**
 * Correos de la cuenta en HTML con la marca: contenido, plantilla y envío (sin red: el SMTP y la API
 * de Gmail son mocks).
 */
@ExtendWith(OutputCaptureExtension.class)
class CorreoServicioSmtpTest {

    private static final String TOKEN = "TokenSecretoDePrueba_abc123";
    private static final String FRONTEND = "http://localhost:4200/";

    private final JavaMailSender mailSender = mock(JavaMailSender.class);
    @SuppressWarnings("unchecked")
    private final ObjectProvider<JavaMailSender> proveedor = mock(ObjectProvider.class);
    private final GmailApiClient gmail = mock(GmailApiClient.class);
    private final PlantillaCorreo plantilla = new PlantillaCorreo();

    @BeforeEach
    void preparar() {
        when(proveedor.getIfAvailable()).thenReturn(mailSender);
        when(mailSender.createMimeMessage()).thenAnswer(i -> new MimeMessage(Session.getInstance(new Properties())));
        when(gmail.configurado()).thenReturn(false);
    }

    /** Con SMTP (MAIL_HOST definido) y remitente vacío: se envía como la cuenta autenticada. */
    private CorreoServicioSmtp servicio() {
        return new CorreoServicioSmtp(proveedor, gmail, plantilla, "smtp.gmail.com", "", "cuenta@gmail.com", FRONTEND,
                false);
    }

    @Test
    void verificacionSeEnviaEnHtmlConElRemitenteDeLaCuenta() throws Exception {
        servicio().enviarVerificacion("ana@gmail.com", "Ana", TOKEN);

        MimeMessage mensaje = mensajeEnviado();
        InternetAddress remitente = (InternetAddress) mensaje.getFrom()[0];
        assertThat(remitente.getAddress()).isEqualTo("cuenta@gmail.com");
        assertThat(remitente.getPersonal()).isEqualTo("NutriSport AI");
        assertThat(mensaje.getAllRecipients()).extracting(Object::toString).containsExactly("ana@gmail.com");
        assertThat(mensaje.getSubject()).isEqualTo("Confirma tu email para activar tu cuenta de NutriSport AI");
        // Texto plano + HTML + las dos imágenes incrustadas (cabecera e isotipo)
        assertThat(mensaje.getContent()).isInstanceOf(jakarta.mail.internet.MimeMultipart.class);
    }

    @Test
    void elTokenVaEnElFragmentoYCadaCorreoApuntaASuPantalla() {
        CorreoServicioSmtp s = servicio();
        assertThat(s.verificacion("Ana", TOKEN).enlace())
                .isEqualTo("http://localhost:4200/verificar-email#token=" + TOKEN)
                .doesNotContain("?token=");
        assertThat(s.recuperacion("Ana", TOKEN).enlace())
                .isEqualTo("http://localhost:4200/restablecer-password#token=" + TOKEN);
        assertThat(s.recuperacion("Ana", TOKEN).detalle()).contains("30 minutos");
        assertThat(s.cambioEmail("Ana", TOKEN).enlace())
                .isEqualTo("http://localhost:4200/verificar-email#token=" + TOKEN);
        assertThat(s.verificacion("Ana", TOKEN).detalle()).contains("24 horas");
    }

    @Test
    void avisoDeCuentaExistenteNoLlevaToken() {
        ContenidoCorreo aviso = servicio().avisoCuentaExistente();
        assertThat(aviso.enlace()).isEqualTo("http://localhost:4200/login");
        assertThat(plantilla.html(aviso)).contains("Ya tienes una cuenta").doesNotContain("token");
    }

    @Test
    void cadaCorreoRellenaTodosLosHuecosConElLogoYElBoton() {
        CorreoServicioSmtp s = servicio();
        for (ContenidoCorreo c : List.of(
                s.verificacion("Ana", TOKEN),
                s.recuperacion("Ana", TOKEN),
                s.cambioEmail("Ana", TOKEN),
                s.avisoCuentaExistente())) {
            String html = plantilla.html(c);
            assertThat(html).doesNotContain("{{").contains("cid:cabecera", "cid:isotipo", c.titulo(), c.boton());
            assertThat(c.textoPlano()).startsWith(c.saludo()).contains(c.enlace());
        }
    }

    @Test
    void elNombreSeEscapaYNoPuedeInyectarHtmlNiHuecos() {
        String html = plantilla.html(servicio().verificacion("<b>Eva</b> {{enlace}}", TOKEN));
        assertThat(html).contains("Hola, &lt;b&gt;Eva&lt;/b&gt; {{enlace}}:").doesNotContain("<b>Eva</b>");
        assertThat(servicio().verificacion("  ", TOKEN).saludo()).isEqualTo("Hola:");
    }

    @Test
    void unFalloDeEnvioNoSePropagaNiRegistraElTokenNiElDestinatario(CapturedOutput salida) {
        doThrow(new MailSendException("Fallo SMTP con " + TOKEN)).when(mailSender).send(any(MimeMessage.class));

        assertThatCode(() -> servicio().enviarRecuperacion("ana@gmail.com", "Ana", TOKEN)).doesNotThrowAnyException();

        assertThat(salida.getAll())
                .contains("No se pudo enviar el correo de recuperación de contraseña")
                .doesNotContain(TOKEN)
                .doesNotContain("ana@gmail.com");
    }

    @Test
    void conLaApiDeGmailNoUsaElSmtp() throws Exception {
        when(gmail.configurado()).thenReturn(true);
        servicio().enviarVerificacion("ana@gmail.com", "Ana", TOKEN);
        verify(gmail).enviar(any(MimeMessage.class));
        verify(mailSender, never()).send(any(MimeMessage.class));
    }

    @Test
    void sinSmtpNiApiDeGmailNoIntentaEnviar() {
        CorreoServicioSmtp sinConfigurar =
                new CorreoServicioSmtp(proveedor, gmail, plantilla, "", "", "", FRONTEND, false);
        assertThatCode(() -> sinConfigurar.enviarVerificacion("ana@gmail.com", "Ana", TOKEN))
                .doesNotThrowAnyException();
        verifyNoInteractions(mailSender);
    }

    private MimeMessage mensajeEnviado() {
        ArgumentCaptor<MimeMessage> captor = ArgumentCaptor.forClass(MimeMessage.class);
        verify(mailSender).send(captor.capture());
        return captor.getValue();
    }
}
