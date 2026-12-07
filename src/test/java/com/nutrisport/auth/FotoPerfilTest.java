package com.nutrisport.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.nutrisport.IntegracionBase;
import com.nutrisport.auth.repositorio.UsuarioFotoRepositorio;
import java.util.Base64;
import java.util.UUID;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

/** Foto de perfil: la propia (GET/PUT/DELETE /cuenta/foto) y la que ve un administrador. */
@AutoConfigureMockMvc
class FotoPerfilTest extends IntegracionBase {

    /** Cabecera JPEG mínima (FF D8 FF E0) seguida de relleno. */
    private static final byte[] JPEG = {(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, (byte) 0xE0, 0, 16, 'J', 'F', 'I', 'F'};
    private static final String DATA_URL_JPEG = "data:image/jpeg;base64," + Base64.getEncoder().encodeToString(JPEG);

    private final MockMvc mockMvc;
    private final UsuarioFotoRepositorio fotoRepositorio;
    private final JdbcTemplate jdbc;

    @Autowired
    FotoPerfilTest(MockMvc mockMvc, UsuarioFotoRepositorio fotoRepositorio, JdbcTemplate jdbc) {
        this.mockMvc = mockMvc;
        this.fotoRepositorio = fotoRepositorio;
        this.jdbc = jdbc;
    }

    @AfterEach
    void limpiar() {
        jdbc.execute("TRUNCATE usuario CASCADE");
    }

    @Test
    void elUsuarioGuardaCambiaYBorraSuFoto() throws Exception {
        UsuarioConToken ana = crearUsuarioYToken();

        mockMvc.perform(get("/api/v1/cuenta/foto").header("Authorization", ana.cabeceraAutorizacion()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.foto").doesNotExist());

        guardar(ana, DATA_URL_JPEG).andExpect(status().isOk()).andExpect(jsonPath("$.foto").value(DATA_URL_JPEG));
        mockMvc.perform(get("/api/v1/cuenta/foto").header("Authorization", ana.cabeceraAutorizacion()))
                .andExpect(jsonPath("$.foto").value(DATA_URL_JPEG));

        // Sustituye la anterior: sigue habiendo una sola.
        guardar(ana, DATA_URL_JPEG).andExpect(status().isOk());
        assertThat(fotoRepositorio.count()).isEqualTo(1);

        mockMvc.perform(delete("/api/v1/cuenta/foto").header("Authorization", ana.cabeceraAutorizacion()))
                .andExpect(status().isNoContent());
        assertThat(fotoRepositorio.findByUsuarioId(ana.usuario().getId())).isEmpty();
    }

    @Test
    void rechazaLoQueNoEsUnaImagenValida() throws Exception {
        UsuarioConToken ana = crearUsuarioYToken();
        guardar(ana, "https://ejemplo.com/foto.jpg").andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors[0].campo").value("foto"));
        // Dice JPEG pero el contenido es texto.
        guardar(ana, "data:image/jpeg;base64," + Base64.getEncoder().encodeToString("hola".getBytes()))
                .andExpect(status().isBadRequest());
        guardar(ana, "data:image/gif;base64,R0lGODlh").andExpect(status().isBadRequest());
        // Más de 512 KB.
        byte[] grande = new byte[600 * 1024];
        System.arraycopy(JPEG, 0, grande, 0, JPEG.length);
        guardar(ana, "data:image/jpeg;base64," + Base64.getEncoder().encodeToString(grande))
                .andExpect(status().isBadRequest());
        assertThat(fotoRepositorio.count()).isZero();
    }

    @Test
    void elAdministradorVeLaFotoDeUnUsuarioYUnDeportistaNo() throws Exception {
        UsuarioConToken ana = crearUsuarioYToken();
        UsuarioConToken luis = crearUsuarioYToken();
        UsuarioConToken admin = crearAdminYToken();
        guardar(ana, DATA_URL_JPEG).andExpect(status().isOk());

        String ruta = "/api/v1/admin/usuarios/" + ana.usuario().getId() + "/foto";
        mockMvc.perform(get(ruta).header("Authorization", admin.cabeceraAutorizacion()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.foto").value(DATA_URL_JPEG));
        mockMvc.perform(get("/api/v1/admin/usuarios/" + luis.usuario().getId() + "/foto")
                        .header("Authorization", admin.cabeceraAutorizacion()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.foto").doesNotExist());
        mockMvc.perform(get("/api/v1/admin/usuarios/" + UUID.randomUUID() + "/foto")
                        .header("Authorization", admin.cabeceraAutorizacion()))
                .andExpect(status().isNotFound());

        mockMvc.perform(get(ruta).header("Authorization", luis.cabeceraAutorizacion()))
                .andExpect(status().isForbidden());
        mockMvc.perform(get(ruta)).andExpect(status().isUnauthorized());
    }

    private ResultActions guardar(UsuarioConToken usuario, String dataUrl) throws Exception {
        return mockMvc.perform(put("/api/v1/cuenta/foto").header("Authorization", usuario.cabeceraAutorizacion())
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"foto\":\"" + dataUrl + "\"}"));
    }
}
