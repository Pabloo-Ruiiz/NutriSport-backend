-- Generado por docker/postgres/generar-sql-inicial.sh (datos de ejemplo: true)
-- el 2026-12-07T18:05:20Z. No lo edites a mano: vuelve a ejecutar el script.
--
-- PostgreSQL database dump
--

\restrict WyIa9hF7jedhPjmp2cOfkbxwwtdUA5pVDT331cZongbhrVhNz6zq2vNNyHo6Yph

-- Dumped from database version 16.16
-- Dumped by pg_dump version 16.16

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pg_trgm; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;


--
-- Name: EXTENSION pg_trgm; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_trgm IS 'text similarity measurement and index searching based on trigrams';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alimento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alimento (
    id uuid NOT NULL,
    nombre character varying(150) NOT NULL,
    nombre_normalizado character varying(150) NOT NULL,
    marca character varying(80),
    categoria_id uuid NOT NULL,
    codigo_barras character varying(14),
    preparacion character varying(10) DEFAULT 'OTRA'::character varying NOT NULL,
    kcal100 numeric(7,2) NOT NULL,
    proteinas100 numeric(7,2) NOT NULL,
    carbohidratos100 numeric(7,2) NOT NULL,
    grasas100 numeric(7,2) NOT NULL,
    azucares100 numeric(7,2),
    saturadas100 numeric(7,2),
    fibra100 numeric(7,2),
    sal100 numeric(7,2),
    unidad_base character varying(2) NOT NULL,
    porciones jsonb DEFAULT '[]'::jsonb NOT NULL,
    alergenos_contiene text[] DEFAULT '{}'::text[] NOT NULL,
    alergenos_trazas text[] DEFAULT '{}'::text[] NOT NULL,
    alergenos_revisados boolean DEFAULT false NOT NULL,
    contiene_lactosa boolean DEFAULT false NOT NULL,
    apto_vegano boolean NOT NULL,
    apto_vegetariano boolean NOT NULL,
    apto_pescetariano boolean NOT NULL,
    fuente character varying(20) NOT NULL,
    referencia_externa character varying(80),
    visibilidad character varying(10) NOT NULL,
    propietario_id uuid,
    validado boolean DEFAULT false NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    ingredientes_texto text,
    imagen_url character varying(300),
    racion_gramos numeric(7,1),
    racion_descripcion character varying(60),
    CONSTRAINT ck_alimento_alergenos_contiene CHECK ((alergenos_contiene <@ ARRAY['GLUTEN'::text, 'CRUSTACEOS'::text, 'HUEVOS'::text, 'PESCADO'::text, 'CACAHUETES'::text, 'SOJA'::text, 'LACTEOS'::text, 'FRUTOS_DE_CASCARA'::text, 'APIO'::text, 'MOSTAZA'::text, 'SESAMO'::text, 'SULFITOS'::text, 'ALTRAMUCES'::text, 'MOLUSCOS'::text])),
    CONSTRAINT ck_alimento_alergenos_trazas CHECK ((alergenos_trazas <@ ARRAY['GLUTEN'::text, 'CRUSTACEOS'::text, 'HUEVOS'::text, 'PESCADO'::text, 'CACAHUETES'::text, 'SOJA'::text, 'LACTEOS'::text, 'FRUTOS_DE_CASCARA'::text, 'APIO'::text, 'MOSTAZA'::text, 'SESAMO'::text, 'SULFITOS'::text, 'ALTRAMUCES'::text, 'MOLUSCOS'::text])),
    CONSTRAINT ck_alimento_azucares100 CHECK ((azucares100 >= (0)::numeric)),
    CONSTRAINT ck_alimento_carbohidratos100 CHECK ((carbohidratos100 >= (0)::numeric)),
    CONSTRAINT ck_alimento_fibra100 CHECK ((fibra100 >= (0)::numeric)),
    CONSTRAINT ck_alimento_fuente CHECK (((fuente)::text = ANY ((ARRAY['BEDCA'::character varying, 'USDA'::character varying, 'OPEN_FOOD_FACTS'::character varying, 'ADMIN'::character varying, 'USUARIO'::character varying, 'OCR'::character varying])::text[]))),
    CONSTRAINT ck_alimento_grasas100 CHECK ((grasas100 >= (0)::numeric)),
    CONSTRAINT ck_alimento_kcal100 CHECK ((kcal100 >= (0)::numeric)),
    CONSTRAINT ck_alimento_porciones CHECK ((jsonb_typeof(porciones) = 'array'::text)),
    CONSTRAINT ck_alimento_preparacion CHECK (((preparacion)::text = ANY ((ARRAY['CRUDO'::character varying, 'COCIDO'::character varying, 'PLANCHA'::character varying, 'FRITO'::character varying, 'HORNO'::character varying, 'ENVASADO'::character varying, 'OTRA'::character varying])::text[]))),
    CONSTRAINT ck_alimento_privado_con_propietario CHECK ((((visibilidad)::text <> 'PRIVADO'::text) OR (propietario_id IS NOT NULL))),
    CONSTRAINT ck_alimento_proteinas100 CHECK ((proteinas100 >= (0)::numeric)),
    CONSTRAINT ck_alimento_racion_gramos CHECK (((racion_gramos IS NULL) OR (racion_gramos > (0)::numeric))),
    CONSTRAINT ck_alimento_sal100 CHECK ((sal100 >= (0)::numeric)),
    CONSTRAINT ck_alimento_saturadas100 CHECK ((saturadas100 >= (0)::numeric)),
    CONSTRAINT ck_alimento_unidad_base CHECK (((unidad_base)::text = ANY ((ARRAY['G'::character varying, 'ML'::character varying])::text[]))),
    CONSTRAINT ck_alimento_visibilidad CHECK (((visibilidad)::text = ANY ((ARRAY['PUBLICO'::character varying, 'PRIVADO'::character varying])::text[])))
);


--
-- Name: TABLE alimento; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.alimento IS 'Catálogo de alimentos con valores por 100 g o 100 ml y su fuente (trazabilidad, OBJ-04). Los usados en registros no se borran: activo = false.';


--
-- Name: COLUMN alimento.nombre_normalizado; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.alimento.nombre_normalizado IS 'Nombre en minúsculas, sin tildes y con los espacios colapsados; lo rellena la aplicación.';


--
-- Name: COLUMN alimento.porciones; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.alimento.porciones IS 'Medidas caseras: [{"nombre": "unidad mediana", "gramos": 120}].';


--
-- Name: COLUMN alimento.alergenos_revisados; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.alimento.alergenos_revisados IS 'false hasta que un administrador revisa los alérgenos; si es false se excluye de los menús de usuarios con alergias estrictas.';


--
-- Name: COLUMN alimento.racion_gramos; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.alimento.racion_gramos IS 'Ración del envase en gramos (o ml), si el proveedor la informa.';


--
-- Name: alimento_fuente; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alimento_fuente (
    id uuid NOT NULL,
    alimento_id uuid NOT NULL,
    proveedor character varying(20) NOT NULL,
    referencia_externa character varying(40) NOT NULL,
    url character varying(300),
    licencia character varying(20),
    sincronizado_en timestamp with time zone NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_alimento_fuente_proveedor CHECK (((proveedor)::text = ANY ((ARRAY['OPEN_FOOD_FACTS'::character varying, 'USDA'::character varying, 'BEDCA'::character varying])::text[])))
);


--
-- Name: TABLE alimento_fuente; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.alimento_fuente IS 'Procedencia de un alimento en cada proveedor externo. Un alimento puede tener varias; los de Open Food Facts quedan identificados para poder compartirlos bajo ODbL sin mezclarlos con datos propios.';


--
-- Name: COLUMN alimento_fuente.licencia; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.alimento_fuente.licencia IS 'Licencia de los datos del proveedor: ODbL (Open Food Facts), CC0 (USDA)...';


--
-- Name: alimento_registrado; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alimento_registrado (
    id uuid NOT NULL,
    registro_comida_id uuid NOT NULL,
    alimento_id uuid NOT NULL,
    cantidad numeric(8,2) NOT NULL,
    unidad character varying(40) NOT NULL,
    gramos numeric(7,1) NOT NULL,
    kcal numeric(7,1) NOT NULL,
    proteina numeric(7,1) NOT NULL,
    carbohidratos numeric(7,1) NOT NULL,
    grasa numeric(7,1) NOT NULL,
    origen_ia boolean DEFAULT false NOT NULL,
    confianza_ia numeric(3,2),
    orden smallint NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_alimento_registrado_cantidad CHECK ((cantidad > (0)::numeric)),
    CONSTRAINT ck_alimento_registrado_confianza_ia CHECK (((confianza_ia >= (0)::numeric) AND (confianza_ia <= (1)::numeric))),
    CONSTRAINT ck_alimento_registrado_gramos CHECK (((gramos > (0)::numeric) AND (gramos <= (5000)::numeric))),
    CONSTRAINT ck_alimento_registrado_nutrientes CHECK (((kcal >= (0)::numeric) AND (proteina >= (0)::numeric) AND (carbohidratos >= (0)::numeric) AND (grasa >= (0)::numeric))),
    CONSTRAINT ck_alimento_registrado_orden CHECK ((orden >= 0))
);


--
-- Name: TABLE alimento_registrado; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.alimento_registrado IS 'Alimento de una comida con la cantidad introducida, sus gramos y una instantánea de sus nutrientes en el momento del registro.';


--
-- Name: COLUMN alimento_registrado.unidad; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.alimento_registrado.unidad IS 'Unidad introducida por el usuario: g, ml o el nombre de una porción casera ("unidad mediana").';


--
-- Name: analisis_imagen; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.analisis_imagen (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    tipo character varying(10) NOT NULL,
    imagen_key character varying(300),
    miniatura_key character varying(300),
    estado character varying(12) NOT NULL,
    tipo_comida character varying(15),
    descripcion_usuario character varying(500),
    proveedor character varying(40),
    modelo character varying(80),
    version_prompt character varying(20),
    resultado_bruto jsonb,
    candidatos jsonb,
    correcciones jsonb,
    latencia_ms integer,
    coste_estimado numeric(10,6),
    registro_comida_id uuid,
    alimento_creado_id uuid,
    error_mensaje character varying(300),
    completado_en timestamp with time zone,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_analisis_imagen_estado CHECK (((estado)::text = ANY ((ARRAY['PENDIENTE'::character varying, 'PROCESANDO'::character varying, 'COMPLETADO'::character varying, 'FALLIDO'::character varying, 'CONFIRMADO'::character varying, 'DESCARTADO'::character varying])::text[]))),
    CONSTRAINT ck_analisis_imagen_tipo CHECK (((tipo)::text = ANY ((ARRAY['COMIDA'::character varying, 'ETIQUETA'::character varying])::text[]))),
    CONSTRAINT ck_analisis_imagen_tipo_comida CHECK (((tipo_comida)::text = ANY ((ARRAY['DESAYUNO'::character varying, 'MEDIA_MANANA'::character varying, 'COMIDA'::character varying, 'MERIENDA'::character varying, 'CENA'::character varying, 'PRE_ENTRENO'::character varying, 'POST_ENTRENO'::character varying, 'OTRO'::character varying])::text[]))),
    CONSTRAINT ck_analisis_imagen_valores CHECK (((latencia_ms >= 0) AND (coste_estimado >= (0)::numeric)))
);


--
-- Name: TABLE analisis_imagen; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.analisis_imagen IS 'Análisis de una foto con IA. La IA solo identifica alimentos y estima cantidades; los nutrientes salen del catálogo (§4.1).';


--
-- Name: COLUMN analisis_imagen.correcciones; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.analisis_imagen.correcciones IS 'Diferencias entre la propuesta de la IA y lo que confirmó el usuario, para medir la precisión real.';


--
-- Name: auditoria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditoria (
    id uuid NOT NULL,
    admin_id uuid,
    accion character varying(60) NOT NULL,
    entidad character varying(40) NOT NULL,
    entidad_id character varying(60),
    detalle jsonb,
    ip character varying(45),
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL
);


--
-- Name: TABLE auditoria; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.auditoria IS 'Acciones de administración (quién, qué, sobre qué entidad, desde qué IP y con qué detalle). Solo se inserta, nunca se modifica.';


--
-- Name: COLUMN auditoria.ip; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.auditoria.ip IS 'IP de la petición (hasta 45 caracteres para IPv6).';


--
-- Name: categoria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categoria (
    id uuid NOT NULL,
    nombre character varying(80) NOT NULL,
    tipo character varying(10) NOT NULL,
    padre_id uuid,
    seccion_compra character varying(40),
    orden smallint DEFAULT 0 NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    codigo_externo character varying(40),
    CONSTRAINT ck_categoria_codigo_externo CHECK ((((tipo)::text = 'RECETA'::text) OR (codigo_externo IS NULL))),
    CONSTRAINT ck_categoria_seccion_compra CHECK ((((tipo)::text = 'ALIMENTO'::text) OR (seccion_compra IS NULL))),
    CONSTRAINT ck_categoria_tipo CHECK (((tipo)::text = ANY ((ARRAY['ALIMENTO'::character varying, 'RECETA'::character varying])::text[])))
);


--
-- Name: TABLE categoria; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.categoria IS 'Categorías de alimentos y de recetas (jerárquicas). seccion_compra agrupa la lista de la compra por sección del supermercado.';


--
-- Name: COLUMN categoria.codigo_externo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.categoria.codigo_externo IS 'strCategory de TheMealDB equivalente (p. ej. Chicken para Pollo). Solo en categorías de recetas.';


--
-- Name: comida_planificada; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.comida_planificada (
    id uuid NOT NULL,
    menu_semanal_id uuid NOT NULL,
    fecha date NOT NULL,
    tipo_comida character varying(15) NOT NULL,
    receta_id uuid NOT NULL,
    raciones numeric(4,2) NOT NULL,
    bloqueada boolean DEFAULT false NOT NULL,
    consumida boolean DEFAULT false NOT NULL,
    registro_comida_id uuid,
    orden smallint NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_comida_planificada_raciones CHECK (((raciones > (0)::numeric) AND (raciones <= (10)::numeric))),
    CONSTRAINT ck_comida_planificada_registro CHECK (((registro_comida_id IS NULL) OR consumida)),
    CONSTRAINT ck_comida_planificada_tipo_comida CHECK (((tipo_comida)::text = ANY ((ARRAY['DESAYUNO'::character varying, 'MEDIA_MANANA'::character varying, 'COMIDA'::character varying, 'MERIENDA'::character varying, 'CENA'::character varying, 'PRE_ENTRENO'::character varying, 'POST_ENTRENO'::character varying, 'OTRO'::character varying])::text[])))
);


--
-- Name: TABLE comida_planificada; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.comida_planificada IS 'Comida de un menú: una receta con sus raciones en una fecha y franja. bloqueada = no cambia al regenerar; consumida = el usuario la ha comido (y puede tener su registro_comida).';


--
-- Name: conversacion_ia; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversacion_ia (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    titulo character varying(100),
    archivada boolean DEFAULT false NOT NULL,
    ultimo_mensaje_en timestamp with time zone,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL
);


--
-- Name: TABLE conversacion_ia; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.conversacion_ia IS 'Conversación de un usuario con el asistente de IA (§3.H).';


--
-- Name: entrenamiento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.entrenamiento (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    tipo_actividad_codigo character varying(40) NOT NULL,
    fecha_hora timestamp with time zone NOT NULL,
    duracion_min smallint NOT NULL,
    intensidad character varying(5) NOT NULL,
    rpe smallint,
    estado character varying(11) NOT NULL,
    kcal_estimadas numeric(7,1) NOT NULL,
    distancia_km numeric(6,2),
    notas character varying(500),
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_entrenamiento_distancia_km CHECK ((distancia_km >= (0)::numeric)),
    CONSTRAINT ck_entrenamiento_duracion_min CHECK (((duracion_min >= 1) AND (duracion_min <= 600))),
    CONSTRAINT ck_entrenamiento_estado CHECK (((estado)::text = ANY ((ARRAY['PLANIFICADO'::character varying, 'REALIZADO'::character varying, 'OMITIDO'::character varying])::text[]))),
    CONSTRAINT ck_entrenamiento_intensidad CHECK (((intensidad)::text = ANY ((ARRAY['BAJA'::character varying, 'MEDIA'::character varying, 'ALTA'::character varying])::text[]))),
    CONSTRAINT ck_entrenamiento_kcal_estimadas CHECK ((kcal_estimadas >= (0)::numeric)),
    CONSTRAINT ck_entrenamiento_rpe CHECK (((rpe >= 1) AND (rpe <= 10)))
);


--
-- Name: TABLE entrenamiento; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.entrenamiento IS 'Entrenamientos planificados o realizados. kcal_estimadas es el gasto neto (§3.G); solo PLANIFICADO y REALIZADO cuentan para el objetivo diario.';


--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flyway_schema_history (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


--
-- Name: insight; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.insight (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    tipo character varying(40) NOT NULL,
    severidad character varying(12) NOT NULL,
    titulo character varying(120) NOT NULL,
    texto character varying(600) NOT NULL,
    datos jsonb DEFAULT '{}'::jsonb NOT NULL,
    periodo_desde date NOT NULL,
    periodo_hasta date NOT NULL,
    vigente boolean DEFAULT true NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_insight_datos CHECK ((jsonb_typeof(datos) = 'object'::text)),
    CONSTRAINT ck_insight_periodo CHECK ((periodo_hasta >= periodo_desde)),
    CONSTRAINT ck_insight_severidad CHECK (((severidad)::text = ANY ((ARRAY['INFO'::character varying, 'POSITIVO'::character varying, 'ADVERTENCIA'::character varying])::text[]))),
    CONSTRAINT ck_insight_tipo CHECK (((tipo)::text = ANY ((ARRAY['PROTEINA_BAJA'::character varying, 'CARBOHIDRATOS_ENTRENO_BAJOS'::character varying, 'REPARTO_PROTEINA_BUENO'::character varying, 'DIAS_SIN_REGISTRO'::character varying, 'TENDENCIA_PESO'::character varying])::text[])))
);


--
-- Name: TABLE insight; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.insight IS 'Patrón detectado por las reglas estadísticas de §4.6 en los datos de un usuario. Las cifras están en datos; título y texto se redactan a partir de ellas (la IA, si se usa, solo añade un consejo sin cifras nuevas).';


--
-- Name: lista_compra; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lista_compra (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    menu_semanal_id uuid,
    nombre character varying(100) NOT NULL,
    fecha_desde date,
    fecha_hasta date,
    estado character varying(10) NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_lista_compra_estado CHECK (((estado)::text = ANY ((ARRAY['ACTIVA'::character varying, 'COMPLETADA'::character varying])::text[]))),
    CONSTRAINT ck_lista_compra_fechas CHECK ((((fecha_desde IS NULL) = (fecha_hasta IS NULL)) AND ((fecha_hasta IS NULL) OR (fecha_hasta >= fecha_desde))))
);


--
-- Name: TABLE lista_compra; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.lista_compra IS 'Lista de la compra de un usuario, generada desde un menú (rango fecha_desde–fecha_hasta) o creada a mano.';


--
-- Name: mapeo_ingrediente; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mapeo_ingrediente (
    id uuid NOT NULL,
    nombre_normalizado character varying(100) NOT NULL,
    alimento_id uuid,
    metodo character varying(10) NOT NULL,
    confianza numeric(3,2),
    revisado boolean DEFAULT false NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_mapeo_ingrediente_confianza CHECK (((confianza IS NULL) OR ((confianza >= (0)::numeric) AND (confianza <= (1)::numeric)))),
    CONSTRAINT ck_mapeo_ingrediente_metodo CHECK (((metodo)::text = ANY ((ARRAY['AUTOMATICO'::character varying, 'MANUAL'::character varying])::text[])))
);


--
-- Name: TABLE mapeo_ingrediente; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.mapeo_ingrediente IS 'Emparejamiento de un nombre de ingrediente (TheMealDB) con un alimento del catálogo, que puede venir de USDA. Evita repetir búsquedas y el administrador lo puede corregir (MANUAL).';


--
-- Name: mensaje_ia; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mensaje_ia (
    id uuid NOT NULL,
    conversacion_id uuid NOT NULL,
    rol character varying(12) NOT NULL,
    contenido text NOT NULL,
    herramientas_usadas jsonb DEFAULT '[]'::jsonb NOT NULL,
    tokens_entrada integer,
    tokens_salida integer,
    valoracion smallint,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_mensaje_ia_herramientas CHECK ((jsonb_typeof(herramientas_usadas) = 'array'::text)),
    CONSTRAINT ck_mensaje_ia_rol CHECK (((rol)::text = ANY ((ARRAY['USUARIO'::character varying, 'ASISTENTE'::character varying, 'HERRAMIENTA'::character varying])::text[]))),
    CONSTRAINT ck_mensaje_ia_tokens CHECK ((((tokens_entrada IS NULL) OR (tokens_entrada >= 0)) AND ((tokens_salida IS NULL) OR (tokens_salida >= 0)))),
    CONSTRAINT ck_mensaje_ia_valoracion CHECK ((valoracion = ANY (ARRAY['-1'::integer, 1])))
);


--
-- Name: TABLE mensaje_ia; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.mensaje_ia IS 'Mensaje de una conversación con el asistente. Las cifras del usuario de una respuesta salen de las herramientas de solo lectura registradas en herramientas_usadas, nunca de la memoria del modelo (§4.4).';


--
-- Name: menu_semanal; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.menu_semanal (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    nombre character varying(100) NOT NULL,
    tipo character varying(8) NOT NULL,
    fecha_inicio date NOT NULL,
    fecha_fin date NOT NULL,
    favorito boolean DEFAULT false NOT NULL,
    estado character varying(10) NOT NULL,
    generado_automaticamente boolean DEFAULT false NOT NULL,
    explicacion text,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_menu_semanal_estado CHECK (((estado)::text = ANY ((ARRAY['BORRADOR'::character varying, 'ACTIVO'::character varying, 'ARCHIVADO'::character varying])::text[]))),
    CONSTRAINT ck_menu_semanal_fechas CHECK ((fecha_fin >= fecha_inicio)),
    CONSTRAINT ck_menu_semanal_tipo CHECK (((tipo)::text = ANY ((ARRAY['DIARIO'::character varying, 'SEMANAL'::character varying])::text[])))
);


--
-- Name: TABLE menu_semanal; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.menu_semanal IS 'Menú diario o semanal de un usuario. La fecha de cada comida planificada debe estar entre fecha_inicio y fecha_fin (lo comprueba la aplicación).';


--
-- Name: objetivo_diario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.objetivo_diario (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    fecha date NOT NULL,
    kcal_base numeric(7,1) NOT NULL,
    proteina_g numeric(7,1) NOT NULL,
    carbohidratos_g numeric(7,1) NOT NULL,
    grasa_g numeric(7,1) NOT NULL,
    kcal_entreno numeric(7,1) NOT NULL,
    kcal_total numeric(7,1) NOT NULL,
    carbohidratos_total_g numeric(7,1) NOT NULL,
    origen character varying(10) NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_objetivo_diario_origen CHECK (((origen)::text = ANY ((ARRAY['CALCULADO'::character varying, 'MANUAL'::character varying])::text[]))),
    CONSTRAINT ck_objetivo_diario_valores CHECK (((kcal_base >= (0)::numeric) AND (proteina_g >= (0)::numeric) AND (carbohidratos_g >= (0)::numeric) AND (grasa_g >= (0)::numeric) AND (kcal_entreno >= (0)::numeric) AND (kcal_total >= (0)::numeric) AND (carbohidratos_total_g >= (0)::numeric)))
);


--
-- Name: TABLE objetivo_diario; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.objetivo_diario IS 'Objetivo de cada día (base del perfil + gasto de los entrenamientos que cuentan), guardado para que el historial y la adherencia no cambien al actualizar el perfil.';


--
-- Name: perfil_deportivo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.perfil_deportivo (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    fecha_nacimiento date NOT NULL,
    sexo character varying(10) NOT NULL,
    altura_cm numeric(5,1) NOT NULL,
    peso_actual_kg numeric(5,2) NOT NULL,
    porcentaje_grasa numeric(4,1),
    objetivo character varying(20) NOT NULL,
    fecha_competicion date,
    deporte_principal character varying(40) NOT NULL,
    nivel_actividad character varying(12) NOT NULL,
    dias_entrenamiento_semana smallint NOT NULL,
    duracion_media_min smallint NOT NULL,
    comidas_por_dia smallint NOT NULL,
    tiempo_max_cocina_min smallint,
    objetivo_kcal numeric(7,1),
    objetivo_proteina_g numeric(7,1),
    objetivo_carbohidratos_g numeric(7,1),
    objetivo_grasa_g numeric(7,1),
    objetivos_manuales boolean DEFAULT false NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_perfil_deportivo_altura_cm CHECK (((altura_cm >= (120)::numeric) AND (altura_cm <= (230)::numeric))),
    CONSTRAINT ck_perfil_deportivo_comidas_por_dia CHECK (((comidas_por_dia >= 3) AND (comidas_por_dia <= 6))),
    CONSTRAINT ck_perfil_deportivo_dias_entrenamiento_semana CHECK (((dias_entrenamiento_semana >= 0) AND (dias_entrenamiento_semana <= 7))),
    CONSTRAINT ck_perfil_deportivo_duracion_media_min CHECK (((duracion_media_min >= 0) AND (duracion_media_min <= 600))),
    CONSTRAINT ck_perfil_deportivo_nivel_actividad CHECK (((nivel_actividad)::text = ANY ((ARRAY['SEDENTARIO'::character varying, 'LIGERO'::character varying, 'MODERADO'::character varying, 'ALTO'::character varying])::text[]))),
    CONSTRAINT ck_perfil_deportivo_objetivo CHECK (((objetivo)::text = ANY ((ARRAY['PERDER_GRASA'::character varying, 'MANTENER'::character varying, 'GANAR_MUSCULO'::character varying, 'RENDIMIENTO'::character varying, 'COMPETICION'::character varying])::text[]))),
    CONSTRAINT ck_perfil_deportivo_peso_actual_kg CHECK (((peso_actual_kg >= (30)::numeric) AND (peso_actual_kg <= (250)::numeric))),
    CONSTRAINT ck_perfil_deportivo_porcentaje_grasa CHECK (((porcentaje_grasa >= (3)::numeric) AND (porcentaje_grasa <= (60)::numeric))),
    CONSTRAINT ck_perfil_deportivo_sexo CHECK (((sexo)::text = ANY ((ARRAY['HOMBRE'::character varying, 'MUJER'::character varying])::text[])))
);


--
-- Name: TABLE perfil_deportivo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.perfil_deportivo IS 'Datos del deportista para calcular sus necesidades (Mifflin-St Jeor) y sus objetivos base sin entrenamiento; si objetivos_manuales = true no se recalculan.';


--
-- Name: COLUMN perfil_deportivo.fecha_competicion; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.perfil_deportivo.fecha_competicion IS 'Obligatoria solo si objetivo = COMPETICION (lo valida el servicio).';


--
-- Name: perfil_deportivo_tipo_comida; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.perfil_deportivo_tipo_comida (
    perfil_id uuid NOT NULL,
    tipo_comida character varying(15) NOT NULL,
    CONSTRAINT ck_perfil_deportivo_tipo_comida CHECK (((tipo_comida)::text = ANY ((ARRAY['DESAYUNO'::character varying, 'MEDIA_MANANA'::character varying, 'COMIDA'::character varying, 'MERIENDA'::character varying, 'PRE_ENTRENO'::character varying, 'POST_ENTRENO'::character varying, 'CENA'::character varying])::text[])))
);


--
-- Name: TABLE perfil_deportivo_tipo_comida; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.perfil_deportivo_tipo_comida IS 'Franjas de comida elegidas en el perfil (MEDIA_MANANA = almuerzo). Sin filas: las de por defecto de comidas_por_dia.';


--
-- Name: preferencia_alimentaria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.preferencia_alimentaria (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    tipo character varying(15) NOT NULL,
    alergeno character varying(20),
    intolerancia character varying(10),
    dieta character varying(15),
    alimento_id uuid,
    categoria_id uuid,
    severidad character varying(12) NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    detalle character varying(80),
    CONSTRAINT ck_preferencia_alimentaria_alergeno CHECK (((alergeno)::text = ANY ((ARRAY['GLUTEN'::character varying, 'CRUSTACEOS'::character varying, 'HUEVOS'::character varying, 'PESCADO'::character varying, 'CACAHUETES'::character varying, 'SOJA'::character varying, 'LACTEOS'::character varying, 'FRUTOS_DE_CASCARA'::character varying, 'APIO'::character varying, 'MOSTAZA'::character varying, 'SESAMO'::character varying, 'SULFITOS'::character varying, 'ALTRAMUCES'::character varying, 'MOLUSCOS'::character varying])::text[]))),
    CONSTRAINT ck_preferencia_alimentaria_coherencia CHECK (((((tipo)::text = 'ALERGIA'::text) AND ((alergeno IS NOT NULL) <> (detalle IS NOT NULL))) OR (((tipo)::text = 'INTOLERANCIA'::text) AND ((intolerancia IS NOT NULL) <> (detalle IS NOT NULL))) OR (((tipo)::text = 'DIETA'::text) AND (dieta IS NOT NULL) AND ((detalle IS NULL) OR ((dieta)::text = 'PERSONALIZADA'::text))) OR (((tipo)::text = ANY ((ARRAY['RECHAZO'::character varying, 'FAVORITO'::character varying])::text[])) AND (detalle IS NULL) AND ((alimento_id IS NOT NULL) OR (categoria_id IS NOT NULL))))),
    CONSTRAINT ck_preferencia_alimentaria_detalle CHECK (((detalle IS NULL) OR ((length(btrim((detalle)::text)) >= 1) AND (length(btrim((detalle)::text)) <= 80)))),
    CONSTRAINT ck_preferencia_alimentaria_dieta CHECK (((dieta)::text = ANY ((ARRAY['VEGETARIANA'::character varying, 'VEGANA'::character varying, 'PESCETARIANA'::character varying, 'HALAL'::character varying, 'KOSHER'::character varying, 'MEDITERRANEA'::character varying, 'OMNIVORA'::character varying, 'FLEXITARIANA'::character varying, 'ALTA_PROTEINA'::character varying, 'PALEO'::character varying, 'PERSONALIZADA'::character varying])::text[]))),
    CONSTRAINT ck_preferencia_alimentaria_intolerancia CHECK (((intolerancia)::text = ANY ((ARRAY['LACTOSA'::character varying, 'GLUTEN'::character varying, 'FRUCTOSA'::character varying, 'SORBITOL'::character varying, 'HISTAMINA'::character varying])::text[]))),
    CONSTRAINT ck_preferencia_alimentaria_severidad CHECK (((severidad)::text = ANY ((ARRAY['ESTRICTA'::character varying, 'PREFERENCIA'::character varying])::text[]))),
    CONSTRAINT ck_preferencia_alimentaria_tipo CHECK (((tipo)::text = ANY ((ARRAY['ALERGIA'::character varying, 'INTOLERANCIA'::character varying, 'DIETA'::character varying, 'RECHAZO'::character varying, 'FAVORITO'::character varying])::text[])))
);


--
-- Name: TABLE preferencia_alimentaria; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.preferencia_alimentaria IS 'Alergias, intolerancias, dietas y alimentos o categorías rechazados o favoritos. La celiaquía es ALERGIA a GLUTEN; no hay dietas "sin gluten" ni "sin lactosa". Las de severidad ESTRICTA son filtro duro.';


--
-- Name: producto_compra; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.producto_compra (
    id uuid NOT NULL,
    lista_compra_id uuid NOT NULL,
    alimento_id uuid,
    nombre_libre character varying(120),
    cantidad numeric(9,2) NOT NULL,
    unidad character varying(5) NOT NULL,
    seccion character varying(40) NOT NULL,
    comprado boolean DEFAULT false NOT NULL,
    manual boolean DEFAULT false NOT NULL,
    desglose jsonb DEFAULT '[]'::jsonb NOT NULL,
    orden smallint NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_producto_compra_cantidad CHECK ((cantidad > (0)::numeric)),
    CONSTRAINT ck_producto_compra_desglose CHECK ((jsonb_typeof(desglose) = 'array'::text)),
    CONSTRAINT ck_producto_compra_nombre CHECK (((alimento_id IS NOT NULL) OR (nombre_libre IS NOT NULL))),
    CONSTRAINT ck_producto_compra_unidad CHECK (((unidad)::text = ANY ((ARRAY['G'::character varying, 'KG'::character varying, 'ML'::character varying, 'L'::character varying, 'UD'::character varying])::text[])))
);


--
-- Name: TABLE producto_compra; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.producto_compra IS 'Producto de una lista de la compra: un alimento del catálogo (cantidades sumadas del menú) o un texto libre. comprado = marcado en la tienda; manual = añadido por el usuario.';


--
-- Name: receta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.receta (
    id uuid NOT NULL,
    origen character varying(10) NOT NULL,
    referencia_externa character varying(20),
    nombre character varying(150) NOT NULL,
    nombre_normalizado character varying(150) NOT NULL,
    descripcion text,
    idioma character varying(5) DEFAULT 'es'::character varying NOT NULL,
    categoria_id uuid,
    categoria_externa character varying(40),
    area character varying(40),
    imagen_url character varying(300),
    raciones smallint DEFAULT 4 NOT NULL,
    raciones_supuestas boolean DEFAULT true NOT NULL,
    tiempo_preparacion_min smallint,
    dificultad character varying(10),
    franjas_aptas text[] DEFAULT '{}'::text[] NOT NULL,
    pasos jsonb DEFAULT '[]'::jsonb NOT NULL,
    etiquetas text[] DEFAULT '{}'::text[] NOT NULL,
    kcal_racion numeric(7,1),
    proteina_racion numeric(7,1),
    carbohidratos_racion numeric(7,1),
    grasa_racion numeric(7,1),
    estado_nutricional character varying(12) DEFAULT 'INCOMPLETO'::character varying NOT NULL,
    completitud_pct smallint DEFAULT 0 NOT NULL,
    alergenos_contiene text[] DEFAULT '{}'::text[] NOT NULL,
    alergenos_trazas text[] DEFAULT '{}'::text[] NOT NULL,
    contiene_lactosa boolean DEFAULT false NOT NULL,
    apto_vegano boolean DEFAULT false NOT NULL,
    apto_vegetariano boolean DEFAULT false NOT NULL,
    apto_pescetariano boolean DEFAULT false NOT NULL,
    alergenos_verificados boolean DEFAULT false NOT NULL,
    visibilidad character varying(10) NOT NULL,
    propietario_id uuid,
    publicada boolean DEFAULT false NOT NULL,
    sincronizado_en timestamp with time zone,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    imagen_autor character varying(120),
    imagen_autor_url character varying(300),
    imagen_fuente character varying(20),
    imagen_fuente_url character varying(300),
    imagen_buscada boolean DEFAULT false NOT NULL,
    CONSTRAINT ck_receta_alergenos_contiene CHECK ((alergenos_contiene <@ ARRAY['GLUTEN'::text, 'CRUSTACEOS'::text, 'HUEVOS'::text, 'PESCADO'::text, 'CACAHUETES'::text, 'SOJA'::text, 'LACTEOS'::text, 'FRUTOS_DE_CASCARA'::text, 'APIO'::text, 'MOSTAZA'::text, 'SESAMO'::text, 'SULFITOS'::text, 'ALTRAMUCES'::text, 'MOLUSCOS'::text])),
    CONSTRAINT ck_receta_alergenos_trazas CHECK ((alergenos_trazas <@ ARRAY['GLUTEN'::text, 'CRUSTACEOS'::text, 'HUEVOS'::text, 'PESCADO'::text, 'CACAHUETES'::text, 'SOJA'::text, 'LACTEOS'::text, 'FRUTOS_DE_CASCARA'::text, 'APIO'::text, 'MOSTAZA'::text, 'SESAMO'::text, 'SULFITOS'::text, 'ALTRAMUCES'::text, 'MOLUSCOS'::text])),
    CONSTRAINT ck_receta_completitud CHECK (((completitud_pct >= 0) AND (completitud_pct <= 100))),
    CONSTRAINT ck_receta_dificultad CHECK (((dificultad IS NULL) OR ((dificultad)::text = ANY ((ARRAY['FACIL'::character varying, 'MEDIA'::character varying, 'DIFICIL'::character varying])::text[])))),
    CONSTRAINT ck_receta_estado_nutricional CHECK (((estado_nutricional)::text = ANY ((ARRAY['COMPLETO'::character varying, 'APROXIMADO'::character varying, 'INCOMPLETO'::character varying])::text[]))),
    CONSTRAINT ck_receta_franjas CHECK ((franjas_aptas <@ ARRAY['DESAYUNO'::text, 'MEDIA_MANANA'::text, 'COMIDA'::text, 'MERIENDA'::text, 'CENA'::text, 'PRE_ENTRENO'::text, 'POST_ENTRENO'::text])),
    CONSTRAINT ck_receta_origen CHECK (((origen)::text = ANY ((ARRAY['PROPIA'::character varying, 'THEMEALDB'::character varying])::text[]))),
    CONSTRAINT ck_receta_privada_con_propietario CHECK ((((visibilidad)::text <> 'PRIVADO'::text) OR (propietario_id IS NOT NULL))),
    CONSTRAINT ck_receta_raciones CHECK ((raciones >= 1)),
    CONSTRAINT ck_receta_referencia CHECK ((((origen)::text = 'THEMEALDB'::text) = (referencia_externa IS NOT NULL))),
    CONSTRAINT ck_receta_tiempo CHECK (((tiempo_preparacion_min IS NULL) OR (tiempo_preparacion_min > 0))),
    CONSTRAINT ck_receta_visibilidad CHECK (((visibilidad)::text = ANY ((ARRAY['PUBLICO'::character varying, 'PRIVADO'::character varying])::text[])))
);


--
-- Name: TABLE receta; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.receta IS 'Recetas propias e importadas de TheMealDB (en inglés, con raciones supuestas). Los nutrientes, los alérgenos y la aptitud para dietas se calculan a partir de los ingredientes emparejados.';


--
-- Name: COLUMN receta.imagen_autor; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.receta.imagen_autor IS 'Autor de la foto (p. ej. fotógrafo de Pexels); nulo si es de TheMealDB o propia';


--
-- Name: COLUMN receta.imagen_fuente; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.receta.imagen_fuente IS 'PEXELS si la foto viene del banco de fotos';


--
-- Name: COLUMN receta.imagen_buscada; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.receta.imagen_buscada IS 'true si ya se buscó una foto para la receta (haya o no resultado)';


--
-- Name: receta_favorita; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.receta_favorita (
    usuario_id uuid NOT NULL,
    receta_id uuid NOT NULL,
    creado_en timestamp with time zone NOT NULL
);


--
-- Name: receta_ingrediente; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.receta_ingrediente (
    id uuid NOT NULL,
    receta_id uuid NOT NULL,
    alimento_id uuid,
    nombre_original character varying(100) NOT NULL,
    medida_original character varying(60),
    cantidad_gramos numeric(7,1),
    estado_conversion character varying(12) DEFAULT 'SIN_DATOS'::character varying NOT NULL,
    orden smallint NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_receta_ingrediente_estado CHECK (((estado_conversion)::text = ANY ((ARRAY['EXACTA'::character varying, 'ESTIMADA'::character varying, 'DESPRECIABLE'::character varying, 'SIN_DATOS'::character varying])::text[]))),
    CONSTRAINT ck_receta_ingrediente_gramos CHECK (((cantidad_gramos IS NULL) OR (cantidad_gramos >= (0)::numeric)))
);


--
-- Name: refresh_token; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.refresh_token (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    token_hash character(64) NOT NULL,
    familia uuid NOT NULL,
    expira_en timestamp with time zone NOT NULL,
    revocado boolean DEFAULT false NOT NULL,
    reemplazado_por uuid,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    persistente boolean DEFAULT false NOT NULL
);


--
-- Name: TABLE refresh_token; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.refresh_token IS 'Refresh tokens rotatorios: solo se guarda el SHA-256 en hex; si se reutiliza uno ya rotado se revoca toda su familia (§5.5).';


--
-- Name: COLUMN refresh_token.persistente; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.refresh_token.persistente IS 'true si el usuario marcó "Mantener la sesión iniciada": la cookie lleva Max-Age; false: cookie de sesión.';


--
-- Name: registro_comida; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.registro_comida (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    fecha date NOT NULL,
    hora time without time zone,
    tipo_comida character varying(15) NOT NULL,
    origen character varying(14) NOT NULL,
    notas character varying(500),
    total_kcal numeric(8,1) DEFAULT 0 NOT NULL,
    total_proteina numeric(8,1) DEFAULT 0 NOT NULL,
    total_carbohidratos numeric(8,1) DEFAULT 0 NOT NULL,
    total_grasa numeric(8,1) DEFAULT 0 NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_registro_comida_origen CHECK (((origen)::text = ANY ((ARRAY['MANUAL'::character varying, 'FOTO'::character varying, 'PLAN'::character varying, 'RECETA'::character varying, 'COPIA'::character varying, 'CODIGO_BARRAS'::character varying])::text[]))),
    CONSTRAINT ck_registro_comida_tipo_comida CHECK (((tipo_comida)::text = ANY ((ARRAY['DESAYUNO'::character varying, 'MEDIA_MANANA'::character varying, 'COMIDA'::character varying, 'MERIENDA'::character varying, 'CENA'::character varying, 'PRE_ENTRENO'::character varying, 'POST_ENTRENO'::character varying, 'OTRO'::character varying])::text[]))),
    CONSTRAINT ck_registro_comida_totales CHECK (((total_kcal >= (0)::numeric) AND (total_proteina >= (0)::numeric) AND (total_carbohidratos >= (0)::numeric) AND (total_grasa >= (0)::numeric)))
);


--
-- Name: TABLE registro_comida; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.registro_comida IS 'Comida registrada por un usuario en una fecha. Los totales son la suma de sus alimentos (desnormalizados, §6.3).';


--
-- Name: registro_peso; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.registro_peso (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    fecha date NOT NULL,
    peso_kg numeric(5,2) NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_registro_peso_peso_kg CHECK (((peso_kg >= (30)::numeric) AND (peso_kg <= (250)::numeric)))
);


--
-- Name: TABLE registro_peso; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.registro_peso IS 'Pesajes del usuario (uno por día) para la evolución del peso con media móvil de 7 días; el más reciente se copia al perfil.';


--
-- Name: sugerencia_ia; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sugerencia_ia (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    comida_planificada_id uuid NOT NULL,
    receta_id uuid NOT NULL,
    tipo character varying(16),
    receta_ingrediente_id uuid,
    alimento_id uuid,
    gramos numeric(7,1),
    texto character varying(500) NOT NULL,
    delta_kcal_racion numeric(7,1),
    delta_proteina_racion numeric(7,1),
    valida boolean NOT NULL,
    aplicada_en timestamp with time zone,
    receta_derivada_id uuid,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_sugerencia_ia_aplicada CHECK (((aplicada_en IS NULL) OR valida)),
    CONSTRAINT ck_sugerencia_ia_gramos CHECK (((gramos IS NULL) OR (gramos > (0)::numeric))),
    CONSTRAINT ck_sugerencia_ia_tipo CHECK (((tipo IS NULL) OR ((tipo)::text = ANY ((ARRAY['AJUSTE_CANTIDAD'::character varying, 'SUSTITUCION'::character varying])::text[])))),
    CONSTRAINT ck_sugerencia_ia_valida CHECK (((NOT valida) OR ((tipo IS NOT NULL) AND (receta_ingrediente_id IS NOT NULL) AND (alimento_id IS NOT NULL) AND (gramos IS NOT NULL) AND (delta_kcal_racion IS NOT NULL) AND (delta_proteina_racion IS NOT NULL))))
);


--
-- Name: TABLE sugerencia_ia; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sugerencia_ia IS 'Ajuste o sustitución de un ingrediente propuesto por la IA para una comida planificada, validado y calculado por el backend.';


--
-- Name: tipo_actividad; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tipo_actividad (
    codigo character varying(40) NOT NULL,
    nombre character varying(80) NOT NULL,
    met numeric(4,1) NOT NULL,
    categoria character varying(30) NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_tipo_actividad_met CHECK ((met > (0)::numeric))
);


--
-- Name: TABLE tipo_actividad; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.tipo_actividad IS 'Actividades con su equivalente metabólico (MET) del Compendium of Physical Activities, para estimar el gasto de los entrenamientos.';


--
-- Name: token_usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.token_usuario (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    tipo character varying(30) NOT NULL,
    token_hash character(64) NOT NULL,
    dato_extra character varying(254),
    expira_en timestamp with time zone NOT NULL,
    usado_en timestamp with time zone,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_token_usuario_tipo CHECK (((tipo)::text = ANY ((ARRAY['VERIFICACION_EMAIL'::character varying, 'RECUPERACION_PASSWORD'::character varying, 'CAMBIO_EMAIL'::character varying])::text[])))
);


--
-- Name: TABLE token_usuario; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.token_usuario IS 'Tokens de un solo uso enviados por email (verificación, recuperación de contraseña, cambio de email); solo se guarda su SHA-256. dato_extra guarda el nuevo email en CAMBIO_EMAIL.';


--
-- Name: uso_ia; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.uso_ia (
    id uuid NOT NULL,
    usuario_id uuid,
    funcion character varying(20) NOT NULL,
    proveedor character varying(40) NOT NULL,
    modelo character varying(80),
    tokens_entrada integer DEFAULT 0 NOT NULL,
    tokens_salida integer DEFAULT 0 NOT NULL,
    latencia_ms integer NOT NULL,
    coste_estimado numeric(10,6) DEFAULT 0 NOT NULL,
    exito boolean NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_uso_ia_funcion CHECK (((funcion)::text = ANY ((ARRAY['ANALISIS_IMAGEN'::character varying, 'ETIQUETA'::character varying, 'ASISTENTE'::character varying, 'TEXTO'::character varying])::text[]))),
    CONSTRAINT ck_uso_ia_valores CHECK (((tokens_entrada >= 0) AND (tokens_salida >= 0) AND (latencia_ms >= 0) AND (coste_estimado >= (0)::numeric)))
);


--
-- Name: TABLE uso_ia; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.uso_ia IS 'Una fila por llamada al proveedor de IA (también las fallidas). No guarda el contenido enviado ni la respuesta.';


--
-- Name: COLUMN uso_ia.coste_estimado; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.uso_ia.coste_estimado IS 'En USD: tokens × precio por millón de app.ia.coste-entrada-millon / coste-salida-millon.';


--
-- Name: usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario (
    id uuid NOT NULL,
    email character varying(254) NOT NULL,
    password_hash character varying(100) NOT NULL,
    nombre character varying(80) NOT NULL,
    estado character varying(12) NOT NULL,
    email_verificado_en timestamp with time zone,
    mayor_edad_declarada_en timestamp with time zone NOT NULL,
    consentimiento_salud_en timestamp with time zone NOT NULL,
    consentimiento_salud_version character varying(10) NOT NULL,
    consentimiento_salud_revocado_en timestamp with time zone,
    unidades character varying(10) DEFAULT 'METRICO'::character varying NOT NULL,
    ultimo_acceso timestamp with time zone,
    eliminado_en timestamp with time zone,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    insights_activos boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_usuario_estado CHECK (((estado)::text = ANY ((ARRAY['ACTIVO'::character varying, 'BLOQUEADO'::character varying, 'ELIMINADO'::character varying])::text[]))),
    CONSTRAINT ck_usuario_unidades CHECK (((unidades)::text = 'METRICO'::text))
);


--
-- Name: TABLE usuario; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.usuario IS 'Cuenta de usuario: credenciales, estado, declaración de mayoría de edad y consentimiento de datos de salud (RGPD art. 9).';


--
-- Name: COLUMN usuario.insights_activos; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.usuario.insights_activos IS 'Si la tarea nocturna detecta patrones para este usuario.';


--
-- Name: usuario_foto; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario_foto (
    id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    tipo_mime character varying(20) NOT NULL,
    imagen bytea NOT NULL,
    creado_en timestamp with time zone NOT NULL,
    actualizado_en timestamp with time zone NOT NULL,
    CONSTRAINT ck_usuario_foto_tipo CHECK (((tipo_mime)::text = ANY ((ARRAY['image/jpeg'::character varying, 'image/png'::character varying, 'image/webp'::character varying])::text[])))
);


--
-- Name: TABLE usuario_foto; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.usuario_foto IS 'Foto de perfil de la cuenta (imagen cuadrada pequeña). La ven el propio usuario y los administradores.';


--
-- Name: usuario_rol; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario_rol (
    usuario_id uuid NOT NULL,
    rol character varying(20) NOT NULL,
    CONSTRAINT ck_usuario_rol_rol CHECK (((rol)::text = ANY ((ARRAY['DEPORTISTA'::character varying, 'ADMIN'::character varying])::text[])))
);


--
-- Name: TABLE usuario_rol; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.usuario_rol IS 'Roles de cada usuario; un usuario puede tener DEPORTISTA y ADMIN a la vez.';


--
-- Data for Name: alimento; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.alimento (id, nombre, nombre_normalizado, marca, categoria_id, codigo_barras, preparacion, kcal100, proteinas100, carbohidratos100, grasas100, azucares100, saturadas100, fibra100, sal100, unidad_base, porciones, alergenos_contiene, alergenos_trazas, alergenos_revisados, contiene_lactosa, apto_vegano, apto_vegetariano, apto_pescetariano, fuente, referencia_externa, visibilidad, propietario_id, validado, activo, creado_en, actualizado_en, ingredientes_texto, imagen_url, racion_gramos, racion_descripcion) FROM stdin;
ac130003-a251-1e38-81a2-51ae69ea0000	Plátano	platano	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	87.50	1.20	20.00	0.30	15.00	0.10	2.60	0.00	G	[{"gramos": 120, "nombre": "unidad mediana"}, {"gramos": 90, "nombre": "unidad pequeña"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:14.603652+00	2026-12-07 18:05:14.603652+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6b410001	Manzana	manzana	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	50.20	0.30	11.80	0.20	10.40	0.00	2.40	0.00	G	[{"gramos": 180, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:14.945125+00	2026-12-07 18:05:14.945125+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6b480002	Pera	pera	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	50.50	0.40	12.00	0.10	9.80	0.00	3.10	0.00	G	[{"gramos": 170, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:14.952939+00	2026-12-07 18:05:14.952939+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6b500003	Naranja	naranja	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	39.80	0.90	8.60	0.20	8.30	0.00	2.20	0.00	G	[{"gramos": 200, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:14.960676+00	2026-12-07 18:05:14.960676+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6b590004	Mandarina	mandarina	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	46.30	0.80	10.10	0.30	9.00	0.00	1.80	0.00	G	[{"gramos": 80, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:14.969485+00	2026-12-07 18:05:14.969485+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6b630005	Fresas	fresas	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	28.30	0.70	5.70	0.30	4.90	0.00	2.00	0.00	G	[{"gramos": 150, "nombre": "taza"}, {"gramos": 12, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:14.979247+00	2026-12-07 18:05:14.979247+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6b6d0006	Uvas	uvas	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	68.60	0.70	16.00	0.20	15.50	0.10	0.90	0.00	G	[{"gramos": 100, "nombre": "racimo pequeño"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:14.989173+00	2026-12-07 18:05:14.989173+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6b770007	Sandía	sandia	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	33.00	0.60	7.20	0.20	6.20	0.00	0.40	0.00	G	[{"gramos": 300, "nombre": "rodaja"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:14.999853+00	2026-12-07 18:05:14.999853+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6b800008	Melón	melon	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	34.60	0.80	7.40	0.20	7.40	0.00	0.90	0.00	G	[{"gramos": 250, "nombre": "rodaja"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.008091+00	2026-12-07 18:05:15.008091+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6b890009	Kiwi	kiwi	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	49.30	1.10	10.10	0.50	9.00	0.00	3.00	0.00	G	[{"gramos": 75, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.017484+00	2026-12-07 18:05:15.017484+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6b90000a	Piña	pina	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	49.30	0.50	11.60	0.10	9.90	0.00	1.40	0.00	G	[{"gramos": 100, "nombre": "rodaja"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.024334+00	2026-12-07 18:05:15.024334+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6b9a000b	Melocotón	melocoton	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	40.30	0.90	8.50	0.30	8.40	0.00	1.50	0.00	G	[{"gramos": 150, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.034808+00	2026-12-07 18:05:15.034808+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ba2000c	Cerezas	cerezas	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	62.20	1.10	14.00	0.20	12.80	0.00	2.10	0.00	G	[{"gramos": 140, "nombre": "taza"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.042443+00	2026-12-07 18:05:15.042443+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6baa000d	Mango	mango	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	60.40	0.80	13.40	0.40	13.00	0.10	1.60	0.00	G	[{"gramos": 300, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.05047+00	2026-12-07 18:05:15.05047+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6bb1000e	Aguacate	aguacate	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	147.90	2.00	1.90	14.70	0.70	2.10	6.70	0.00	G	[{"gramos": 150, "nombre": "unidad mediana"}, {"gramos": 75, "nombre": "media unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.057546+00	2026-12-07 18:05:15.057546+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6bba000f	Arándanos	arandanos	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	53.90	0.70	12.10	0.30	10.00	0.00	2.40	0.00	G	[{"gramos": 150, "nombre": "taza"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.066869+00	2026-12-07 18:05:15.066869+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6bc20010	Frambuesas	frambuesas	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	32.70	1.20	5.40	0.70	4.40	0.00	6.50	0.00	G	[{"gramos": 125, "nombre": "taza"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.074074+00	2026-12-07 18:05:15.074074+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6bc80011	Higos	higos	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	69.90	0.80	16.00	0.30	16.00	0.10	2.90	0.00	G	[{"gramos": 50, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.080369+00	2026-12-07 18:05:15.080369+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6bd00012	Ciruela	ciruela	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	45.50	0.70	10.00	0.30	9.90	0.00	1.40	0.00	G	[{"gramos": 65, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.088461+00	2026-12-07 18:05:15.088461+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6bd70013	Limón	limon	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	19.90	1.10	3.20	0.30	2.50	0.00	2.80	0.00	G	[{"gramos": 100, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.095863+00	2026-12-07 18:05:15.095863+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6bdf0014	Pomelo	pomelo	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	36.50	0.80	8.10	0.10	7.00	0.00	1.60	0.00	G	[{"gramos": 150, "nombre": "media unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.103743+00	2026-12-07 18:05:15.103743+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6be60015	Granada	granada	\N	c0000000-0000-0000-0000-000000000001	\N	CRUDO	76.40	1.70	14.70	1.20	13.70	0.10	4.00	0.00	G	[{"gramos": 250, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.110359+00	2026-12-07 18:05:15.110359+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6bec0016	Dátiles secos	datiles secos	\N	c0000000-0000-0000-0000-000000000001	\N	OTRA	277.60	2.50	66.00	0.40	63.00	0.00	6.70	0.00	G	[{"gramos": 8, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.116354+00	2026-12-07 18:05:15.116354+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6bf20017	Pasas	pasas	\N	c0000000-0000-0000-0000-000000000001	\N	OTRA	316.90	3.10	75.00	0.50	59.00	0.10	3.70	0.00	G	[{"gramos": 30, "nombre": "puñado"}]	{}	{SULFITOS}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.122647+00	2026-12-07 18:05:15.122647+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6bf80018	Orejones de albaricoque	orejones de albaricoque	\N	c0000000-0000-0000-0000-000000000001	\N	OTRA	238.10	3.40	55.00	0.50	53.00	0.00	7.30	0.00	G	[{"gramos": 8, "nombre": "unidad"}]	{SULFITOS}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.128739+00	2026-12-07 18:05:15.128739+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6bff0019	Compota de manzana sin azúcar añadido	compota de manzana sin azucar anadido	\N	c0000000-0000-0000-0000-000000000001	\N	COCIDO	45.70	0.20	11.00	0.10	10.00	0.00	1.20	0.00	G	[{"gramos": 100, "nombre": "tarrina"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.135075+00	2026-12-07 18:05:15.135075+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c04001a	Macedonia de frutas en almíbar	macedonia de frutas en almibar	\N	c0000000-0000-0000-0000-000000000001	\N	ENVASADO	66.50	0.40	16.00	0.10	15.00	0.00	1.00	0.00	G	[{"gramos": 250, "nombre": "lata pequeña"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.140923+00	2026-12-07 18:05:15.140923+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c0a001b	Plátano maduro asado	platano maduro asado	\N	c0000000-0000-0000-0000-000000000001	\N	HORNO	100.30	1.40	23.00	0.30	18.00	0.10	2.60	0.00	G	[{"gramos": 110, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.146722+00	2026-12-07 18:05:15.146722+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c13001c	Tomate	tomate	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	19.40	0.90	3.50	0.20	2.60	0.00	1.20	0.00	G	[{"gramos": 120, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.155083+00	2026-12-07 18:05:15.155083+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c1a001d	Lechuga	lechuga	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	13.40	1.40	1.50	0.20	1.20	0.00	1.30	0.00	G	[{"gramos": 80, "nombre": "plato"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.163033+00	2026-12-07 18:05:15.163033+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c24001e	Espinacas crudas	espinacas crudas	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	20.80	2.90	1.40	0.40	0.40	0.10	2.20	0.20	G	[{"gramos": 30, "nombre": "taza"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.172187+00	2026-12-07 18:05:15.172187+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c2c001f	Espinacas cocidas	espinacas cocidas	\N	c0000000-0000-0000-0000-000000000002	\N	COCIDO	19.90	3.00	1.30	0.30	0.40	0.10	2.40	0.20	G	[{"gramos": 180, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.18025+00	2026-12-07 18:05:15.18025+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c340020	Brócoli crudo	brocoli crudo	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	30.80	2.80	4.00	0.40	1.70	0.10	2.60	0.10	G	[{"gramos": 90, "nombre": "taza"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.188748+00	2026-12-07 18:05:15.188748+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c3d0021	Brócoli cocido	brocoli cocido	\N	c0000000-0000-0000-0000-000000000002	\N	COCIDO	30.80	2.40	4.40	0.40	1.40	0.10	3.30	0.10	G	[{"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.197323+00	2026-12-07 18:05:15.197323+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c440022	Zanahoria cruda	zanahoria cruda	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	32.60	0.90	6.80	0.20	4.70	0.00	2.80	0.20	G	[{"gramos": 70, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.204881+00	2026-12-07 18:05:15.204881+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c4d0023	Zanahoria cocida	zanahoria cocida	\N	c0000000-0000-0000-0000-000000000002	\N	COCIDO	30.60	0.80	6.40	0.20	3.50	0.00	3.00	0.10	G	[{"gramos": 150, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.213353+00	2026-12-07 18:05:15.213353+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c530024	Cebolla	cebolla	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	35.70	1.10	7.60	0.10	4.20	0.00	1.70	0.00	G	[{"gramos": 110, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.219246+00	2026-12-07 18:05:15.219246+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c5a0025	Pimiento rojo	pimiento rojo	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	25.10	1.00	4.60	0.30	4.20	0.10	2.10	0.00	G	[{"gramos": 150, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.226176+00	2026-12-07 18:05:15.226176+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c610026	Pimiento verde	pimiento verde	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	17.00	0.90	2.90	0.20	2.40	0.10	1.70	0.00	G	[{"gramos": 120, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.233067+00	2026-12-07 18:05:15.233067+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c670027	Pimientos asados	pimientos asados	\N	c0000000-0000-0000-0000-000000000002	\N	HORNO	29.10	1.10	5.50	0.30	4.50	0.00	2.20	0.00	G	[{"gramos": 100, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.239395+00	2026-12-07 18:05:15.239395+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c6e0028	Calabacín crudo	calabacin crudo	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	16.30	1.20	2.20	0.30	1.70	0.10	1.00	0.00	G	[{"gramos": 200, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.246914+00	2026-12-07 18:05:15.246914+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c770029	Calabacín a la plancha	calabacin a la plancha	\N	c0000000-0000-0000-0000-000000000002	\N	PLANCHA	19.20	1.30	2.60	0.40	2.00	0.10	1.20	0.00	G	[{"gramos": 150, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.255328+00	2026-12-07 18:05:15.255328+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c7f002a	Berenjena	berenjena	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	17.80	1.00	3.00	0.20	2.40	0.00	3.00	0.00	G	[{"gramos": 250, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.263198+00	2026-12-07 18:05:15.263198+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c85002b	Berenjena al horno	berenjena al horno	\N	c0000000-0000-0000-0000-000000000002	\N	HORNO	17.80	0.80	3.20	0.20	2.50	0.00	2.50	0.00	G	[{"gramos": 150, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.26941+00	2026-12-07 18:05:15.26941+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c8a002c	Pepino	pepino	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	12.50	0.70	2.20	0.10	1.70	0.00	0.50	0.00	G	[{"gramos": 200, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.274895+00	2026-12-07 18:05:15.274895+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c91002d	Champiñones crudos	champinones crudos	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	17.10	3.10	0.50	0.30	0.30	0.00	1.00	0.00	G	[{"gramos": 70, "nombre": "taza"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.281641+00	2026-12-07 18:05:15.281641+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c97002e	Champiñones a la plancha	champinones a la plancha	\N	c0000000-0000-0000-0000-000000000002	\N	PLANCHA	21.30	3.60	0.60	0.50	0.40	0.10	2.00	0.00	G	[{"gramos": 120, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.287602+00	2026-12-07 18:05:15.287602+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6c9d002f	Judías verdes cocidas	judias verdes cocidas	\N	c0000000-0000-0000-0000-000000000002	\N	COCIDO	27.80	1.90	4.60	0.20	1.50	0.00	3.20	0.00	G	[{"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.293411+00	2026-12-07 18:05:15.293411+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ca30030	Alcachofa cocida	alcachofa cocida	\N	c0000000-0000-0000-0000-000000000002	\N	COCIDO	33.50	2.90	4.80	0.30	1.00	0.10	8.60	0.20	G	[{"gramos": 120, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.299135+00	2026-12-07 18:05:15.299135+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6caa0031	Espárragos verdes a la plancha	esparragos verdes a la plancha	\N	c0000000-0000-0000-0000-000000000002	\N	PLANCHA	19.40	2.40	2.00	0.20	1.30	0.00	2.10	0.00	G	[{"gramos": 250, "nombre": "manojo"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.306174+00	2026-12-07 18:05:15.306174+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6cb00032	Espárragos blancos en conserva	esparragos blancos en conserva	\N	c0000000-0000-0000-0000-000000000002	\N	ENVASADO	17.50	1.80	1.90	0.30	1.00	0.00	1.40	0.90	G	[{"gramos": 20, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.312065+00	2026-12-07 18:05:15.312065+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6cb70033	Coliflor cocida	coliflor cocida	\N	c0000000-0000-0000-0000-000000000002	\N	COCIDO	21.70	1.80	2.50	0.50	1.40	0.10	2.30	0.00	G	[{"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.31978+00	2026-12-07 18:05:15.31978+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6cbe0034	Calabaza asada	calabaza asada	\N	c0000000-0000-0000-0000-000000000002	\N	HORNO	32.90	1.00	7.00	0.10	3.00	0.00	1.40	0.00	G	[{"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.326725+00	2026-12-07 18:05:15.326725+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6cc40035	Patata cruda	patata cruda	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	71.70	2.00	15.70	0.10	0.80	0.00	2.20	0.00	G	[{"gramos": 170, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.332991+00	2026-12-07 18:05:15.332991+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6cca0036	Patata cocida	patata cocida	\N	c0000000-0000-0000-0000-000000000002	\N	COCIDO	76.50	1.90	17.00	0.10	0.90	0.00	1.80	0.00	G	[{"gramos": 150, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.3387+00	2026-12-07 18:05:15.3387+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6cd00037	Patata al horno	patata al horno	\N	c0000000-0000-0000-0000-000000000002	\N	HORNO	86.90	2.50	19.00	0.10	1.00	0.00	2.20	0.00	G	[{"gramos": 150, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.344197+00	2026-12-07 18:05:15.344197+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6cd70038	Patatas fritas caseras	patatas fritas caseras	\N	c0000000-0000-0000-0000-000000000002	\N	FRITO	252.50	3.00	32.00	12.50	0.30	1.30	3.20	0.30	G	[{"gramos": 150, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.351235+00	2026-12-07 18:05:15.351235+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6cdd0039	Boniato asado	boniato asado	\N	c0000000-0000-0000-0000-000000000002	\N	HORNO	80.60	2.00	17.70	0.20	6.50	0.10	3.30	0.10	G	[{"gramos": 200, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.358012+00	2026-12-07 18:05:15.358012+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ce4003a	Boniato cocido	boniato cocido	\N	c0000000-0000-0000-0000-000000000002	\N	COCIDO	66.50	1.40	15.00	0.10	5.70	0.00	2.50	0.10	G	[{"gramos": 200, "nombre": "unidad mediana"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.36479+00	2026-12-07 18:05:15.36479+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6cea003b	Maíz dulce en conserva	maiz dulce en conserva	\N	c0000000-0000-0000-0000-000000000002	\N	ENVASADO	82.40	2.90	15.00	1.20	4.50	0.20	2.40	0.50	G	[{"gramos": 140, "nombre": "lata escurrida"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.370178+00	2026-12-07 18:05:15.370178+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6cef003c	Remolacha cocida	remolacha cocida	\N	c0000000-0000-0000-0000-000000000002	\N	COCIDO	40.60	1.70	8.00	0.20	6.80	0.00	2.00	0.20	G	[{"gramos": 80, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.375415+00	2026-12-07 18:05:15.375415+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6cf6003d	Rúcula	rucula	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	25.10	2.60	2.10	0.70	2.00	0.10	1.60	0.00	G	[{"gramos": 20, "nombre": "puñado"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.382869+00	2026-12-07 18:05:15.382869+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6cfd003e	Repollo cocido	repollo cocido	\N	c0000000-0000-0000-0000-000000000002	\N	COCIDO	20.10	1.30	3.50	0.10	2.80	0.00	1.90	0.00	G	[{"gramos": 150, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.390023+00	2026-12-07 18:05:15.390023+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d06003f	Puerro	puerro	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	57.90	1.50	12.30	0.30	3.90	0.00	1.80	0.00	G	[{"gramos": 90, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.398946+00	2026-12-07 18:05:15.398946+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d0d0040	Ajo	ajo	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	154.10	6.40	31.00	0.50	1.00	0.10	2.10	0.00	G	[{"gramos": 5, "nombre": "diente"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.405684+00	2026-12-07 18:05:15.405684+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d130041	Tomate triturado en conserva	tomate triturado en conserva	\N	c0000000-0000-0000-0000-000000000002	\N	ENVASADO	23.40	1.40	4.00	0.20	3.50	0.00	1.40	0.10	G	[]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.411927+00	2026-12-07 18:05:15.411927+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d1b0042	Aceitunas verdes	aceitunas verdes	\N	c0000000-0000-0000-0000-000000000002	\N	ENVASADO	141.00	1.00	0.50	15.00	0.00	2.00	3.30	3.00	G	[{"gramos": 4, "nombre": "unidad"}, {"gramos": 30, "nombre": "puñado"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.419225+00	2026-12-07 18:05:15.419225+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d220043	Gazpacho	gazpacho	\N	c0000000-0000-0000-0000-000000000002	\N	ENVASADO	35.60	0.90	3.50	2.00	2.80	0.30	0.70	0.60	ML	[{"gramos": 250, "nombre": "vaso"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.426241+00	2026-12-07 18:05:15.426241+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d290044	Apio	apio	\N	c0000000-0000-0000-0000-000000000002	\N	CRUDO	10.20	0.70	1.40	0.20	1.30	0.00	1.60	0.20	G	[{"gramos": 40, "nombre": "rama"}]	{APIO}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.433352+00	2026-12-07 18:05:15.433352+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d300045	Pechuga de pollo cruda	pechuga de pollo cruda	\N	c0000000-0000-0000-0000-000000000003	\N	CRUDO	105.50	23.00	0.00	1.50	0.00	0.40	\N	0.20	G	[{"gramos": 120, "nombre": "filete"}, {"gramos": 250, "nombre": "pechuga entera"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.440245+00	2026-12-07 18:05:15.440245+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d360046	Pechuga de pollo a la plancha	pechuga de pollo a la plancha	\N	c0000000-0000-0000-0000-000000000003	\N	PLANCHA	156.40	31.00	0.00	3.60	0.00	1.00	\N	0.20	G	[{"gramos": 100, "nombre": "filete"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.446457+00	2026-12-07 18:05:15.446457+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d3b0047	Pechuga de pollo al horno	pechuga de pollo al horno	\N	c0000000-0000-0000-0000-000000000003	\N	HORNO	151.50	30.00	0.00	3.50	0.00	1.00	\N	0.20	G	[{"gramos": 100, "nombre": "filete"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.45123+00	2026-12-07 18:05:15.45123+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d400048	Pollo cocido desmenuzado	pollo cocido desmenuzado	\N	c0000000-0000-0000-0000-000000000003	\N	COCIDO	147.50	29.00	0.00	3.50	0.00	1.00	\N	0.20	G	[{"gramos": 140, "nombre": "taza"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.456098+00	2026-12-07 18:05:15.456098+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d450049	Muslo de pollo asado sin piel	muslo de pollo asado sin piel	\N	c0000000-0000-0000-0000-000000000003	\N	HORNO	176.00	26.00	0.00	8.00	0.00	2.20	\N	0.30	G	[{"gramos": 100, "nombre": "unidad"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.461911+00	2026-12-07 18:05:15.461911+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d4b004a	Pollo asado con piel	pollo asado con piel	\N	c0000000-0000-0000-0000-000000000003	\N	HORNO	229.50	27.00	0.00	13.50	0.00	3.80	\N	0.30	G	[{"gramos": 250, "nombre": "cuarto de pollo"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.46778+00	2026-12-07 18:05:15.46778+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d51004b	Pechuga de pollo empanada frita	pechuga de pollo empanada frita	\N	c0000000-0000-0000-0000-000000000003	\N	FRITO	244.00	20.00	14.00	12.00	1.00	1.80	0.80	0.90	G	[{"gramos": 120, "nombre": "filete"}]	{GLUTEN,HUEVOS}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.47381+00	2026-12-07 18:05:15.47381+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d57004c	Pechuga de pavo a la plancha	pechuga de pavo a la plancha	\N	c0000000-0000-0000-0000-000000000003	\N	PLANCHA	134.00	29.00	0.00	2.00	0.00	0.60	\N	0.20	G	[{"gramos": 100, "nombre": "filete"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.479739+00	2026-12-07 18:05:15.479739+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d5e004d	Fiambre de pechuga de pavo	fiambre de pechuga de pavo	\N	c0000000-0000-0000-0000-000000000003	\N	ENVASADO	91.50	18.00	1.50	1.50	1.00	0.50	\N	2.00	G	[{"gramos": 15, "nombre": "loncha"}]	{}	{LACTEOS}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.4868+00	2026-12-07 18:05:15.4868+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d64004e	Filete de ternera crudo	filete de ternera crudo	\N	c0000000-0000-0000-0000-000000000003	\N	CRUDO	129.00	21.00	0.00	5.00	0.00	2.00	\N	0.20	G	[{"gramos": 150, "nombre": "filete"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.49285+00	2026-12-07 18:05:15.49285+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d69004f	Filete de ternera a la plancha	filete de ternera a la plancha	\N	c0000000-0000-0000-0000-000000000003	\N	PLANCHA	179.00	29.00	0.00	7.00	0.00	2.80	\N	0.20	G	[{"gramos": 150, "nombre": "filete"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.497845+00	2026-12-07 18:05:15.497845+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d6f0050	Carne picada de ternera cruda	carne picada de ternera cruda	\N	c0000000-0000-0000-0000-000000000003	\N	CRUDO	184.00	19.00	0.00	12.00	0.00	5.00	\N	0.20	G	[]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.503319+00	2026-12-07 18:05:15.503319+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d740051	Hamburguesa de ternera a la plancha	hamburguesa de ternera a la plancha	\N	c0000000-0000-0000-0000-000000000003	\N	PLANCHA	231.00	24.00	0.00	15.00	0.00	6.00	\N	0.80	G	[{"gramos": 120, "nombre": "unidad"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.508908+00	2026-12-07 18:05:15.508908+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d7a0052	Lomo de cerdo a la plancha	lomo de cerdo a la plancha	\N	c0000000-0000-0000-0000-000000000003	\N	PLANCHA	179.00	29.00	0.00	7.00	0.00	2.50	\N	0.20	G	[{"gramos": 120, "nombre": "filete"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.514402+00	2026-12-07 18:05:15.514402+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d7f0053	Solomillo de cerdo asado	solomillo de cerdo asado	\N	c0000000-0000-0000-0000-000000000003	\N	HORNO	144.00	27.00	0.00	4.00	0.00	1.40	\N	0.20	G	[{"gramos": 150, "nombre": "ración"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.519373+00	2026-12-07 18:05:15.519373+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d850054	Costillas de cerdo asadas	costillas de cerdo asadas	\N	c0000000-0000-0000-0000-000000000003	\N	HORNO	316.00	25.00	0.00	24.00	0.00	9.00	\N	0.30	G	[{"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.525297+00	2026-12-07 18:05:15.525297+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d8a0055	Chuletas de cordero a la plancha	chuletas de cordero a la plancha	\N	c0000000-0000-0000-0000-000000000003	\N	PLANCHA	280.00	25.00	0.00	20.00	0.00	9.00	\N	0.20	G	[{"gramos": 60, "nombre": "chuleta"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.531023+00	2026-12-07 18:05:15.531023+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d910056	Conejo a la plancha	conejo a la plancha	\N	c0000000-0000-0000-0000-000000000003	\N	PLANCHA	167.00	26.00	0.00	7.00	0.00	2.30	\N	0.20	G	[{"gramos": 150, "nombre": "ración"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.537352+00	2026-12-07 18:05:15.537352+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6d990057	Hígado de ternera a la plancha	higado de ternera a la plancha	\N	c0000000-0000-0000-0000-000000000003	\N	PLANCHA	169.00	26.00	5.00	5.00	0.00	1.70	\N	0.20	G	[{"gramos": 100, "nombre": "filete"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.54564+00	2026-12-07 18:05:15.54564+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6da00058	Jamón serrano	jamon serrano	\N	c0000000-0000-0000-0000-000000000003	\N	ENVASADO	228.00	30.00	0.00	12.00	0.00	4.00	\N	5.00	G	[{"gramos": 15, "nombre": "loncha"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.552455+00	2026-12-07 18:05:15.552455+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6da60059	Jamón cocido	jamon cocido	\N	c0000000-0000-0000-0000-000000000003	\N	ENVASADO	109.50	18.00	1.50	3.50	1.00	1.20	\N	2.30	G	[{"gramos": 20, "nombre": "loncha"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.558925+00	2026-12-07 18:05:15.558925+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6dad005a	Lomo embuchado	lomo embuchado	\N	c0000000-0000-0000-0000-000000000003	\N	ENVASADO	228.00	38.00	1.00	8.00	0.50	3.00	\N	4.50	G	[{"gramos": 10, "nombre": "loncha"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.565786+00	2026-12-07 18:05:15.565786+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6db3005b	Chorizo	chorizo	\N	c0000000-0000-0000-0000-000000000003	\N	ENVASADO	415.00	23.00	2.00	35.00	1.00	13.00	\N	4.00	G	[{"gramos": 8, "nombre": "loncha"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.571966+00	2026-12-07 18:05:15.571966+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6dbb005c	Salchichas frescas de cerdo	salchichas frescas de cerdo	\N	c0000000-0000-0000-0000-000000000003	\N	CRUDO	287.00	14.00	1.50	25.00	0.50	9.00	\N	1.80	G	[{"gramos": 50, "nombre": "unidad"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.579987+00	2026-12-07 18:05:15.579987+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6dc5005d	Salmón crudo	salmon crudo	\N	c0000000-0000-0000-0000-000000000004	\N	CRUDO	197.00	20.00	0.00	13.00	0.00	3.00	\N	0.10	G	[{"gramos": 150, "nombre": "filete"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.589091+00	2026-12-07 18:05:15.589091+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6dce005e	Salmón a la plancha	salmon a la plancha	\N	c0000000-0000-0000-0000-000000000004	\N	PLANCHA	212.50	25.00	0.00	12.50	0.00	2.50	\N	0.20	G	[{"gramos": 150, "nombre": "filete"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.598603+00	2026-12-07 18:05:15.598603+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6dd6005f	Salmón ahumado	salmon ahumado	\N	c0000000-0000-0000-0000-000000000004	\N	ENVASADO	156.00	21.00	0.00	8.00	0.00	1.50	\N	3.50	G	[{"gramos": 20, "nombre": "loncha"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.606174+00	2026-12-07 18:05:15.606174+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ddf0060	Merluza cruda	merluza cruda	\N	c0000000-0000-0000-0000-000000000004	\N	CRUDO	84.20	17.00	0.00	1.80	0.00	0.40	\N	0.20	G	[{"gramos": 150, "nombre": "filete"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.615753+00	2026-12-07 18:05:15.615753+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6de70061	Merluza a la plancha	merluza a la plancha	\N	c0000000-0000-0000-0000-000000000004	\N	PLANCHA	103.80	21.00	0.00	2.20	0.00	0.50	\N	0.30	G	[{"gramos": 150, "nombre": "filete"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.623808+00	2026-12-07 18:05:15.623808+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ded0062	Merluza al vapor	merluza al vapor	\N	c0000000-0000-0000-0000-000000000004	\N	COCIDO	94.00	19.00	0.00	2.00	0.00	0.40	\N	0.30	G	[{"gramos": 150, "nombre": "filete"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.629989+00	2026-12-07 18:05:15.629989+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6df50063	Bacalao fresco al horno	bacalao fresco al horno	\N	c0000000-0000-0000-0000-000000000004	\N	HORNO	100.10	23.00	0.00	0.90	0.00	0.20	\N	0.30	G	[{"gramos": 150, "nombre": "filete"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.637349+00	2026-12-07 18:05:15.637349+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6dfb0064	Bacalao desalado	bacalao desalado	\N	c0000000-0000-0000-0000-000000000004	\N	CRUDO	78.30	18.00	0.00	0.70	0.00	0.10	\N	1.00	G	[{"gramos": 150, "nombre": "filete"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.643373+00	2026-12-07 18:05:15.643373+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e010065	Atún fresco a la plancha	atun fresco a la plancha	\N	c0000000-0000-0000-0000-000000000004	\N	PLANCHA	129.50	29.00	0.00	1.50	0.00	0.40	\N	0.10	G	[{"gramos": 150, "nombre": "filete"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.649529+00	2026-12-07 18:05:15.649529+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e060066	Atún en conserva al natural	atun en conserva al natural	\N	c0000000-0000-0000-0000-000000000004	\N	ENVASADO	105.00	24.00	0.00	1.00	0.00	0.30	\N	1.00	G	[{"gramos": 56, "nombre": "lata escurrida"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.654993+00	2026-12-07 18:05:15.654993+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e0c0067	Atún en aceite de oliva escurrido	atun en aceite de oliva escurrido	\N	c0000000-0000-0000-0000-000000000004	\N	ENVASADO	176.00	26.00	0.00	8.00	0.00	1.30	\N	1.00	G	[{"gramos": 52, "nombre": "lata escurrida"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.660096+00	2026-12-07 18:05:15.660096+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e130068	Sardinas en aceite	sardinas en aceite	\N	c0000000-0000-0000-0000-000000000004	\N	ENVASADO	199.50	24.00	0.00	11.50	0.00	3.00	\N	1.00	G	[{"gramos": 85, "nombre": "lata escurrida"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.667625+00	2026-12-07 18:05:15.667625+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e190069	Sardinas a la plancha	sardinas a la plancha	\N	c0000000-0000-0000-0000-000000000004	\N	PLANCHA	190.00	25.00	0.00	10.00	0.00	2.80	\N	0.30	G	[{"gramos": 40, "nombre": "unidad"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.673917+00	2026-12-07 18:05:15.673917+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e1f006a	Caballa a la plancha	caballa a la plancha	\N	c0000000-0000-0000-0000-000000000004	\N	PLANCHA	231.00	24.00	0.00	15.00	0.00	3.50	\N	0.20	G	[{"gramos": 120, "nombre": "filete"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.679858+00	2026-12-07 18:05:15.679858+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e24006b	Boquerones fritos	boquerones fritos	\N	c0000000-0000-0000-0000-000000000004	\N	FRITO	243.00	20.00	7.00	15.00	0.30	2.00	0.30	0.60	G	[{"gramos": 150, "nombre": "ración"}]	{PESCADO,GLUTEN}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.68502+00	2026-12-07 18:05:15.68502+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e29006c	Dorada al horno	dorada al horno	\N	c0000000-0000-0000-0000-000000000004	\N	HORNO	146.00	23.00	0.00	6.00	0.00	1.50	\N	0.20	G	[{"gramos": 250, "nombre": "unidad limpia"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.690033+00	2026-12-07 18:05:15.690033+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e2f006d	Lubina al horno	lubina al horno	\N	c0000000-0000-0000-0000-000000000004	\N	HORNO	123.00	24.00	0.00	3.00	0.00	0.70	\N	0.20	G	[{"gramos": 250, "nombre": "unidad limpia"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.695657+00	2026-12-07 18:05:15.695657+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e34006e	Rape a la plancha	rape a la plancha	\N	c0000000-0000-0000-0000-000000000004	\N	PLANCHA	93.50	20.00	0.00	1.50	0.00	0.30	\N	0.20	G	[{"gramos": 150, "nombre": "ración"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.700955+00	2026-12-07 18:05:15.700955+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e3a006f	Lenguado a la plancha	lenguado a la plancha	\N	c0000000-0000-0000-0000-000000000004	\N	PLANCHA	89.50	19.00	0.00	1.50	0.00	0.30	\N	0.30	G	[{"gramos": 120, "nombre": "filete"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.706608+00	2026-12-07 18:05:15.706608+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e400070	Trucha a la plancha	trucha a la plancha	\N	c0000000-0000-0000-0000-000000000004	\N	PLANCHA	150.50	23.00	0.00	6.50	0.00	1.50	\N	0.20	G	[{"gramos": 200, "nombre": "unidad limpia"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.712832+00	2026-12-07 18:05:15.712832+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e460071	Gambas cocidas	gambas cocidas	\N	c0000000-0000-0000-0000-000000000004	\N	COCIDO	110.30	24.00	0.20	1.50	0.00	0.30	\N	0.80	G	[{"gramos": 100, "nombre": "ración"}]	{CRUSTACEOS}	{SULFITOS}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.718601+00	2026-12-07 18:05:15.718601+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e4d0072	Gambas a la plancha	gambas a la plancha	\N	c0000000-0000-0000-0000-000000000004	\N	PLANCHA	113.00	24.00	0.20	1.80	0.00	0.30	\N	1.00	G	[{"gramos": 100, "nombre": "ración"}]	{CRUSTACEOS}	{SULFITOS}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.725865+00	2026-12-07 18:05:15.725865+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e520073	Langostinos cocidos	langostinos cocidos	\N	c0000000-0000-0000-0000-000000000004	\N	COCIDO	99.70	22.00	0.00	1.30	0.00	0.30	\N	1.00	G	[{"gramos": 20, "nombre": "unidad"}]	{CRUSTACEOS}	{SULFITOS}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.730952+00	2026-12-07 18:05:15.730952+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e570074	Mejillones cocidos	mejillones cocidos	\N	c0000000-0000-0000-0000-000000000004	\N	COCIDO	136.50	20.00	4.00	4.50	0.00	0.90	\N	0.90	G	[{"gramos": 100, "nombre": "ración"}]	{MOLUSCOS}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.735708+00	2026-12-07 18:05:15.735708+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e5c0075	Almejas al vapor	almejas al vapor	\N	c0000000-0000-0000-0000-000000000004	\N	COCIDO	138.00	25.00	5.00	2.00	0.00	0.20	\N	1.20	G	[{"gramos": 100, "nombre": "ración"}]	{MOLUSCOS}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.740682+00	2026-12-07 18:05:15.740682+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e610076	Calamares a la plancha	calamares a la plancha	\N	c0000000-0000-0000-0000-000000000004	\N	PLANCHA	97.50	18.00	3.00	1.50	0.00	0.40	\N	0.40	G	[{"gramos": 150, "nombre": "ración"}]	{MOLUSCOS}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.745971+00	2026-12-07 18:05:15.745971+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e660077	Calamares a la romana	calamares a la romana	\N	c0000000-0000-0000-0000-000000000004	\N	FRITO	210.00	15.00	15.00	10.00	0.50	1.50	0.50	0.80	G	[{"gramos": 150, "nombre": "ración"}]	{MOLUSCOS,GLUTEN,HUEVOS}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.750722+00	2026-12-07 18:05:15.750722+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e6b0078	Pulpo cocido	pulpo cocido	\N	c0000000-0000-0000-0000-000000000004	\N	COCIDO	135.60	25.00	4.40	2.00	0.00	0.50	\N	1.00	G	[{"gramos": 150, "nombre": "ración"}]	{MOLUSCOS}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.75542+00	2026-12-07 18:05:15.75542+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e700079	Sepia a la plancha	sepia a la plancha	\N	c0000000-0000-0000-0000-000000000004	\N	PLANCHA	95.00	20.00	1.50	1.00	0.00	0.20	\N	0.80	G	[{"gramos": 150, "nombre": "ración"}]	{MOLUSCOS}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.760248+00	2026-12-07 18:05:15.760248+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e74007a	Surimi	surimi	\N	c0000000-0000-0000-0000-000000000004	\N	ENVASADO	98.10	7.50	15.00	0.90	5.00	0.20	0.50	1.70	G	[{"gramos": 17, "nombre": "barrita"}]	{PESCADO,GLUTEN,HUEVOS}	{CRUSTACEOS}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.764893+00	2026-12-07 18:05:15.764893+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e79007b	Huevo crudo	huevo crudo	\N	c0000000-0000-0000-0000-000000000005	\N	CRUDO	138.70	12.60	0.70	9.50	0.40	2.80	\N	0.40	G	[{"gramos": 55, "nombre": "unidad mediana"}, {"gramos": 63, "nombre": "unidad grande"}]	{HUEVOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.769277+00	2026-12-07 18:05:15.769277+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e7e007c	Huevo cocido	huevo cocido	\N	c0000000-0000-0000-0000-000000000005	\N	COCIDO	138.30	12.60	0.60	9.50	0.60	2.90	\N	0.30	G	[{"gramos": 50, "nombre": "unidad mediana"}]	{HUEVOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.774753+00	2026-12-07 18:05:15.774753+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e84007d	Huevo frito	huevo frito	\N	c0000000-0000-0000-0000-000000000005	\N	FRITO	190.80	13.60	0.80	14.80	0.40	4.00	\N	0.50	G	[{"gramos": 60, "nombre": "unidad"}]	{HUEVOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.780757+00	2026-12-07 18:05:15.780757+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e89007e	Huevo a la plancha	huevo a la plancha	\N	c0000000-0000-0000-0000-000000000005	\N	PLANCHA	153.80	13.00	0.70	11.00	0.40	3.00	\N	0.40	G	[{"gramos": 52, "nombre": "unidad"}]	{HUEVOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.78593+00	2026-12-07 18:05:15.78593+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e90007f	Huevos revueltos con leche	huevos revueltos con leche	\N	c0000000-0000-0000-0000-000000000005	\N	OTRA	145.00	10.00	1.50	11.00	1.30	3.40	\N	0.40	G	[{"gramos": 120, "nombre": "ración"}]	{HUEVOS,LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.79316+00	2026-12-07 18:05:15.79316+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e970080	Clara de huevo	clara de huevo	\N	c0000000-0000-0000-0000-000000000005	\N	CRUDO	48.20	10.90	0.70	0.20	0.70	0.00	\N	0.40	G	[{"gramos": 33, "nombre": "unidad"}]	{HUEVOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.799437+00	2026-12-07 18:05:15.799437+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e9b0081	Claras de huevo pasteurizadas	claras de huevo pasteurizadas	\N	c0000000-0000-0000-0000-000000000005	\N	ENVASADO	46.60	10.50	0.70	0.20	0.60	0.00	\N	0.40	G	[{"gramos": 250, "nombre": "vaso"}]	{HUEVOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.80364+00	2026-12-07 18:05:15.80364+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6e9f0082	Clara de huevo a la plancha	clara de huevo a la plancha	\N	c0000000-0000-0000-0000-000000000005	\N	PLANCHA	51.00	11.50	0.80	0.20	0.70	0.00	\N	0.40	G	[{"gramos": 100, "nombre": "ración"}]	{HUEVOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.807816+00	2026-12-07 18:05:15.807816+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ea30083	Yema de huevo	yema de huevo	\N	c0000000-0000-0000-0000-000000000005	\N	CRUDO	309.40	16.00	0.60	27.00	0.60	9.60	\N	0.10	G	[{"gramos": 17, "nombre": "unidad"}]	{HUEVOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.811573+00	2026-12-07 18:05:15.811573+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ea70084	Tortilla francesa	tortilla francesa	\N	c0000000-0000-0000-0000-000000000005	\N	PLANCHA	159.70	11.00	0.80	12.50	0.50	3.00	\N	0.50	G	[{"gramos": 120, "nombre": "unidad de dos huevos"}]	{HUEVOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.815697+00	2026-12-07 18:05:15.815697+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6eab0085	Tortilla de patatas	tortilla de patatas	\N	c0000000-0000-0000-0000-000000000005	\N	OTRA	185.50	6.50	14.00	11.50	1.00	2.00	1.30	0.60	G	[{"gramos": 120, "nombre": "pincho"}, {"gramos": 200, "nombre": "ración"}]	{HUEVOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.819646+00	2026-12-07 18:05:15.819646+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6eaf0086	Leche entera	leche entera	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	63.60	3.10	4.70	3.60	4.70	2.30	\N	0.10	ML	[{"gramos": 250, "nombre": "vaso"}, {"gramos": 200, "nombre": "taza"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.823807+00	2026-12-07 18:05:15.823807+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6eb40087	Leche semidesnatada	leche semidesnatada	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	46.40	3.20	4.80	1.60	4.80	1.00	\N	0.10	ML	[{"gramos": 250, "nombre": "vaso"}, {"gramos": 200, "nombre": "taza"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.828156+00	2026-12-07 18:05:15.828156+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6eb80088	Leche desnatada	leche desnatada	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	35.00	3.40	4.90	0.20	4.90	0.10	\N	0.10	ML	[{"gramos": 250, "nombre": "vaso"}, {"gramos": 200, "nombre": "taza"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.832594+00	2026-12-07 18:05:15.832594+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ebd0089	Leche entera sin lactosa	leche entera sin lactosa	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	63.60	3.10	4.70	3.60	4.70	2.30	\N	0.10	ML	[{"gramos": 250, "nombre": "vaso"}, {"gramos": 200, "nombre": "taza"}]	{LACTEOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.837369+00	2026-12-07 18:05:15.837369+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ec2008a	Leche semidesnatada sin lactosa	leche semidesnatada sin lactosa	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	45.50	3.20	4.80	1.50	4.80	1.00	\N	0.10	ML	[{"gramos": 250, "nombre": "vaso"}, {"gramos": 200, "nombre": "taza"}]	{LACTEOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.842378+00	2026-12-07 18:05:15.842378+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ec7008b	Leche desnatada sin lactosa	leche desnatada sin lactosa	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	35.50	3.40	4.80	0.30	4.80	0.10	\N	0.10	ML	[{"gramos": 250, "nombre": "vaso"}, {"gramos": 200, "nombre": "taza"}]	{LACTEOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.847161+00	2026-12-07 18:05:15.847161+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ecb008c	Yogur natural	yogur natural	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	60.60	3.80	4.60	3.00	4.60	2.00	\N	0.10	G	[{"gramos": 125, "nombre": "unidad"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.851645+00	2026-12-07 18:05:15.851645+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ed0008d	Yogur natural desnatado	yogur natural desnatado	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	40.90	4.30	5.70	0.10	5.70	0.10	\N	0.10	G	[{"gramos": 125, "nombre": "unidad"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.856845+00	2026-12-07 18:05:15.856845+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ed5008e	Yogur natural sin lactosa	yogur natural sin lactosa	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	60.60	3.80	4.60	3.00	4.60	2.00	\N	0.10	G	[{"gramos": 125, "nombre": "unidad"}]	{LACTEOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.861727+00	2026-12-07 18:05:15.861727+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ed9008f	Yogur griego	yogur griego	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	120.40	3.60	4.00	10.00	4.00	6.50	\N	0.10	G	[{"gramos": 125, "nombre": "unidad"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.86575+00	2026-12-07 18:05:15.86575+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6edd0090	Yogur griego sin lactosa	yogur griego sin lactosa	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	115.90	3.60	4.00	9.50	4.00	6.20	\N	0.10	G	[{"gramos": 125, "nombre": "unidad"}]	{LACTEOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.86983+00	2026-12-07 18:05:15.86983+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ee10091	Skyr natural	skyr natural	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	57.80	10.00	4.00	0.20	4.00	0.10	\N	0.10	G	[{"gramos": 150, "nombre": "unidad"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.873806+00	2026-12-07 18:05:15.873806+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ee50092	Kéfir de leche	kefir de leche	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	58.20	3.40	4.40	3.00	4.40	2.00	\N	0.10	G	[{"gramos": 200, "nombre": "vaso"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.877786+00	2026-12-07 18:05:15.877786+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6eea0093	Queso fresco de Burgos	queso fresco de burgos	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	177.00	12.00	3.00	13.00	3.00	9.00	\N	1.00	G	[{"gramos": 250, "nombre": "tarrina"}, {"gramos": 60, "nombre": "porción"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.882265+00	2026-12-07 18:05:15.882265+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6eee0094	Queso fresco de Burgos sin lactosa	queso fresco de burgos sin lactosa	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	168.00	12.00	3.00	12.00	3.00	8.50	\N	1.00	G	[{"gramos": 250, "nombre": "tarrina"}, {"gramos": 60, "nombre": "porción"}]	{LACTEOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.886273+00	2026-12-07 18:05:15.886273+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ef20095	Queso fresco batido 0 %	queso fresco batido 0 %	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	47.80	8.00	3.50	0.20	3.50	0.10	\N	0.10	G	[{"gramos": 30, "nombre": "cucharada"}, {"gramos": 250, "nombre": "tarrina"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.8901+00	2026-12-07 18:05:15.8901+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ef60096	Requesón	requeson	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	98.50	11.00	3.50	4.50	3.50	2.90	\N	0.40	G	[{"gramos": 60, "nombre": "porción"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.894232+00	2026-12-07 18:05:15.894232+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6efa0097	Queso cottage	queso cottage	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	98.30	11.50	3.40	4.30	2.70	2.70	\N	0.90	G	[{"gramos": 30, "nombre": "cucharada"}, {"gramos": 200, "nombre": "tarrina"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.898278+00	2026-12-07 18:05:15.898278+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6efe0098	Queso manchego curado	queso manchego curado	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	445.00	32.00	0.50	35.00	0.50	22.00	\N	1.80	G	[{"gramos": 15, "nombre": "loncha"}, {"gramos": 30, "nombre": "taco"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.902808+00	2026-12-07 18:05:15.902808+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f020099	Queso semicurado	queso semicurado	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	376.00	26.00	0.50	30.00	0.50	19.00	\N	1.50	G	[{"gramos": 15, "nombre": "loncha"}, {"gramos": 30, "nombre": "taco"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.90685+00	2026-12-07 18:05:15.90685+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f06009a	Queso semicurado sin lactosa	queso semicurado sin lactosa	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	376.00	26.00	0.50	30.00	0.50	19.00	\N	1.50	G	[{"gramos": 15, "nombre": "loncha"}, {"gramos": 30, "nombre": "taco"}]	{LACTEOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.910924+00	2026-12-07 18:05:15.910924+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f0b009b	Queso mozzarella	queso mozzarella	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	233.80	18.00	2.20	17.00	1.00	11.50	\N	0.60	G	[{"gramos": 125, "nombre": "bola"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.915271+00	2026-12-07 18:05:15.915271+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f0f009c	Queso parmesano	queso parmesano	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	392.00	35.00	0.00	28.00	0.00	18.00	\N	1.60	G	[{"gramos": 10, "nombre": "cucharada rallado"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.919685+00	2026-12-07 18:05:15.919685+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f13009d	Queso en lonchas para sándwich	queso en lonchas para sandwich	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	331.00	21.00	1.00	27.00	0.50	17.00	\N	1.80	G	[{"gramos": 20, "nombre": "loncha"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.923986+00	2026-12-07 18:05:15.923986+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f18009e	Rulo de queso de cabra	rulo de queso de cabra	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	301.00	18.00	1.00	25.00	1.00	17.00	\N	1.50	G	[{"gramos": 30, "nombre": "rodaja"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.92867+00	2026-12-07 18:05:15.92867+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f1d009f	Nata para cocinar	nata para cocinar	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	186.00	2.50	3.50	18.00	3.50	11.50	\N	0.10	ML	[{"gramos": 15, "nombre": "cucharada"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.93358+00	2026-12-07 18:05:15.93358+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f2100a0	Natillas	natillas	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	108.60	3.40	17.00	3.00	15.00	1.90	0.20	0.20	G	[{"gramos": 125, "nombre": "unidad"}]	{LACTEOS,HUEVOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.937811+00	2026-12-07 18:05:15.937811+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f2500a1	Flan de huevo	flan de huevo	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	129.50	4.50	20.00	3.50	18.50	1.80	\N	0.20	G	[{"gramos": 100, "nombre": "unidad"}]	{LACTEOS,HUEVOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.941594+00	2026-12-07 18:05:15.941594+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f2900a2	Bebida de soja sin azúcar	bebida de soja sin azucar	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	30.20	3.30	0.20	1.80	0.10	0.30	0.60	0.10	ML	[{"gramos": 250, "nombre": "vaso"}]	{SOJA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.945579+00	2026-12-07 18:05:15.945579+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f2d00a3	Bebida de avena	bebida de avena	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	43.90	1.00	6.60	1.50	3.30	0.20	0.80	0.10	ML	[{"gramos": 250, "nombre": "vaso"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.949773+00	2026-12-07 18:05:15.949773+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f3100a4	Bebida de almendra sin azúcar	bebida de almendra sin azucar	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	13.10	0.50	0.30	1.10	0.00	0.10	0.30	0.10	ML	[{"gramos": 250, "nombre": "vaso"}]	{FRUTOS_DE_CASCARA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.953701+00	2026-12-07 18:05:15.953701+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f3500a5	Bebida de arroz	bebida de arroz	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	47.00	0.10	9.40	1.00	4.00	0.10	0.10	0.10	ML	[{"gramos": 250, "nombre": "vaso"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.957463+00	2026-12-07 18:05:15.957463+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f3900a6	Postre de soja natural	postre de soja natural	\N	c0000000-0000-0000-0000-000000000006	\N	ENVASADO	44.70	4.00	2.00	2.30	1.00	0.40	0.60	0.10	G	[{"gramos": 125, "nombre": "unidad"}]	{SOJA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.961193+00	2026-12-07 18:05:15.961193+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f3d00a7	Arroz blanco crudo	arroz blanco crudo	\N	c0000000-0000-0000-0000-000000000007	\N	CRUDO	345.40	7.00	78.00	0.60	0.10	0.20	1.30	0.00	G	[{"gramos": 80, "nombre": "ración cruda"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.965211+00	2026-12-07 18:05:15.965211+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f4100a8	Arroz blanco cocido	arroz blanco cocido	\N	c0000000-0000-0000-0000-000000000007	\N	COCIDO	125.50	2.70	28.00	0.30	0.10	0.10	0.40	0.00	G	[{"gramos": 160, "nombre": "taza"}, {"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.969215+00	2026-12-07 18:05:15.969215+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f4500a9	Arroz integral crudo	arroz integral crudo	\N	c0000000-0000-0000-0000-000000000007	\N	CRUDO	342.30	7.50	72.00	2.70	0.80	0.50	3.50	0.00	G	[{"gramos": 80, "nombre": "ración cruda"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.97322+00	2026-12-07 18:05:15.97322+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f4900aa	Arroz integral cocido	arroz integral cocido	\N	c0000000-0000-0000-0000-000000000007	\N	COCIDO	110.50	2.60	23.00	0.90	0.30	0.20	1.80	0.00	G	[{"gramos": 160, "nombre": "taza"}, {"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.977656+00	2026-12-07 18:05:15.977656+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f4d00ab	Arroz basmati cocido	arroz basmati cocido	\N	c0000000-0000-0000-0000-000000000007	\N	COCIDO	131.60	3.00	29.00	0.40	0.10	0.10	0.60	0.00	G	[{"gramos": 160, "nombre": "taza"}, {"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.981985+00	2026-12-07 18:05:15.981985+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f5200ac	Pasta cruda	pasta cruda	\N	c0000000-0000-0000-0000-000000000007	\N	CRUDO	347.50	12.50	71.00	1.50	3.00	0.30	3.00	0.00	G	[{"gramos": 80, "nombre": "ración cruda"}]	{GLUTEN}	{HUEVOS}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.986064+00	2026-12-07 18:05:15.986064+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f5500ad	Pasta cocida	pasta cocida	\N	c0000000-0000-0000-0000-000000000007	\N	COCIDO	151.30	5.80	30.00	0.90	0.60	0.20	1.80	0.00	G	[{"gramos": 200, "nombre": "plato"}]	{GLUTEN}	{HUEVOS}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.989702+00	2026-12-07 18:05:15.989702+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f5900ae	Pasta integral cocida	pasta integral cocida	\N	c0000000-0000-0000-0000-000000000007	\N	COCIDO	135.00	5.50	26.00	1.00	0.80	0.20	3.90	0.00	G	[{"gramos": 200, "nombre": "plato"}]	{GLUTEN}	{HUEVOS}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.993383+00	2026-12-07 18:05:15.993383+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f5d00af	Espaguetis cocidos	espaguetis cocidos	\N	c0000000-0000-0000-0000-000000000007	\N	COCIDO	153.30	5.80	30.50	0.90	0.60	0.20	1.80	0.00	G	[{"gramos": 200, "nombre": "plato"}]	{GLUTEN}	{HUEVOS}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:15.997354+00	2026-12-07 18:05:15.997354+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f6100b0	Pasta sin gluten cocida	pasta sin gluten cocida	\N	c0000000-0000-0000-0000-000000000007	\N	COCIDO	142.40	2.80	31.00	0.80	0.30	0.20	1.00	0.00	G	[{"gramos": 200, "nombre": "plato"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.001193+00	2026-12-07 18:05:16.001193+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f6400b1	Cuscús cocido	cuscus cocido	\N	c0000000-0000-0000-0000-000000000007	\N	COCIDO	105.00	3.80	22.00	0.20	0.10	0.00	1.40	0.00	G	[{"gramos": 160, "nombre": "taza"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.004904+00	2026-12-07 18:05:16.004904+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f6800b2	Quinoa cruda	quinoa cruda	\N	c0000000-0000-0000-0000-000000000007	\N	CRUDO	338.00	14.00	57.00	6.00	0.00	0.70	7.00	0.00	G	[{"gramos": 60, "nombre": "ración cruda"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.00871+00	2026-12-07 18:05:16.00871+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f6c00b3	Quinoa cocida	quinoa cocida	\N	c0000000-0000-0000-0000-000000000007	\N	COCIDO	108.70	4.40	18.50	1.90	0.90	0.20	2.80	0.00	G	[{"gramos": 185, "nombre": "taza"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.012372+00	2026-12-07 18:05:16.012372+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f7000b4	Copos de avena	copos de avena	\N	c0000000-0000-0000-0000-000000000007	\N	CRUDO	351.80	13.50	58.70	7.00	1.00	1.20	10.00	0.00	G	[{"gramos": 80, "nombre": "taza"}, {"gramos": 10, "nombre": "cucharada"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.016357+00	2026-12-07 18:05:16.016357+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f7400b5	Gachas de avena con agua	gachas de avena con agua	\N	c0000000-0000-0000-0000-000000000007	\N	COCIDO	64.60	2.50	10.50	1.40	0.30	0.20	1.70	0.00	G	[{"gramos": 250, "nombre": "cuenco"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.020576+00	2026-12-07 18:05:16.020576+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f7800b6	Pan blanco de barra	pan blanco de barra	\N	c0000000-0000-0000-0000-000000000007	\N	HORNO	254.40	9.00	51.00	1.60	3.00	0.30	3.50	1.30	G	[{"gramos": 30, "nombre": "rebanada"}, {"gramos": 250, "nombre": "barra entera"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.024592+00	2026-12-07 18:05:16.024592+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f7c00b7	Pan integral	pan integral	\N	c0000000-0000-0000-0000-000000000007	\N	HORNO	231.00	10.00	41.00	3.00	4.00	0.50	7.00	1.20	G	[{"gramos": 30, "nombre": "rebanada"}]	{GLUTEN}	{SESAMO}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.028594+00	2026-12-07 18:05:16.028594+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f8000b8	Pan de molde blanco	pan de molde blanco	\N	c0000000-0000-0000-0000-000000000007	\N	ENVASADO	251.50	8.00	47.00	3.50	5.50	0.70	3.50	1.10	G	[{"gramos": 25, "nombre": "rebanada"}]	{GLUTEN}	{SOJA,SESAMO}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.03216+00	2026-12-07 18:05:16.03216+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f8300b9	Pan de molde integral	pan de molde integral	\N	c0000000-0000-0000-0000-000000000007	\N	ENVASADO	232.50	10.00	38.00	4.50	4.00	0.80	7.00	1.10	G	[{"gramos": 25, "nombre": "rebanada"}]	{GLUTEN}	{SOJA,SESAMO}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.036025+00	2026-12-07 18:05:16.036025+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f8700ba	Pan de centeno	pan de centeno	\N	c0000000-0000-0000-0000-000000000007	\N	HORNO	217.30	8.50	42.00	1.70	3.00	0.30	6.00	1.30	G	[{"gramos": 30, "nombre": "rebanada"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.039694+00	2026-12-07 18:05:16.039694+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f8b00bb	Pan de pita	pan de pita	\N	c0000000-0000-0000-0000-000000000007	\N	HORNO	266.80	9.00	55.00	1.20	1.50	0.20	2.20	1.30	G	[{"gramos": 60, "nombre": "unidad"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.043752+00	2026-12-07 18:05:16.043752+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f8f00bc	Pan sin gluten	pan sin gluten	\N	c0000000-0000-0000-0000-000000000007	\N	ENVASADO	241.00	4.00	45.00	5.00	3.00	0.60	6.00	1.10	G	[{"gramos": 30, "nombre": "rebanada"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.047792+00	2026-12-07 18:05:16.047792+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f9300bd	Pan tostado	pan tostado	\N	c0000000-0000-0000-0000-000000000007	\N	ENVASADO	380.00	11.50	70.00	6.00	5.00	0.80	5.00	1.30	G	[{"gramos": 8, "nombre": "unidad"}]	{GLUTEN}	{SESAMO}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.051606+00	2026-12-07 18:05:16.051606+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f9700be	Pan rallado	pan rallado	\N	c0000000-0000-0000-0000-000000000007	\N	ENVASADO	381.00	12.00	72.00	5.00	5.00	1.00	4.50	1.20	G	[{"gramos": 10, "nombre": "cucharada"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.055654+00	2026-12-07 18:05:16.055654+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6f9c00bf	Tortitas de arroz	tortitas de arroz	\N	c0000000-0000-0000-0000-000000000007	\N	ENVASADO	379.00	8.00	80.00	3.00	0.50	0.60	3.00	0.00	G	[{"gramos": 8, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.060128+00	2026-12-07 18:05:16.060128+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fa000c0	Tortitas de maíz	tortitas de maiz	\N	c0000000-0000-0000-0000-000000000007	\N	ENVASADO	379.50	8.00	79.00	3.50	0.50	0.50	4.00	0.10	G	[{"gramos": 8, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.064803+00	2026-12-07 18:05:16.064803+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fa400c1	Tortilla de trigo	tortilla de trigo	\N	c0000000-0000-0000-0000-000000000007	\N	ENVASADO	297.50	8.50	49.00	7.50	3.00	3.00	3.00	1.20	G	[{"gramos": 60, "nombre": "unidad"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.068652+00	2026-12-07 18:05:16.068652+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fa800c2	Copos de maíz	copos de maiz	\N	c0000000-0000-0000-0000-000000000007	\N	ENVASADO	372.10	7.00	84.00	0.90	8.00	0.20	3.00	1.10	G	[{"gramos": 30, "nombre": "taza"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.072286+00	2026-12-07 18:05:16.072286+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fac00c3	Muesli sin azúcar añadido	muesli sin azucar anadido	\N	c0000000-0000-0000-0000-000000000007	\N	ENVASADO	343.00	10.00	60.00	7.00	15.00	1.20	8.00	0.10	G	[{"gramos": 50, "nombre": "ración"}]	{GLUTEN,FRUTOS_DE_CASCARA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.076223+00	2026-12-07 18:05:16.076223+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6faf00c4	Granola	granola	\N	c0000000-0000-0000-0000-000000000007	\N	ENVASADO	428.00	9.00	62.00	16.00	20.00	3.50	6.00	0.30	G	[{"gramos": 50, "nombre": "ración"}]	{GLUTEN,FRUTOS_DE_CASCARA}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.080022+00	2026-12-07 18:05:16.080022+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fb300c5	Harina de trigo	harina de trigo	\N	c0000000-0000-0000-0000-000000000007	\N	CRUDO	341.00	10.00	73.00	1.00	0.30	0.20	3.00	0.00	G	[{"gramos": 10, "nombre": "cucharada"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.08368+00	2026-12-07 18:05:16.08368+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fb700c6	Harina de avena	harina de avena	\N	c0000000-0000-0000-0000-000000000007	\N	CRUDO	355.00	13.00	60.00	7.00	1.00	1.20	9.00	0.00	G	[{"gramos": 40, "nombre": "cacito"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.087713+00	2026-12-07 18:05:16.087713+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fbc00c7	Galletas tipo María	galletas tipo maria	\N	c0000000-0000-0000-0000-000000000007	\N	ENVASADO	436.00	7.00	75.00	12.00	22.00	5.50	2.50	0.60	G	[{"gramos": 6, "nombre": "unidad"}]	{GLUTEN}	{LACTEOS,FRUTOS_DE_CASCARA,SOJA}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.092156+00	2026-12-07 18:05:16.092156+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fc000c8	Cruasán	cruasan	\N	c0000000-0000-0000-0000-000000000007	\N	HORNO	401.00	8.00	45.00	21.00	11.00	12.00	2.50	0.90	G	[{"gramos": 60, "nombre": "unidad"}]	{GLUTEN,LACTEOS,HUEVOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.096691+00	2026-12-07 18:05:16.096691+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fc400c9	Palomitas de maíz sin mantequilla	palomitas de maiz sin mantequilla	\N	c0000000-0000-0000-0000-000000000007	\N	OTRA	340.50	12.00	63.00	4.50	0.90	0.60	14.50	0.00	G	[{"gramos": 30, "nombre": "cuenco"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.100738+00	2026-12-07 18:05:16.100738+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fc800ca	Lentejas crudas	lentejas crudas	\N	c0000000-0000-0000-0000-000000000008	\N	CRUDO	297.90	24.00	48.00	1.10	2.00	0.20	11.00	0.00	G	[{"gramos": 70, "nombre": "ración cruda"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.104532+00	2026-12-07 18:05:16.104532+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fcc00cb	Lentejas cocidas	lentejas cocidas	\N	c0000000-0000-0000-0000-000000000008	\N	COCIDO	104.80	9.00	16.30	0.40	1.80	0.10	7.90	0.00	G	[{"gramos": 250, "nombre": "plato"}, {"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.108781+00	2026-12-07 18:05:16.108781+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fd000cc	Lentejas cocidas en conserva	lentejas cocidas en conserva	\N	c0000000-0000-0000-0000-000000000008	\N	ENVASADO	82.50	7.50	12.00	0.50	0.80	0.10	5.00	0.50	G	[{"gramos": 250, "nombre": "bote escurrido"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.112739+00	2026-12-07 18:05:16.112739+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fd400cd	Lentejas estofadas con chorizo	lentejas estofadas con chorizo	\N	c0000000-0000-0000-0000-000000000008	\N	COCIDO	129.00	8.00	13.00	5.00	1.50	1.70	5.00	0.80	G	[{"gramos": 300, "nombre": "plato"}]	{}	{APIO}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.116446+00	2026-12-07 18:05:16.116446+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fd800ce	Garbanzos crudos	garbanzos crudos	\N	c0000000-0000-0000-0000-000000000008	\N	CRUDO	334.00	20.00	50.00	6.00	4.80	0.60	15.00	0.10	G	[{"gramos": 70, "nombre": "ración cruda"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.120855+00	2026-12-07 18:05:16.120855+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fdc00cf	Garbanzos cocidos	garbanzos cocidos	\N	c0000000-0000-0000-0000-000000000008	\N	COCIDO	139.00	8.90	20.00	2.60	4.80	0.30	7.60	0.00	G	[{"gramos": 250, "nombre": "plato"}, {"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.12467+00	2026-12-07 18:05:16.12467+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fe000d0	Garbanzos cocidos en conserva	garbanzos cocidos en conserva	\N	c0000000-0000-0000-0000-000000000008	\N	ENVASADO	102.50	7.00	13.00	2.50	0.50	0.30	5.00	0.60	G	[{"gramos": 250, "nombre": "bote escurrido"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.128303+00	2026-12-07 18:05:16.128303+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fe400d1	Alubias blancas cocidas	alubias blancas cocidas	\N	c0000000-0000-0000-0000-000000000008	\N	COCIDO	100.50	9.00	15.00	0.50	0.30	0.10	6.30	0.00	G	[{"gramos": 250, "nombre": "plato"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.132099+00	2026-12-07 18:05:16.132099+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fe700d2	Alubias blancas en conserva	alubias blancas en conserva	\N	c0000000-0000-0000-0000-000000000008	\N	ENVASADO	78.50	6.50	12.00	0.50	0.60	0.10	6.00	0.60	G	[{"gramos": 250, "nombre": "bote escurrido"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.135937+00	2026-12-07 18:05:16.135937+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6feb00d3	Alubias rojas cocidas	alubias rojas cocidas	\N	c0000000-0000-0000-0000-000000000008	\N	COCIDO	103.30	8.70	16.00	0.50	0.30	0.10	6.40	0.00	G	[{"gramos": 250, "nombre": "plato"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.139788+00	2026-12-07 18:05:16.139788+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fef00d4	Guisantes cocidos	guisantes cocidos	\N	c0000000-0000-0000-0000-000000000008	\N	COCIDO	63.20	5.40	9.50	0.40	5.90	0.10	5.50	0.00	G	[{"gramos": 150, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.143686+00	2026-12-07 18:05:16.143686+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ff300d5	Habas cocidas	habas cocidas	\N	c0000000-0000-0000-0000-000000000008	\N	COCIDO	82.00	7.60	12.00	0.40	1.80	0.10	5.40	0.00	G	[{"gramos": 150, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.147794+00	2026-12-07 18:05:16.147794+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ff800d6	Edamame cocido	edamame cocido	\N	c0000000-0000-0000-0000-000000000008	\N	COCIDO	109.20	11.90	3.70	5.20	2.20	0.60	5.20	0.00	G	[{"gramos": 100, "nombre": "ración"}]	{SOJA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.152177+00	2026-12-07 18:05:16.152177+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6ffc00d7	Soja texturizada	soja texturizada	\N	c0000000-0000-0000-0000-000000000008	\N	CRUDO	265.00	50.00	14.00	1.00	7.00	0.10	18.00	0.00	G	[{"gramos": 50, "nombre": "ración seca"}]	{SOJA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.156277+00	2026-12-07 18:05:16.156277+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae6fff00d8	Tofu firme	tofu firme	\N	c0000000-0000-0000-0000-000000000008	\N	ENVASADO	122.30	12.50	1.20	7.50	0.60	1.10	1.00	0.00	G	[{"gramos": 200, "nombre": "bloque"}, {"gramos": 100, "nombre": "ración"}]	{SOJA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.159994+00	2026-12-07 18:05:16.159994+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae700300d9	Tofu a la plancha	tofu a la plancha	\N	c0000000-0000-0000-0000-000000000008	\N	PLANCHA	147.00	15.00	1.50	9.00	0.70	1.30	1.20	0.00	G	[{"gramos": 100, "nombre": "ración"}]	{SOJA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.163545+00	2026-12-07 18:05:16.163545+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae700700da	Hummus	hummus	\N	c0000000-0000-0000-0000-000000000008	\N	ENVASADO	227.00	7.50	11.00	17.00	0.30	2.00	6.00	0.90	G	[{"gramos": 30, "nombre": "cucharada"}]	{SESAMO}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.167124+00	2026-12-07 18:05:16.167124+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae700a00db	Altramuces en salmuera	altramuces en salmuera	\N	c0000000-0000-0000-0000-000000000008	\N	ENVASADO	106.10	16.00	4.00	2.90	0.50	0.30	4.80	2.00	G	[{"gramos": 40, "nombre": "puñado"}]	{ALTRAMUCES}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.170731+00	2026-12-07 18:05:16.170731+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae700e00dc	Almendras crudas	almendras crudas	\N	c0000000-0000-0000-0000-000000000009	\N	CRUDO	570.40	21.00	9.10	50.00	4.40	3.80	12.50	0.00	G	[{"gramos": 30, "nombre": "puñado"}]	{FRUTOS_DE_CASCARA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.174232+00	2026-12-07 18:05:16.174232+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae701200dd	Almendras tostadas	almendras tostadas	\N	c0000000-0000-0000-0000-000000000009	\N	HORNO	588.00	21.00	9.00	52.00	4.90	4.00	11.00	0.00	G	[{"gramos": 30, "nombre": "puñado"}]	{FRUTOS_DE_CASCARA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.178046+00	2026-12-07 18:05:16.178046+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae701500de	Nueces	nueces	\N	c0000000-0000-0000-0000-000000000009	\N	CRUDO	673.80	15.20	7.00	65.00	2.60	6.10	6.70	0.00	G	[{"gramos": 30, "nombre": "puñado"}, {"gramos": 5, "nombre": "unidad"}]	{FRUTOS_DE_CASCARA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.18184+00	2026-12-07 18:05:16.18184+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae701900df	Avellanas	avellanas	\N	c0000000-0000-0000-0000-000000000009	\N	CRUDO	637.00	15.00	7.00	61.00	4.30	4.50	9.70	0.00	G	[{"gramos": 30, "nombre": "puñado"}]	{FRUTOS_DE_CASCARA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.185817+00	2026-12-07 18:05:16.185817+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae701d00e0	Anacardos	anacardos	\N	c0000000-0000-0000-0000-000000000009	\N	HORNO	588.00	18.00	30.00	44.00	5.90	7.80	3.30	0.00	G	[{"gramos": 30, "nombre": "puñado"}]	{FRUTOS_DE_CASCARA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.189636+00	2026-12-07 18:05:16.189636+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae702100e1	Pistachos tostados	pistachos tostados	\N	c0000000-0000-0000-0000-000000000009	\N	HORNO	557.00	20.00	18.00	45.00	7.70	5.60	10.00	1.00	G	[{"gramos": 30, "nombre": "puñado"}]	{FRUTOS_DE_CASCARA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.193422+00	2026-12-07 18:05:16.193422+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae702500e2	Cacahuetes tostados	cacahuetes tostados	\N	c0000000-0000-0000-0000-000000000009	\N	HORNO	595.00	25.00	13.50	49.00	4.20	6.90	8.00	0.00	G	[{"gramos": 30, "nombre": "puñado"}]	{CACAHUETES}	{FRUTOS_DE_CASCARA}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.19759+00	2026-12-07 18:05:16.19759+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae702900e3	Crema de cacahuete	crema de cacahuete	\N	c0000000-0000-0000-0000-000000000009	\N	ENVASADO	602.00	25.00	13.00	50.00	4.00	9.00	7.00	0.00	G	[{"gramos": 15, "nombre": "cucharada"}]	{CACAHUETES}	{FRUTOS_DE_CASCARA}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.201567+00	2026-12-07 18:05:16.201567+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae702d00e4	Crema de almendras	crema de almendras	\N	c0000000-0000-0000-0000-000000000009	\N	ENVASADO	615.00	21.00	9.00	55.00	4.40	4.20	10.00	0.00	G	[{"gramos": 15, "nombre": "cucharada"}]	{FRUTOS_DE_CASCARA}	{CACAHUETES}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.205557+00	2026-12-07 18:05:16.205557+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae703200e5	Mezcla de frutos secos naturales	mezcla de frutos secos naturales	\N	c0000000-0000-0000-0000-000000000009	\N	CRUDO	596.00	20.00	12.00	52.00	4.00	6.00	8.00	0.00	G	[{"gramos": 30, "nombre": "puñado"}]	{FRUTOS_DE_CASCARA,CACAHUETES}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.210248+00	2026-12-07 18:05:16.210248+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae703600e6	Pipas de girasol peladas	pipas de girasol peladas	\N	c0000000-0000-0000-0000-000000000009	\N	HORNO	588.60	21.00	11.40	51.00	2.60	4.50	8.60	0.00	G	[{"gramos": 30, "nombre": "puñado"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.21417+00	2026-12-07 18:05:16.21417+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae703900e7	Pipas de calabaza	pipas de calabaza	\N	c0000000-0000-0000-0000-000000000009	\N	HORNO	581.00	30.00	5.00	49.00	1.40	8.70	6.00	0.00	G	[{"gramos": 30, "nombre": "puñado"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.217956+00	2026-12-07 18:05:16.217956+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae703d00e8	Semillas de chía	semillas de chia	\N	c0000000-0000-0000-0000-000000000009	\N	CRUDO	379.00	17.00	8.00	31.00	0.00	3.30	34.00	0.00	G	[{"gramos": 12, "nombre": "cucharada"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.221713+00	2026-12-07 18:05:16.221713+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae704100e9	Semillas de lino	semillas de lino	\N	c0000000-0000-0000-0000-000000000009	\N	CRUDO	456.40	18.00	1.60	42.00	1.60	3.70	27.00	0.00	G	[{"gramos": 10, "nombre": "cucharada"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.225506+00	2026-12-07 18:05:16.225506+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae704500ea	Semillas de sésamo	semillas de sesamo	\N	c0000000-0000-0000-0000-000000000009	\N	CRUDO	570.00	18.00	12.00	50.00	0.30	7.00	12.00	0.00	G	[{"gramos": 9, "nombre": "cucharada"}]	{SESAMO}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.229127+00	2026-12-07 18:05:16.229127+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae704800eb	Coco rallado	coco rallado	\N	c0000000-0000-0000-0000-000000000009	\N	OTRA	640.60	6.90	7.00	65.00	6.40	57.00	16.00	0.00	G	[{"gramos": 7, "nombre": "cucharada"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.232785+00	2026-12-07 18:05:16.232785+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae704c00ec	Castañas asadas	castanas asadas	\N	c0000000-0000-0000-0000-000000000009	\N	HORNO	224.60	3.20	48.00	2.20	10.60	0.40	5.10	0.00	G	[{"gramos": 10, "nombre": "unidad"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.236396+00	2026-12-07 18:05:16.236396+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae705000ed	Aceite de oliva virgen extra	aceite de oliva virgen extra	\N	c0000000-0000-0000-0000-000000000010	\N	ENVASADO	899.10	0.00	0.00	99.90	0.00	14.00	\N	0.00	G	[{"gramos": 10, "nombre": "cucharada"}, {"gramos": 4, "nombre": "cucharadita"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.240112+00	2026-12-07 18:05:16.240112+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae705300ee	Aceite de oliva	aceite de oliva	\N	c0000000-0000-0000-0000-000000000010	\N	ENVASADO	899.10	0.00	0.00	99.90	0.00	14.00	\N	0.00	G	[{"gramos": 10, "nombre": "cucharada"}, {"gramos": 4, "nombre": "cucharadita"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.243718+00	2026-12-07 18:05:16.243718+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae705700ef	Aceite de girasol	aceite de girasol	\N	c0000000-0000-0000-0000-000000000010	\N	ENVASADO	899.10	0.00	0.00	99.90	0.00	10.00	\N	0.00	G	[{"gramos": 10, "nombre": "cucharada"}, {"gramos": 4, "nombre": "cucharadita"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.247674+00	2026-12-07 18:05:16.247674+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae705c00f0	Aceite de coco	aceite de coco	\N	c0000000-0000-0000-0000-000000000010	\N	ENVASADO	899.10	0.00	0.00	99.90	0.00	87.00	\N	0.00	G	[{"gramos": 10, "nombre": "cucharada"}, {"gramos": 4, "nombre": "cucharadita"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.252159+00	2026-12-07 18:05:16.252159+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae706000f1	Mantequilla	mantequilla	\N	c0000000-0000-0000-0000-000000000010	\N	ENVASADO	743.20	0.70	0.60	82.00	0.60	52.00	\N	0.00	G	[{"gramos": 10, "nombre": "porción"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.256226+00	2026-12-07 18:05:16.256226+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae706300f2	Mantequilla sin lactosa	mantequilla sin lactosa	\N	c0000000-0000-0000-0000-000000000010	\N	ENVASADO	743.20	0.70	0.60	82.00	0.60	52.00	\N	0.00	G	[{"gramos": 10, "nombre": "porción"}]	{LACTEOS}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.259981+00	2026-12-07 18:05:16.259981+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae706700f3	Margarina vegetal	margarina vegetal	\N	c0000000-0000-0000-0000-000000000010	\N	ENVASADO	632.80	0.20	0.50	70.00	0.50	25.00	\N	1.00	G	[{"gramos": 10, "nombre": "porción"}]	{}	{LACTEOS}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.263713+00	2026-12-07 18:05:16.263713+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae706b00f4	Mayonesa	mayonesa	\N	c0000000-0000-0000-0000-000000000010	\N	ENVASADO	686.20	1.30	1.50	75.00	1.00	6.00	\N	1.40	G	[{"gramos": 15, "nombre": "cucharada"}]	{HUEVOS}	{MOSTAZA}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.267681+00	2026-12-07 18:05:16.267681+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae706f00f5	Manteca de cerdo	manteca de cerdo	\N	c0000000-0000-0000-0000-000000000010	\N	ENVASADO	899.10	0.00	0.00	99.90	0.00	39.00	\N	0.00	G	[{"gramos": 12, "nombre": "cucharada"}]	{}	{}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.271233+00	2026-12-07 18:05:16.271233+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae707200f6	Agua mineral	agua mineral	\N	c0000000-0000-0000-0000-000000000011	\N	ENVASADO	0.00	0.00	0.00	0.00	0.00	0.00	\N	0.00	ML	[{"gramos": 250, "nombre": "vaso"}, {"gramos": 500, "nombre": "botella"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.274746+00	2026-12-07 18:05:16.274746+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae707600f7	Café solo	cafe solo	\N	c0000000-0000-0000-0000-000000000011	\N	OTRA	1.60	0.10	0.30	0.00	0.00	0.00	\N	0.00	ML	[{"gramos": 50, "nombre": "taza"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.278393+00	2026-12-07 18:05:16.278393+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae707b00f8	Café con leche semidesnatada	cafe con leche semidesnatada	\N	c0000000-0000-0000-0000-000000000011	\N	OTRA	24.00	1.70	2.50	0.80	2.50	0.50	\N	0.10	ML	[{"gramos": 200, "nombre": "taza"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.283263+00	2026-12-07 18:05:16.283263+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae707f00f9	Café con bebida de avena	cafe con bebida de avena	\N	c0000000-0000-0000-0000-000000000011	\N	OTRA	23.60	0.60	3.50	0.80	1.80	0.10	0.40	0.10	ML	[{"gramos": 200, "nombre": "taza"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.287212+00	2026-12-07 18:05:16.287212+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae708300fa	Té o infusión sin azúcar	te o infusion sin azucar	\N	c0000000-0000-0000-0000-000000000011	\N	OTRA	0.80	0.00	0.20	0.00	0.00	0.00	\N	0.00	ML	[{"gramos": 250, "nombre": "taza"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.291054+00	2026-12-07 18:05:16.291054+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae708600fb	Zumo de naranja natural	zumo de naranja natural	\N	c0000000-0000-0000-0000-000000000011	\N	CRUDO	44.60	0.70	10.00	0.20	8.40	0.00	0.20	0.00	ML	[{"gramos": 200, "nombre": "vaso"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.294931+00	2026-12-07 18:05:16.294931+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae708a00fc	Zumo de manzana envasado	zumo de manzana envasado	\N	c0000000-0000-0000-0000-000000000011	\N	ENVASADO	45.30	0.10	11.00	0.10	10.00	0.00	0.10	0.00	ML	[{"gramos": 200, "nombre": "vaso"}, {"gramos": 200, "nombre": "brick"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.2989+00	2026-12-07 18:05:16.2989+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae708f00fd	Zumo de tomate	zumo de tomate	\N	c0000000-0000-0000-0000-000000000011	\N	ENVASADO	16.10	0.80	3.00	0.10	2.60	0.00	0.40	0.50	ML	[{"gramos": 200, "nombre": "vaso"}]	{}	{APIO}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.303174+00	2026-12-07 18:05:16.303174+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae709300fe	Bebida isotónica	bebida isotonica	\N	c0000000-0000-0000-0000-000000000011	\N	ENVASADO	24.00	0.00	6.00	0.00	5.50	0.00	\N	0.30	ML	[{"gramos": 500, "nombre": "botella"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.307429+00	2026-12-07 18:05:16.307429+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae709700ff	Refresco de cola	refresco de cola	\N	c0000000-0000-0000-0000-000000000011	\N	ENVASADO	42.40	0.00	10.60	0.00	10.60	0.00	\N	0.00	ML	[{"gramos": 330, "nombre": "lata"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.312082+00	2026-12-07 18:05:16.312082+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae709d0100	Refresco de cola sin azúcar	refresco de cola sin azucar	\N	c0000000-0000-0000-0000-000000000011	\N	ENVASADO	0.00	0.00	0.00	0.00	0.00	0.00	\N	0.00	ML	[{"gramos": 330, "nombre": "lata"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.317975+00	2026-12-07 18:05:16.317975+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70a10101	Bebida energética	bebida energetica	\N	c0000000-0000-0000-0000-000000000011	\N	ENVASADO	44.00	0.00	11.00	0.00	11.00	0.00	\N	0.20	ML	[{"gramos": 250, "nombre": "lata"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.322005+00	2026-12-07 18:05:16.322005+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70a50102	Cerveza sin alcohol	cerveza sin alcohol	\N	c0000000-0000-0000-0000-000000000011	\N	ENVASADO	19.20	0.30	4.50	0.00	3.00	0.00	\N	0.00	ML	[{"gramos": 200, "nombre": "caña"}, {"gramos": 330, "nombre": "lata"}]	{GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.32573+00	2026-12-07 18:05:16.32573+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70a90103	Batido de cacao	batido de cacao	\N	c0000000-0000-0000-0000-000000000011	\N	ENVASADO	66.30	3.20	10.00	1.50	9.50	1.00	0.30	0.10	ML	[{"gramos": 200, "nombre": "brick"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.329416+00	2026-12-07 18:05:16.329416+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70ac0104	Horchata de chufa	horchata de chufa	\N	c0000000-0000-0000-0000-000000000011	\N	ENVASADO	72.50	0.50	12.00	2.50	11.00	0.40	0.20	0.00	ML	[{"gramos": 250, "nombre": "vaso"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.332979+00	2026-12-07 18:05:16.332979+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70b00105	Agua de coco	agua de coco	\N	c0000000-0000-0000-0000-000000000011	\N	ENVASADO	17.40	0.20	3.70	0.20	3.00	0.20	\N	0.10	ML	[{"gramos": 330, "nombre": "brick"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.336343+00	2026-12-07 18:05:16.336343+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70b30106	Guisantes congelados	guisantes congelados	\N	c0000000-0000-0000-0000-000000000012	\N	CRUDO	63.20	5.40	9.50	0.40	5.00	0.10	5.70	0.00	G	[{"gramos": 150, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.340021+00	2026-12-07 18:05:16.340021+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70b70107	Menestra de verduras congelada	menestra de verduras congelada	\N	c0000000-0000-0000-0000-000000000012	\N	CRUDO	42.00	2.60	7.00	0.40	3.00	0.10	4.00	0.10	G	[{"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.343641+00	2026-12-07 18:05:16.343641+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70bb0108	Espinacas congeladas	espinacas congeladas	\N	c0000000-0000-0000-0000-000000000012	\N	CRUDO	19.40	2.90	0.60	0.60	0.40	0.10	2.90	0.20	G	[{"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.347503+00	2026-12-07 18:05:16.347503+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70bf0109	Brócoli congelado	brocoli congelado	\N	c0000000-0000-0000-0000-000000000012	\N	CRUDO	28.80	2.80	3.50	0.40	1.50	0.10	3.00	0.00	G	[{"gramos": 200, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.351188+00	2026-12-07 18:05:16.351188+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70c2010a	Frutos rojos congelados	frutos rojos congelados	\N	c0000000-0000-0000-0000-000000000012	\N	CRUDO	35.20	0.90	7.00	0.40	6.00	0.00	4.00	0.00	G	[{"gramos": 140, "nombre": "taza"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.354766+00	2026-12-07 18:05:16.354766+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70c6010b	Salmón congelado	salmon congelado	\N	c0000000-0000-0000-0000-000000000012	\N	CRUDO	197.00	20.00	0.00	13.00	0.00	3.00	\N	0.10	G	[{"gramos": 125, "nombre": "filete"}]	{PESCADO}	{}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.358436+00	2026-12-07 18:05:16.358436+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70ca010c	Langostinos congelados crudos	langostinos congelados crudos	\N	c0000000-0000-0000-0000-000000000012	\N	CRUDO	89.00	20.00	0.00	1.00	0.00	0.20	\N	1.00	G	[{"gramos": 100, "nombre": "ración"}]	{CRUSTACEOS}	{SULFITOS}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.362497+00	2026-12-07 18:05:16.362497+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70ce010d	Varitas de merluza empanadas	varitas de merluza empanadas	\N	c0000000-0000-0000-0000-000000000012	\N	HORNO	205.00	12.00	19.00	9.00	1.50	0.90	1.00	0.90	G	[{"gramos": 30, "nombre": "unidad"}]	{PESCADO,GLUTEN}	{LACTEOS,HUEVOS}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.366319+00	2026-12-07 18:05:16.366319+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70d2010e	Pizza margarita congelada	pizza margarita congelada	\N	c0000000-0000-0000-0000-000000000012	\N	HORNO	241.00	10.00	30.00	9.00	3.50	4.00	2.00	1.20	G	[{"gramos": 100, "nombre": "porción"}, {"gramos": 350, "nombre": "pizza entera"}]	{GLUTEN,LACTEOS}	{SOJA}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.370125+00	2026-12-07 18:05:16.370125+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70d5010f	Croquetas de jamón	croquetas de jamon	\N	c0000000-0000-0000-0000-000000000012	\N	FRITO	224.00	7.00	22.00	12.00	2.00	2.50	1.00	1.30	G	[{"gramos": 30, "nombre": "unidad"}]	{GLUTEN,LACTEOS,HUEVOS}	{}	t	t	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.373841+00	2026-12-07 18:05:16.373841+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70d90110	Patatas prefritas al horno	patatas prefritas al horno	\N	c0000000-0000-0000-0000-000000000012	\N	HORNO	161.00	3.00	26.00	5.00	0.50	0.50	3.00	0.50	G	[{"gramos": 150, "nombre": "ración"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.377789+00	2026-12-07 18:05:16.377789+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70dd0111	Helado de vainilla	helado de vainilla	\N	c0000000-0000-0000-0000-000000000012	\N	ENVASADO	205.00	3.50	23.00	11.00	21.00	7.00	0.50	0.20	G	[{"gramos": 60, "nombre": "bola"}]	{LACTEOS,HUEVOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.38161+00	2026-12-07 18:05:16.38161+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70e10112	Proteína de suero en polvo	proteina de suero en polvo	\N	c0000000-0000-0000-0000-000000000013	\N	ENVASADO	390.00	78.00	6.00	6.00	5.00	3.50	\N	0.50	G	[{"gramos": 30, "nombre": "cacito"}]	{LACTEOS}	{SOJA,GLUTEN}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.385188+00	2026-12-07 18:05:16.385188+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70e50113	Proteína de suero aislada	proteina de suero aislada	\N	c0000000-0000-0000-0000-000000000013	\N	ENVASADO	369.00	88.00	2.00	1.00	1.50	0.60	\N	0.60	G	[{"gramos": 30, "nombre": "cacito"}]	{LACTEOS}	{SOJA}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.389029+00	2026-12-07 18:05:16.389029+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70e90114	Caseína micelar en polvo	caseina micelar en polvo	\N	c0000000-0000-0000-0000-000000000013	\N	ENVASADO	357.50	80.00	6.00	1.50	4.00	1.00	\N	0.40	G	[{"gramos": 30, "nombre": "cacito"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.393127+00	2026-12-07 18:05:16.393127+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70ed0115	Proteína de guisante en polvo	proteina de guisante en polvo	\N	c0000000-0000-0000-0000-000000000013	\N	ENVASADO	386.00	80.00	3.00	6.00	0.50	1.00	4.00	1.50	G	[{"gramos": 30, "nombre": "cacito"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.397137+00	2026-12-07 18:05:16.397137+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70f10116	Batido de proteínas listo para beber	batido de proteinas listo para beber	\N	c0000000-0000-0000-0000-000000000013	\N	ENVASADO	47.20	7.00	3.00	0.80	2.50	0.50	\N	0.20	ML	[{"gramos": 330, "nombre": "botella"}]	{LACTEOS}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.401171+00	2026-12-07 18:05:16.401171+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70f50117	Barrita de proteínas	barrita de proteinas	\N	c0000000-0000-0000-0000-000000000013	\N	ENVASADO	360.00	33.00	30.00	12.00	4.00	6.00	10.00	0.60	G	[{"gramos": 60, "nombre": "unidad"}]	{LACTEOS,SOJA}	{FRUTOS_DE_CASCARA,CACAHUETES,GLUTEN}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.405121+00	2026-12-07 18:05:16.405121+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70f90118	Barrita de cereales	barrita de cereales	\N	c0000000-0000-0000-0000-000000000013	\N	ENVASADO	386.00	6.00	68.00	10.00	30.00	4.50	5.00	0.40	G	[{"gramos": 25, "nombre": "unidad"}]	{GLUTEN}	{FRUTOS_DE_CASCARA,LACTEOS}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.409064+00	2026-12-07 18:05:16.409064+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae70fc0119	Gel energético	gel energetico	\N	c0000000-0000-0000-0000-000000000013	\N	ENVASADO	280.00	0.00	70.00	0.00	20.00	0.00	\N	0.30	G	[{"gramos": 40, "nombre": "sobre"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.41273+00	2026-12-07 18:05:16.41273+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae7100011a	Maltodextrina en polvo	maltodextrina en polvo	\N	c0000000-0000-0000-0000-000000000013	\N	ENVASADO	380.00	0.00	95.00	0.00	5.00	0.00	\N	0.00	G	[{"gramos": 30, "nombre": "cacito"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.416355+00	2026-12-07 18:05:16.416355+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae7103011b	Bebida de recuperación en polvo	bebida de recuperacion en polvo	\N	c0000000-0000-0000-0000-000000000013	\N	ENVASADO	355.00	20.00	62.00	3.00	30.00	1.50	\N	1.00	G	[{"gramos": 50, "nombre": "cacito"}]	{LACTEOS}	{SOJA}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.419904+00	2026-12-07 18:05:16.419904+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae7107011c	Crema de arroz en polvo	crema de arroz en polvo	\N	c0000000-0000-0000-0000-000000000013	\N	ENVASADO	357.00	7.00	80.00	1.00	0.50	0.30	1.50	0.00	G	[{"gramos": 40, "nombre": "cacito"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.423545+00	2026-12-07 18:05:16.423545+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae710b011d	Creatina monohidrato	creatina monohidrato	\N	c0000000-0000-0000-0000-000000000013	\N	ENVASADO	0.00	0.00	0.00	0.00	0.00	0.00	\N	0.00	G	[{"gramos": 5, "nombre": "cacito"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.427785+00	2026-12-07 18:05:16.427785+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae710f011e	Miel	miel	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	321.60	0.40	80.00	0.00	80.00	0.00	0.20	0.00	G	[{"gramos": 20, "nombre": "cucharada"}, {"gramos": 7, "nombre": "cucharadita"}]	{}	{}	t	f	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.431754+00	2026-12-07 18:05:16.431754+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae7113011f	Azúcar blanco	azucar blanco	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	400.00	0.00	100.00	0.00	100.00	0.00	\N	0.00	G	[{"gramos": 5, "nombre": "cucharadita"}, {"gramos": 8, "nombre": "sobre"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.435552+00	2026-12-07 18:05:16.435552+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae71170120	Chocolate negro 70 %	chocolate negro 70 %	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	546.00	8.00	34.00	42.00	28.00	25.00	11.00	0.00	G	[{"gramos": 10, "nombre": "onza"}]	{}	{LACTEOS,FRUTOS_DE_CASCARA}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.439403+00	2026-12-07 18:05:16.439403+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae711b0121	Cacao puro en polvo	cacao puro en polvo	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	321.00	20.00	13.00	21.00	1.00	12.50	30.00	0.10	G	[{"gramos": 10, "nombre": "cucharada"}]	{}	{LACTEOS}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.443189+00	2026-12-07 18:05:16.443189+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae711e0122	Crema de cacao con avellanas	crema de cacao con avellanas	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	531.00	6.00	57.00	31.00	56.00	10.60	3.40	0.10	G	[{"gramos": 15, "nombre": "cucharada"}]	{FRUTOS_DE_CASCARA,LACTEOS,SOJA}	{}	t	t	f	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.446827+00	2026-12-07 18:05:16.446827+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae71220123	Mermelada	mermelada	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	242.50	0.40	60.00	0.10	55.00	0.00	1.00	0.00	G	[{"gramos": 15, "nombre": "cucharada"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.450401+00	2026-12-07 18:05:16.450401+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae71260124	Tomate frito	tomate frito	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	82.00	1.50	10.00	4.00	7.00	0.50	1.50	1.30	G	[{"gramos": 15, "nombre": "cucharada"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.454138+00	2026-12-07 18:05:16.454138+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae71290125	Kétchup	ketchup	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	105.70	1.20	25.00	0.10	22.00	0.00	0.30	2.50	G	[{"gramos": 15, "nombre": "cucharada"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.457958+00	2026-12-07 18:05:16.457958+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae712e0126	Mostaza	mostaza	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	72.00	5.00	4.00	4.00	3.00	0.30	3.00	5.00	G	[{"gramos": 5, "nombre": "cucharadita"}]	{MOSTAZA}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.46213+00	2026-12-07 18:05:16.46213+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae71310127	Salsa de soja	salsa de soja	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	52.90	8.00	5.00	0.10	1.50	0.00	0.80	14.50	ML	[{"gramos": 15, "nombre": "cucharada"}]	{SOJA,GLUTEN}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.46589+00	2026-12-07 18:05:16.46589+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae71350128	Vinagre de vino	vinagre de vino	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	2.40	0.00	0.60	0.00	0.40	0.00	\N	0.00	ML	[{"gramos": 15, "nombre": "cucharada"}]	{SULFITOS}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.469457+00	2026-12-07 18:05:16.469457+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae71390129	Sal	sal	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	0.00	0.00	0.00	0.00	0.00	0.00	\N	99.00	G	[{"gramos": 1, "nombre": "pizca"}, {"gramos": 6, "nombre": "cucharadita"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.473211+00	2026-12-07 18:05:16.473211+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae713c012a	Caldo de pollo envasado	caldo de pollo envasado	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	6.30	0.60	0.30	0.30	0.20	0.10	\N	0.80	ML	[{"gramos": 250, "nombre": "taza"}]	{}	{APIO}	t	f	f	f	f	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.476747+00	2026-12-07 18:05:16.476747+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae7140012b	Caldo de verduras envasado	caldo de verduras envasado	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	6.70	0.20	0.80	0.30	0.50	0.00	0.10	0.80	ML	[{"gramos": 250, "nombre": "taza"}]	{APIO}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.480185+00	2026-12-07 18:05:16.480185+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae7144012c	Guacamole	guacamole	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	144.00	1.50	3.00	14.00	1.00	2.50	4.50	0.90	G	[{"gramos": 30, "nombre": "cucharada"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.484086+00	2026-12-07 18:05:16.484086+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae7148012d	Patatas fritas de bolsa	patatas fritas de bolsa	\N	c0000000-0000-0000-0000-000000000014	\N	FRITO	521.00	6.00	50.00	33.00	0.50	3.00	4.00	1.20	G	[{"gramos": 40, "nombre": "bolsa pequeña"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.488042+00	2026-12-07 18:05:16.488042+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae714b012e	Paella de marisco	paella de marisco	\N	c0000000-0000-0000-0000-000000000014	\N	OTRA	144.00	7.00	20.00	4.00	0.50	0.80	0.70	0.60	G	[{"gramos": 300, "nombre": "plato"}]	{CRUSTACEOS,MOLUSCOS}	{PESCADO}	t	f	f	f	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.491924+00	2026-12-07 18:05:16.491924+00	\N	\N	\N	\N
ac130003-a251-1e38-81a2-51ae7150012f	Levadura nutricional	levadura nutricional	\N	c0000000-0000-0000-0000-000000000014	\N	ENVASADO	316.00	45.00	25.00	4.00	0.00	0.60	20.00	0.10	G	[{"gramos": 5, "nombre": "cucharada"}]	{}	{}	t	f	t	t	t	ADMIN	DEV	PUBLICO	\N	f	t	2026-12-07 18:05:16.496243+00	2026-12-07 18:05:16.496243+00	\N	\N	\N	\N
\.


--
-- Data for Name: alimento_fuente; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.alimento_fuente (id, alimento_id, proveedor, referencia_externa, url, licencia, sincronizado_en, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: alimento_registrado; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.alimento_registrado (id, registro_comida_id, alimento_id, cantidad, unidad, gramos, kcal, proteina, carbohidratos, grasa, origen_ia, confianza_ia, orden, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: analisis_imagen; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.analisis_imagen (id, usuario_id, tipo, imagen_key, miniatura_key, estado, tipo_comida, descripcion_usuario, proveedor, modelo, version_prompt, resultado_bruto, candidatos, correcciones, latencia_ms, coste_estimado, registro_comida_id, alimento_creado_id, error_mensaje, completado_en, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: auditoria; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.auditoria (id, admin_id, accion, entidad, entidad_id, detalle, ip, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: categoria; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.categoria (id, nombre, tipo, padre_id, seccion_compra, orden, creado_en, actualizado_en, codigo_externo) FROM stdin;
c0000000-0000-0000-0000-000000000001	Frutas	ALIMENTO	\N	Frutas y verduras	1	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000002	Verduras y hortalizas	ALIMENTO	\N	Frutas y verduras	2	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000003	Carnes	ALIMENTO	\N	Carnes	3	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000004	Pescados y mariscos	ALIMENTO	\N	Pescados y mariscos	4	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000005	Huevos	ALIMENTO	\N	Huevos	5	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000006	Lácteos y alternativas	ALIMENTO	\N	Lácteos y alternativas	6	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000007	Cereales y derivados	ALIMENTO	\N	Despensa	7	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000008	Legumbres	ALIMENTO	\N	Despensa	8	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000009	Frutos secos	ALIMENTO	\N	Despensa	9	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000010	Aceites y grasas	ALIMENTO	\N	Despensa	10	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000011	Bebidas	ALIMENTO	\N	Bebidas	11	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000012	Congelados	ALIMENTO	\N	Congelados	12	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000013	Suplementos y preparados	ALIMENTO	\N	Suplementos y preparados	13	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0000-000000000014	Otros	ALIMENTO	\N	Otros	14	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0001-000000000001	Desayunos	RECETA	\N	\N	1	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Breakfast
c0000000-0000-0000-0001-000000000002	Platos principales	RECETA	\N	\N	2	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0001-000000000003	Cenas ligeras	RECETA	\N	\N	3	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0001-000000000004	Snacks	RECETA	\N	\N	4	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0001-000000000005	Pre-entreno	RECETA	\N	\N	5	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0001-000000000006	Post-entreno	RECETA	\N	\N	6	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	\N
c0000000-0000-0000-0001-000000000007	Pollo	RECETA	\N	\N	7	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Chicken
c0000000-0000-0000-0001-000000000008	Ternera	RECETA	\N	\N	8	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Beef
c0000000-0000-0000-0001-000000000009	Pescado y marisco	RECETA	\N	\N	9	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Seafood
c0000000-0000-0000-0001-000000000010	Vegetariana	RECETA	\N	\N	10	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Vegetarian
c0000000-0000-0000-0001-000000000011	Vegana	RECETA	\N	\N	11	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Vegan
c0000000-0000-0000-0001-000000000012	Pasta	RECETA	\N	\N	12	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Pasta
c0000000-0000-0000-0001-000000000013	Entrantes	RECETA	\N	\N	13	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Starter
c0000000-0000-0000-0001-000000000014	Acompañamientos	RECETA	\N	\N	14	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Side
c0000000-0000-0000-0001-000000000015	Postres	RECETA	\N	\N	15	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Dessert
c0000000-0000-0000-0001-000000000016	Cordero	RECETA	\N	\N	16	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Lamb
c0000000-0000-0000-0001-000000000017	Cerdo	RECETA	\N	\N	17	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Pork
c0000000-0000-0000-0001-000000000018	Cabra	RECETA	\N	\N	18	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Goat
c0000000-0000-0000-0001-000000000019	Otras	RECETA	\N	\N	19	2026-12-07 18:04:51.259246+00	2026-12-07 18:04:51.259246+00	Miscellaneous
\.


--
-- Data for Name: comida_planificada; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.comida_planificada (id, menu_semanal_id, fecha, tipo_comida, receta_id, raciones, bloqueada, consumida, registro_comida_id, orden, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: conversacion_ia; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.conversacion_ia (id, usuario_id, titulo, archivada, ultimo_mensaje_en, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: entrenamiento; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.entrenamiento (id, usuario_id, tipo_actividad_codigo, fecha_hora, duracion_min, intensidad, rpe, estado, kcal_estimadas, distancia_km, notas, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	1	usuarios y tokens	SQL	V1__usuarios_y_tokens.sql	905540635	flyway	2026-12-07 18:04:48.78679	117	t
2	2	refresh token persistente	SQL	V2__refresh_token_persistente.sql	1452608879	flyway	2026-12-07 18:04:49.027505	6	t
3	3	perfil y preferencias	SQL	V3__perfil_y_preferencias.sql	1025354355	flyway	2026-12-07 18:04:49.114813	57	t
4	4	catalogo alimentos	SQL	V4__catalogo_alimentos.sql	-1297756872	flyway	2026-12-07 18:04:49.283347	115	t
5	5	comidas	SQL	V5__comidas.sql	-1623643090	flyway	2026-12-07 18:04:49.525925	58	t
6	6	actividad y objetivos	SQL	V6__actividad_y_objetivos.sql	1061258262	flyway	2026-12-07 18:04:49.622866	75	t
7	7	registro peso	SQL	V7__registro_peso.sql	-1073537840	flyway	2026-12-07 18:04:49.767969	17	t
8	8	uso ia	SQL	V8__uso_ia.sql	1637426177	flyway	2026-12-07 18:04:49.81351	24	t
9	9	analisis imagen	SQL	V9__analisis_imagen.sql	1477393359	flyway	2026-12-07 18:04:49.905262	66	t
10	10	auditoria	SQL	V10__auditoria.sql	1010922792	flyway	2026-12-07 18:04:50.04399	34	t
11	11	fuentes externas	SQL	V11__fuentes_externas.sql	843281461	flyway	2026-12-07 18:04:50.14267	32	t
12	12	recetas	SQL	V12__recetas.sql	-1083789025	flyway	2026-12-07 18:04:50.19309	106	t
13	13	mapeo ingredientes	SQL	V13__mapeo_ingredientes.sql	1063780117	flyway	2026-12-07 18:04:50.370022	34	t
14	14	menus	SQL	V14__menus.sql	407059186	flyway	2026-12-07 18:04:50.424057	71	t
15	15	sugerencia ia	SQL	V15__sugerencia_ia.sql	-2023301826	flyway	2026-12-07 18:04:50.567835	73	t
16	16	lista compra	SQL	V16__lista_compra.sql	761541398	flyway	2026-12-07 18:04:50.665689	72	t
17	17	insights	SQL	V17__insights.sql	-299742684	flyway	2026-12-07 18:04:50.803454	32	t
18	18	asistente	SQL	V18__asistente.sql	-664281636	flyway	2026-12-07 18:04:50.858978	56	t
19	19	tipos comida perfil	SQL	V19__tipos_comida_perfil.sql	-215147957	flyway	2026-12-07 18:04:50.981897	13	t
20	20	preferencias ampliadas	SQL	V20__preferencias_ampliadas.sql	2100954343	flyway	2026-12-07 18:04:51.059636	10	t
21	21	receta imagen credito	SQL	V21__receta_imagen_credito.sql	-1147544823	flyway	2026-12-07 18:04:51.09946	6	t
22	22	publicar recetas themealdb calculadas	SQL	V22__publicar_recetas_themealdb_calculadas.sql	-1885936868	flyway	2026-12-07 18:04:51.12881	5	t
23	23	foto perfil	SQL	V23__foto_perfil.sql	-46715256	flyway	2026-12-07 18:04:51.147939	25	t
24	\N	categorias	SQL	R__categorias.sql	-98809229	flyway	2026-12-07 18:04:51.211583	7	t
25	\N	tipos actividad	SQL	R__tipos_actividad.sql	1067520731	flyway	2026-12-07 18:04:51.274535	5	t
\.


--
-- Data for Name: insight; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.insight (id, usuario_id, tipo, severidad, titulo, texto, datos, periodo_desde, periodo_hasta, vigente, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: lista_compra; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.lista_compra (id, usuario_id, menu_semanal_id, nombre, fecha_desde, fecha_hasta, estado, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: mapeo_ingrediente; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.mapeo_ingrediente (id, nombre_normalizado, alimento_id, metodo, confianza, revisado, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: mensaje_ia; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.mensaje_ia (id, conversacion_id, rol, contenido, herramientas_usadas, tokens_entrada, tokens_salida, valoracion, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: menu_semanal; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.menu_semanal (id, usuario_id, nombre, tipo, fecha_inicio, fecha_fin, favorito, estado, generado_automaticamente, explicacion, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: objetivo_diario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.objetivo_diario (id, usuario_id, fecha, kcal_base, proteina_g, carbohidratos_g, grasa_g, kcal_entreno, kcal_total, carbohidratos_total_g, origen, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: perfil_deportivo; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.perfil_deportivo (id, usuario_id, fecha_nacimiento, sexo, altura_cm, peso_actual_kg, porcentaje_grasa, objetivo, fecha_competicion, deporte_principal, nivel_actividad, dias_entrenamiento_semana, duracion_media_min, comidas_por_dia, tiempo_max_cocina_min, objetivo_kcal, objetivo_proteina_g, objetivo_carbohidratos_g, objetivo_grasa_g, objetivos_manuales, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: perfil_deportivo_tipo_comida; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.perfil_deportivo_tipo_comida (perfil_id, tipo_comida) FROM stdin;
\.


--
-- Data for Name: preferencia_alimentaria; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.preferencia_alimentaria (id, usuario_id, tipo, alergeno, intolerancia, dieta, alimento_id, categoria_id, severidad, creado_en, actualizado_en, detalle) FROM stdin;
\.


--
-- Data for Name: producto_compra; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.producto_compra (id, lista_compra_id, alimento_id, nombre_libre, cantidad, unidad, seccion, comprado, manual, desglose, orden, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: receta; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.receta (id, origen, referencia_externa, nombre, nombre_normalizado, descripcion, idioma, categoria_id, categoria_externa, area, imagen_url, raciones, raciones_supuestas, tiempo_preparacion_min, dificultad, franjas_aptas, pasos, etiquetas, kcal_racion, proteina_racion, carbohidratos_racion, grasa_racion, estado_nutricional, completitud_pct, alergenos_contiene, alergenos_trazas, contiene_lactosa, apto_vegano, apto_vegetariano, apto_pescetariano, alergenos_verificados, visibilidad, propietario_id, publicada, sincronizado_en, creado_en, actualizado_en, imagen_autor, imagen_autor_url, imagen_fuente, imagen_fuente_url, imagen_buscada) FROM stdin;
ac130003-a251-1e38-81a2-51ae71da0130	PROPIA	\N	Gachas de avena con plátano y crema de cacahuete	gachas de avena con platano y crema de cacahuete	Desayuno rico en hidratos para antes de entrenar.	es	c0000000-0000-0000-0001-000000000001	\N	\N	\N	1	f	10	FACIL	{DESAYUNO,PRE_ENTRENO}	[{"orden": 1, "texto": "Calienta la leche con la avena a fuego medio removiendo 5 minutos."}, {"orden": 2, "texto": "Sirve con el plátano en rodajas y la crema de cacahuete por encima."}]	{pre-entreno,alta-energia}	522.4	21.3	73.2	16.1	COMPLETO	100	{GLUTEN,CACAHUETES,LACTEOS}	{FRUTOS_DE_CASCARA}	t	f	t	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:16.634642+00	2026-12-07 18:05:17.427096+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae72480135	PROPIA	\N	Tostadas integrales con aguacate y huevo	tostadas integrales con aguacate y huevo	Tostadas con grasas saludables y proteína.	es	c0000000-0000-0000-0001-000000000001	\N	\N	\N	1	f	10	FACIL	{DESAYUNO}	[{"orden": 1, "texto": "Tuesta el pan."}, {"orden": 2, "texto": "Aplasta el aguacate con unas gotas de aceite y repártelo."}, {"orden": 3, "texto": "Coloca el huevo a la plancha encima."}]	{alta-proteina}	379.4	15.2	26.4	23.7	COMPLETO	100	{GLUTEN,HUEVOS}	{SESAMO}	f	f	t	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:16.744315+00	2026-12-07 18:05:17.483353+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae7269013a	PROPIA	\N	Tortitas de avena y claras	tortitas de avena y claras	Tortitas esponjosas con mucha proteína.	es	c0000000-0000-0000-0001-000000000001	\N	\N	\N	1	f	15	FACIL	{DESAYUNO,MERIENDA}	[{"orden": 1, "texto": "Tritura la harina, las claras y el plátano."}, {"orden": 2, "texto": "Cuaja pequeñas tortitas en una sartén antiadherente."}, {"orden": 3, "texto": "Sirve con la miel."}]	{alta-proteina}	320.0	20.3	50.8	3.9	COMPLETO	100	{GLUTEN,HUEVOS}	{}	f	f	t	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:16.777756+00	2026-12-07 18:05:17.551291+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae7287013f	PROPIA	\N	Yogur griego con frutos rojos y granola	yogur griego con frutos rojos y granola	Bol rápido de lácteo, fruta y cereal.	es	c0000000-0000-0000-0001-000000000001	\N	\N	\N	1	f	5	FACIL	{DESAYUNO,MERIENDA,POST_ENTRENO}	[{"orden": 1, "texto": "Pon el yogur en un bol."}, {"orden": 2, "texto": "Añade los frutos rojos descongelados y la granola."}]	{recuperacion}	337.2	8.8	30.2	20.1	COMPLETO	100	{GLUTEN,LACTEOS,FRUTOS_DE_CASCARA}	{}	t	f	t	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:16.80747+00	2026-12-07 18:05:17.580395+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae72a90143	PROPIA	\N	Batido de recuperación de plátano y proteína	batido de recuperacion de platano y proteina	Batido para después del entrenamiento: hidratos y proteína.	es	c0000000-0000-0000-0001-000000000006	\N	\N	\N	1	f	5	FACIL	{POST_ENTRENO}	[{"orden": 1, "texto": "Tritura todos los ingredientes hasta que quede homogéneo."}]	{post-entreno,alta-proteina}	466.7	38.5	57.8	9.1	COMPLETO	100	{GLUTEN,LACTEOS}	{SOJA}	t	f	t	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:16.841178+00	2026-12-07 18:05:17.605512+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae72cb0148	PROPIA	\N	Pollo a la plancha con arroz y brócoli	pollo a la plancha con arroz y brocoli	El clásico plato de deportista.	es	c0000000-0000-0000-0001-000000000007	\N	\N	\N	1	f	25	FACIL	{COMIDA,CENA,POST_ENTRENO}	[{"orden": 1, "texto": "Cuece el arroz y el brócoli."}, {"orden": 2, "texto": "Haz la pechuga a la plancha."}, {"orden": 3, "texto": "Sirve todo con el aceite en crudo."}]	{alta-proteina,post-entreno}	596.6	55.0	57.0	16.5	COMPLETO	100	{}	{}	f	f	f	f	t	PUBLICO	\N	t	\N	2026-12-07 18:05:16.875079+00	2026-12-07 18:05:17.629364+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae72fc014d	PROPIA	\N	Ensalada de quinoa, garbanzos y verduras	ensalada de quinoa, garbanzos y verduras	Ensalada completa de legumbre y pseudocereal.	es	c0000000-0000-0000-0001-000000000011	\N	\N	\N	2	f	20	FACIL	{COMIDA,CENA}	[{"orden": 1, "texto": "Pica las verduras."}, {"orden": 2, "texto": "Mezcla con la quinoa y los garbanzos."}, {"orden": 3, "texto": "Aliña con el aceite."}]	{vegana,fibra}	368.5	14.7	44.1	14.8	COMPLETO	100	{}	{}	f	t	t	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:16.924275+00	2026-12-07 18:05:17.652035+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae731b0154	PROPIA	\N	Salmón al horno con patata y espárragos	salmon al horno con patata y esparragos	Pescado azul con hidratos de patata.	es	c0000000-0000-0000-0001-000000000009	\N	\N	\N	2	f	30	MEDIA	{COMIDA,CENA}	[{"orden": 1, "texto": "Hornea las patatas en rodajas 15 minutos a 200 grados."}, {"orden": 2, "texto": "Añade el salmón y hornea 12 minutos más."}, {"orden": 3, "texto": "Sirve con los espárragos a la plancha."}]	{omega-3}	556.1	37.4	40.0	27.4	COMPLETO	100	{PESCADO}	{}	f	f	f	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:16.955329+00	2026-12-07 18:05:17.674223+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae733e0159	PROPIA	\N	Espaguetis con atún y tomate	espaguetis con atun y tomate	Pasta rápida para cargar hidratos.	es	c0000000-0000-0000-0001-000000000012	\N	\N	\N	2	f	20	FACIL	{COMIDA,PRE_ENTRENO}	[{"orden": 1, "texto": "Sofríe la cebolla con el aceite."}, {"orden": 2, "texto": "Añade el tomate y cocina 10 minutos."}, {"orden": 3, "texto": "Incorpora el atún y mezcla con la pasta."}]	{pre-entreno,alta-energia}	469.7	32.5	67.3	7.8	COMPLETO	100	{GLUTEN,PESCADO}	{HUEVOS}	f	f	f	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:16.990731+00	2026-12-07 18:05:17.694772+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae735e015f	PROPIA	\N	Lentejas estofadas con verduras	lentejas estofadas con verduras	Legumbre tradicional sin carne.	es	c0000000-0000-0000-0001-000000000011	\N	\N	\N	4	f	40	MEDIA	{COMIDA}	[{"orden": 1, "texto": "Sofríe la cebolla y el pimiento."}, {"orden": 2, "texto": "Añade la zanahoria, la patata y las lentejas con agua."}, {"orden": 3, "texto": "Cuece 25 minutos a fuego lento."}]	{vegana,fibra,hierro}	335.7	20.2	50.2	6.0	COMPLETO	100	{}	{}	f	t	t	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:17.022757+00	2026-12-07 18:05:17.716726+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae73810166	PROPIA	\N	Tortilla de claras con espinacas	tortilla de claras con espinacas	Cena ligera y proteica.	es	c0000000-0000-0000-0001-000000000003	\N	\N	\N	1	f	10	FACIL	{CENA}	[{"orden": 1, "texto": "Saltea las espinacas."}, {"orden": 2, "texto": "Añade las claras batidas y cuaja a fuego suave."}, {"orden": 3, "texto": "Sirve con el queso batido."}]	{alta-proteina,ligera}	116.1	23.4	4.1	0.7	COMPLETO	100	{HUEVOS,LACTEOS}	{}	t	f	t	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:17.057339+00	2026-12-07 18:05:17.735578+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae739f016a	PROPIA	\N	Merluza al vapor con verduras	merluza al vapor con verduras	Pescado blanco con verdura al vapor.	es	c0000000-0000-0000-0001-000000000003	\N	\N	\N	1	f	20	FACIL	{CENA}	[{"orden": 1, "texto": "Cuece la merluza y la zanahoria al vapor."}, {"orden": 2, "texto": "Haz el calabacín a la plancha."}, {"orden": 3, "texto": "Aliña con el aceite."}]	{ligera,alta-proteina}	318.5	37.0	10.3	14.4	COMPLETO	100	{PESCADO}	{}	f	f	f	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:17.087606+00	2026-12-07 18:05:17.755404+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae73c0016f	PROPIA	\N	Hamburguesa de ternera con boniato asado	hamburguesa de ternera con boniato asado	Carne roja magra con hidratos de boniato.	es	c0000000-0000-0000-0001-000000000008	\N	\N	\N	1	f	30	FACIL	{COMIDA,POST_ENTRENO}	[{"orden": 1, "texto": "Asa el boniato 30 minutos a 200 grados."}, {"orden": 2, "texto": "Haz la hamburguesa a la plancha."}, {"orden": 3, "texto": "Sirve con la ensalada."}]	{alta-proteina,post-entreno}	529.9	41.4	39.0	23.2	COMPLETO	100	{}	{}	f	f	f	f	t	PUBLICO	\N	t	\N	2026-12-07 18:05:17.120826+00	2026-12-07 18:05:17.773294+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae73db0174	PROPIA	\N	Lomo de cerdo con pimientos asados	lomo de cerdo con pimientos asados	Carne magra de cerdo con verdura asada.	es	c0000000-0000-0000-0001-000000000017	\N	\N	\N	1	f	20	FACIL	{COMIDA,CENA}	[{"orden": 1, "texto": "Haz el lomo a la plancha."}, {"orden": 2, "texto": "Sirve con los pimientos asados y el pan."}]	{alta-proteina}	404.6	49.2	24.7	12.2	COMPLETO	100	{GLUTEN}	{SESAMO}	f	f	f	f	t	PUBLICO	\N	t	\N	2026-12-07 18:05:17.148026+00	2026-12-07 18:05:17.793609+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae73fa0178	PROPIA	\N	Tofu salteado con arroz integral	tofu salteado con arroz integral	Salteado vegetal con proteína de soja.	es	c0000000-0000-0000-0001-000000000011	\N	\N	\N	1	f	20	MEDIA	{COMIDA,CENA}	[{"orden": 1, "texto": "Dora el tofu en dados con el aceite."}, {"orden": 2, "texto": "Añade el brócoli y la salsa de soja."}, {"orden": 3, "texto": "Sirve sobre el arroz."}]	{vegana,alta-proteina}	511.0	27.0	48.4	23.3	COMPLETO	100	{GLUTEN,SOJA}	{}	f	t	t	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:17.178562+00	2026-12-07 18:05:17.813809+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae7416017e	PROPIA	\N	Hummus con crudités	hummus con crudites	Tentempié de legumbre y verdura cruda.	es	c0000000-0000-0000-0001-000000000004	\N	\N	\N	1	f	5	FACIL	{MERIENDA,MEDIA_MANANA}	[{"orden": 1, "texto": "Corta las verduras en bastones."}, {"orden": 2, "texto": "Sirve con el hummus."}]	{vegana,snack}	187.3	6.4	16.6	10.6	COMPLETO	100	{SESAMO}	{}	f	t	t	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:17.206902+00	2026-12-07 18:05:17.832948+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae74330183	PROPIA	\N	Tortitas de arroz con pavo y queso fresco	tortitas de arroz con pavo y queso fresco	Snack rápido y ligero.	es	c0000000-0000-0000-0001-000000000004	\N	\N	\N	1	f	5	FACIL	{MERIENDA,MEDIA_MANANA}	[{"orden": 1, "texto": "Monta el pavo y el queso sobre las tortitas."}]	{snack,alta-proteina}	257.1	19.2	26.4	8.3	COMPLETO	100	{LACTEOS}	{}	t	f	f	f	t	PUBLICO	\N	t	\N	2026-12-07 18:05:17.236039+00	2026-12-07 18:05:17.850369+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae744b0187	PROPIA	\N	Tostada de miel y plátano antes de entrenar	tostada de miel y platano antes de entrenar	Hidratos de absorción rápida entre 30 y 60 minutos antes del entrenamiento.	es	c0000000-0000-0000-0001-000000000005	\N	\N	\N	1	f	5	FACIL	{PRE_ENTRENO,MEDIA_MANANA}	[{"orden": 1, "texto": "Tuesta el pan."}, {"orden": 2, "texto": "Unta la miel y añade el plátano en rodajas."}]	{pre-entreno,alta-energia}	305.9	6.9	66.6	1.3	COMPLETO	100	{GLUTEN}	{}	f	f	t	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:17.259051+00	2026-12-07 18:05:17.870423+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae7462018b	PROPIA	\N	Skyr con nueces y miel	skyr con nueces y miel	Postre lácteo con proteína.	es	c0000000-0000-0000-0001-000000000015	\N	\N	\N	1	f	5	FACIL	{MERIENDA,CENA}	[{"orden": 1, "texto": "Sirve el skyr con las nueces troceadas y la miel."}]	{alta-proteina}	219.9	17.3	15.1	10.1	COMPLETO	100	{LACTEOS,FRUTOS_DE_CASCARA}	{}	t	f	t	t	t	PUBLICO	\N	t	\N	2026-12-07 18:05:17.282294+00	2026-12-07 18:05:17.888842+00	\N	\N	\N	\N	f
ac130003-a251-1e38-81a2-51ae747f018f	PROPIA	\N	Chuletas de cordero con cuscús y verduras	chuletas de cordero con cuscus y verduras	Cordero a la plancha con cuscús.	es	c0000000-0000-0000-0001-000000000016	\N	\N	\N	2	f	25	MEDIA	{COMIDA}	[{"orden": 1, "texto": "Hidrata el cuscús con agua caliente."}, {"orden": 2, "texto": "Saltea el calabacín y la cebolla."}, {"orden": 3, "texto": "Haz las chuletas a la plancha y sirve todo junto."}]	{alta-proteina}	674.8	44.8	37.9	38.2	COMPLETO	100	{GLUTEN}	{}	f	f	f	f	t	PUBLICO	\N	t	\N	2026-12-07 18:05:17.311195+00	2026-12-07 18:05:17.906138+00	\N	\N	\N	\N	f
\.


--
-- Data for Name: receta_favorita; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.receta_favorita (usuario_id, receta_id, creado_en) FROM stdin;
\.


--
-- Data for Name: receta_ingrediente; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.receta_ingrediente (id, receta_id, alimento_id, nombre_original, medida_original, cantidad_gramos, estado_conversion, orden, creado_en, actualizado_en) FROM stdin;
ac130003-a251-1e38-81a2-51ae720c0131	ac130003-a251-1e38-81a2-51ae71da0130	ac130003-a251-1e38-81a2-51ae6f7000b4	Copos de avena	60 g	60.0	EXACTA	1	2026-12-07 18:05:16.684398+00	2026-12-07 18:05:16.684398+00
ac130003-a251-1e38-81a2-51ae720d0132	ac130003-a251-1e38-81a2-51ae71da0130	ac130003-a251-1e38-81a2-51ae6eb40087	Leche semidesnatada	1 vaso	250.0	EXACTA	2	2026-12-07 18:05:16.685075+00	2026-12-07 18:05:16.685075+00
ac130003-a251-1e38-81a2-51ae720d0133	ac130003-a251-1e38-81a2-51ae71da0130	ac130003-a251-1e38-81a2-51ae69ea0000	Plátano	1 unidad mediana	120.0	EXACTA	3	2026-12-07 18:05:16.685748+00	2026-12-07 18:05:16.685748+00
ac130003-a251-1e38-81a2-51ae720d0134	ac130003-a251-1e38-81a2-51ae71da0130	ac130003-a251-1e38-81a2-51ae702900e3	Crema de cacahuete	1 cucharada	15.0	EXACTA	4	2026-12-07 18:05:16.685927+00	2026-12-07 18:05:16.685927+00
ac130003-a251-1e38-81a2-51ae72490136	ac130003-a251-1e38-81a2-51ae72480135	ac130003-a251-1e38-81a2-51ae6f7c00b7	Pan integral	2 rebanadas	60.0	EXACTA	1	2026-12-07 18:05:16.745645+00	2026-12-07 18:05:16.745645+00
ac130003-a251-1e38-81a2-51ae72490137	ac130003-a251-1e38-81a2-51ae72480135	ac130003-a251-1e38-81a2-51ae6bb1000e	Aguacate	media unidad	70.0	EXACTA	2	2026-12-07 18:05:16.745814+00	2026-12-07 18:05:16.745814+00
ac130003-a251-1e38-81a2-51ae72490138	ac130003-a251-1e38-81a2-51ae72480135	ac130003-a251-1e38-81a2-51ae6e89007e	Huevo a la plancha	1 unidad	60.0	EXACTA	3	2026-12-07 18:05:16.745922+00	2026-12-07 18:05:16.745922+00
ac130003-a251-1e38-81a2-51ae724a0139	ac130003-a251-1e38-81a2-51ae72480135	ac130003-a251-1e38-81a2-51ae705000ed	Aceite de oliva virgen extra	1 cucharadita	5.0	EXACTA	4	2026-12-07 18:05:16.746037+00	2026-12-07 18:05:16.746037+00
ac130003-a251-1e38-81a2-51ae726a013b	ac130003-a251-1e38-81a2-51ae7269013a	ac130003-a251-1e38-81a2-51ae6fb700c6	Harina de avena	50 g	50.0	EXACTA	1	2026-12-07 18:05:16.778846+00	2026-12-07 18:05:16.778846+00
ac130003-a251-1e38-81a2-51ae726b013c	ac130003-a251-1e38-81a2-51ae7269013a	ac130003-a251-1e38-81a2-51ae6e970080	Clara de huevo	4 claras	120.0	EXACTA	2	2026-12-07 18:05:16.779019+00	2026-12-07 18:05:16.779019+00
ac130003-a251-1e38-81a2-51ae726b013d	ac130003-a251-1e38-81a2-51ae7269013a	ac130003-a251-1e38-81a2-51ae69ea0000	Plátano	media unidad	60.0	EXACTA	3	2026-12-07 18:05:16.779111+00	2026-12-07 18:05:16.779111+00
ac130003-a251-1e38-81a2-51ae726b013e	ac130003-a251-1e38-81a2-51ae7269013a	ac130003-a251-1e38-81a2-51ae710f011e	Miel	1 cucharadita	10.0	EXACTA	4	2026-12-07 18:05:16.779189+00	2026-12-07 18:05:16.779189+00
ac130003-a251-1e38-81a2-51ae72880140	ac130003-a251-1e38-81a2-51ae7287013f	ac130003-a251-1e38-81a2-51ae6ed9008f	Yogur griego	1 envase	150.0	EXACTA	1	2026-12-07 18:05:16.808368+00	2026-12-07 18:05:16.808368+00
ac130003-a251-1e38-81a2-51ae72880141	ac130003-a251-1e38-81a2-51ae7287013f	ac130003-a251-1e38-81a2-51ae70c2010a	Frutos rojos congelados	1 puñado	80.0	EXACTA	2	2026-12-07 18:05:16.808636+00	2026-12-07 18:05:16.808636+00
ac130003-a251-1e38-81a2-51ae72880142	ac130003-a251-1e38-81a2-51ae7287013f	ac130003-a251-1e38-81a2-51ae6faf00c4	Granola	3 cucharadas	30.0	EXACTA	3	2026-12-07 18:05:16.808795+00	2026-12-07 18:05:16.808795+00
ac130003-a251-1e38-81a2-51ae72aa0144	ac130003-a251-1e38-81a2-51ae72a90143	ac130003-a251-1e38-81a2-51ae6eb40087	Leche semidesnatada	1 vaso grande	300.0	EXACTA	1	2026-12-07 18:05:16.842146+00	2026-12-07 18:05:16.842146+00
ac130003-a251-1e38-81a2-51ae72aa0145	ac130003-a251-1e38-81a2-51ae72a90143	ac130003-a251-1e38-81a2-51ae70e10112	Proteína de suero en polvo	1 cacito	30.0	EXACTA	2	2026-12-07 18:05:16.842283+00	2026-12-07 18:05:16.842283+00
ac130003-a251-1e38-81a2-51ae72aa0146	ac130003-a251-1e38-81a2-51ae72a90143	ac130003-a251-1e38-81a2-51ae69ea0000	Plátano	1 unidad mediana	120.0	EXACTA	3	2026-12-07 18:05:16.842341+00	2026-12-07 18:05:16.842341+00
ac130003-a251-1e38-81a2-51ae72aa0147	ac130003-a251-1e38-81a2-51ae72a90143	ac130003-a251-1e38-81a2-51ae6f7000b4	Copos de avena	30 g	30.0	EXACTA	4	2026-12-07 18:05:16.842399+00	2026-12-07 18:05:16.842399+00
ac130003-a251-1e38-81a2-51ae72cb0149	ac130003-a251-1e38-81a2-51ae72cb0148	ac130003-a251-1e38-81a2-51ae6d360046	Pechuga de pollo a la plancha	1 filete	150.0	EXACTA	1	2026-12-07 18:05:16.875854+00	2026-12-07 18:05:16.875854+00
ac130003-a251-1e38-81a2-51ae72cb014a	ac130003-a251-1e38-81a2-51ae72cb0148	ac130003-a251-1e38-81a2-51ae6f4100a8	Arroz blanco cocido	1 taza	180.0	EXACTA	2	2026-12-07 18:05:16.876018+00	2026-12-07 18:05:16.876018+00
ac130003-a251-1e38-81a2-51ae72cc014b	ac130003-a251-1e38-81a2-51ae72cb0148	ac130003-a251-1e38-81a2-51ae6c3d0021	Brócoli cocido	1 plato pequeño	150.0	EXACTA	3	2026-12-07 18:05:16.876166+00	2026-12-07 18:05:16.876166+00
ac130003-a251-1e38-81a2-51ae72cc014c	ac130003-a251-1e38-81a2-51ae72cb0148	ac130003-a251-1e38-81a2-51ae705000ed	Aceite de oliva virgen extra	1 cucharada	10.0	EXACTA	4	2026-12-07 18:05:16.876288+00	2026-12-07 18:05:16.876288+00
ac130003-a251-1e38-81a2-51ae72fd014e	ac130003-a251-1e38-81a2-51ae72fc014d	ac130003-a251-1e38-81a2-51ae6f6c00b3	Quinoa cocida	1 taza	200.0	EXACTA	1	2026-12-07 18:05:16.925385+00	2026-12-07 18:05:16.925385+00
ac130003-a251-1e38-81a2-51ae72fd014f	ac130003-a251-1e38-81a2-51ae72fc014d	ac130003-a251-1e38-81a2-51ae6fdc00cf	Garbanzos cocidos	1 bote pequeño escurrido	200.0	EXACTA	2	2026-12-07 18:05:16.925525+00	2026-12-07 18:05:16.925525+00
ac130003-a251-1e38-81a2-51ae72fd0150	ac130003-a251-1e38-81a2-51ae72fc014d	ac130003-a251-1e38-81a2-51ae6c13001c	Tomate	1 unidad	150.0	EXACTA	3	2026-12-07 18:05:16.925599+00	2026-12-07 18:05:16.925599+00
ac130003-a251-1e38-81a2-51ae72fd0151	ac130003-a251-1e38-81a2-51ae72fc014d	ac130003-a251-1e38-81a2-51ae6c8a002c	Pepino	medio pepino	100.0	EXACTA	4	2026-12-07 18:05:16.925664+00	2026-12-07 18:05:16.925664+00
ac130003-a251-1e38-81a2-51ae72fd0152	ac130003-a251-1e38-81a2-51ae72fc014d	ac130003-a251-1e38-81a2-51ae6c5a0025	Pimiento rojo	medio pimiento	80.0	EXACTA	5	2026-12-07 18:05:16.925728+00	2026-12-07 18:05:16.925728+00
ac130003-a251-1e38-81a2-51ae72fd0153	ac130003-a251-1e38-81a2-51ae72fc014d	ac130003-a251-1e38-81a2-51ae705000ed	Aceite de oliva virgen extra	2 cucharadas	20.0	EXACTA	6	2026-12-07 18:05:16.92579+00	2026-12-07 18:05:16.92579+00
ac130003-a251-1e38-81a2-51ae731b0155	ac130003-a251-1e38-81a2-51ae731b0154	ac130003-a251-1e38-81a2-51ae6dc5005d	Salmón crudo	2 lomos	300.0	EXACTA	1	2026-12-07 18:05:16.955947+00	2026-12-07 18:05:16.955947+00
ac130003-a251-1e38-81a2-51ae731c0156	ac130003-a251-1e38-81a2-51ae731b0154	ac130003-a251-1e38-81a2-51ae6cd00037	Patata al horno	2 patatas medianas	400.0	EXACTA	2	2026-12-07 18:05:16.956026+00	2026-12-07 18:05:16.956026+00
ac130003-a251-1e38-81a2-51ae731c0157	ac130003-a251-1e38-81a2-51ae731b0154	ac130003-a251-1e38-81a2-51ae6caa0031	Espárragos verdes a la plancha	1 manojo	200.0	EXACTA	3	2026-12-07 18:05:16.956071+00	2026-12-07 18:05:16.956071+00
ac130003-a251-1e38-81a2-51ae731c0158	ac130003-a251-1e38-81a2-51ae731b0154	ac130003-a251-1e38-81a2-51ae705000ed	Aceite de oliva virgen extra	1 cucharada	15.0	EXACTA	4	2026-12-07 18:05:16.956112+00	2026-12-07 18:05:16.956112+00
ac130003-a251-1e38-81a2-51ae733f015a	ac130003-a251-1e38-81a2-51ae733e0159	ac130003-a251-1e38-81a2-51ae6f5d00af	Espaguetis cocidos	2 platos	400.0	EXACTA	1	2026-12-07 18:05:16.991395+00	2026-12-07 18:05:16.991395+00
ac130003-a251-1e38-81a2-51ae733f015b	ac130003-a251-1e38-81a2-51ae733e0159	ac130003-a251-1e38-81a2-51ae6e060066	Atún en conserva al natural	2 latas	160.0	EXACTA	2	2026-12-07 18:05:16.991527+00	2026-12-07 18:05:16.991527+00
ac130003-a251-1e38-81a2-51ae733f015c	ac130003-a251-1e38-81a2-51ae733e0159	ac130003-a251-1e38-81a2-51ae6d130041	Tomate triturado en conserva	medio bote	200.0	EXACTA	3	2026-12-07 18:05:16.991584+00	2026-12-07 18:05:16.991584+00
ac130003-a251-1e38-81a2-51ae733f015d	ac130003-a251-1e38-81a2-51ae733e0159	ac130003-a251-1e38-81a2-51ae6c530024	Cebolla	media cebolla	60.0	EXACTA	4	2026-12-07 18:05:16.991627+00	2026-12-07 18:05:16.991627+00
ac130003-a251-1e38-81a2-51ae733f015e	ac130003-a251-1e38-81a2-51ae733e0159	ac130003-a251-1e38-81a2-51ae705300ee	Aceite de oliva	1 cucharada	10.0	EXACTA	5	2026-12-07 18:05:16.991668+00	2026-12-07 18:05:16.991668+00
ac130003-a251-1e38-81a2-51ae735f0160	ac130003-a251-1e38-81a2-51ae735e015f	ac130003-a251-1e38-81a2-51ae6fcc00cb	Lentejas cocidas	4 raciones	800.0	EXACTA	1	2026-12-07 18:05:17.023502+00	2026-12-07 18:05:17.023502+00
ac130003-a251-1e38-81a2-51ae735f0161	ac130003-a251-1e38-81a2-51ae735e015f	ac130003-a251-1e38-81a2-51ae6c4d0023	Zanahoria cocida	2 zanahorias	150.0	EXACTA	2	2026-12-07 18:05:17.023599+00	2026-12-07 18:05:17.023599+00
ac130003-a251-1e38-81a2-51ae735f0162	ac130003-a251-1e38-81a2-51ae735e015f	ac130003-a251-1e38-81a2-51ae6cca0036	Patata cocida	2 patatas	300.0	EXACTA	3	2026-12-07 18:05:17.023656+00	2026-12-07 18:05:17.023656+00
ac130003-a251-1e38-81a2-51ae735f0163	ac130003-a251-1e38-81a2-51ae735e015f	ac130003-a251-1e38-81a2-51ae6c530024	Cebolla	1 cebolla	100.0	EXACTA	4	2026-12-07 18:05:17.023702+00	2026-12-07 18:05:17.023702+00
ac130003-a251-1e38-81a2-51ae735f0164	ac130003-a251-1e38-81a2-51ae735e015f	ac130003-a251-1e38-81a2-51ae6c610026	Pimiento verde	1 pimiento	80.0	EXACTA	5	2026-12-07 18:05:17.023744+00	2026-12-07 18:05:17.023744+00
ac130003-a251-1e38-81a2-51ae735f0165	ac130003-a251-1e38-81a2-51ae735e015f	ac130003-a251-1e38-81a2-51ae705000ed	Aceite de oliva virgen extra	2 cucharadas	20.0	EXACTA	6	2026-12-07 18:05:17.023782+00	2026-12-07 18:05:17.023782+00
ac130003-a251-1e38-81a2-51ae73810167	ac130003-a251-1e38-81a2-51ae73810166	ac130003-a251-1e38-81a2-51ae6e970080	Clara de huevo	5 claras	150.0	EXACTA	1	2026-12-07 18:05:17.057982+00	2026-12-07 18:05:17.057982+00
ac130003-a251-1e38-81a2-51ae73820168	ac130003-a251-1e38-81a2-51ae73810166	ac130003-a251-1e38-81a2-51ae6c2c001f	Espinacas cocidas	1 puñado	100.0	EXACTA	2	2026-12-07 18:05:17.058114+00	2026-12-07 18:05:17.058114+00
ac130003-a251-1e38-81a2-51ae73820169	ac130003-a251-1e38-81a2-51ae73810166	ac130003-a251-1e38-81a2-51ae6ef20095	Queso fresco batido 0 %	2 cucharadas	50.0	EXACTA	3	2026-12-07 18:05:17.058194+00	2026-12-07 18:05:17.058194+00
ac130003-a251-1e38-81a2-51ae73a0016b	ac130003-a251-1e38-81a2-51ae739f016a	ac130003-a251-1e38-81a2-51ae6ded0062	Merluza al vapor	1 lomo	180.0	EXACTA	1	2026-12-07 18:05:17.088447+00	2026-12-07 18:05:17.088447+00
ac130003-a251-1e38-81a2-51ae73a0016c	ac130003-a251-1e38-81a2-51ae739f016a	ac130003-a251-1e38-81a2-51ae6c770029	Calabacín a la plancha	medio calabacín	150.0	EXACTA	2	2026-12-07 18:05:17.088727+00	2026-12-07 18:05:17.088727+00
ac130003-a251-1e38-81a2-51ae73a0016d	ac130003-a251-1e38-81a2-51ae739f016a	ac130003-a251-1e38-81a2-51ae6c4d0023	Zanahoria cocida	1 zanahoria	100.0	EXACTA	3	2026-12-07 18:05:17.088805+00	2026-12-07 18:05:17.088805+00
ac130003-a251-1e38-81a2-51ae73a0016e	ac130003-a251-1e38-81a2-51ae739f016a	ac130003-a251-1e38-81a2-51ae705000ed	Aceite de oliva virgen extra	1 cucharada	10.0	EXACTA	4	2026-12-07 18:05:17.08886+00	2026-12-07 18:05:17.08886+00
ac130003-a251-1e38-81a2-51ae73c10170	ac130003-a251-1e38-81a2-51ae73c0016f	ac130003-a251-1e38-81a2-51ae6d740051	Hamburguesa de ternera a la plancha	1 hamburguesa	150.0	EXACTA	1	2026-12-07 18:05:17.121729+00	2026-12-07 18:05:17.121729+00
ac130003-a251-1e38-81a2-51ae73c10171	ac130003-a251-1e38-81a2-51ae73c0016f	ac130003-a251-1e38-81a2-51ae6cdd0039	Boniato asado	1 boniato mediano	200.0	EXACTA	2	2026-12-07 18:05:17.121871+00	2026-12-07 18:05:17.121871+00
ac130003-a251-1e38-81a2-51ae73c10172	ac130003-a251-1e38-81a2-51ae73c0016f	ac130003-a251-1e38-81a2-51ae6c1a001d	Lechuga	unas hojas	50.0	EXACTA	3	2026-12-07 18:05:17.121955+00	2026-12-07 18:05:17.121955+00
ac130003-a251-1e38-81a2-51ae73c20173	ac130003-a251-1e38-81a2-51ae73c0016f	ac130003-a251-1e38-81a2-51ae6c13001c	Tomate	medio tomate	80.0	EXACTA	4	2026-12-07 18:05:17.12213+00	2026-12-07 18:05:17.12213+00
ac130003-a251-1e38-81a2-51ae73dc0175	ac130003-a251-1e38-81a2-51ae73db0174	ac130003-a251-1e38-81a2-51ae6d7a0052	Lomo de cerdo a la plancha	2 filetes	150.0	EXACTA	1	2026-12-07 18:05:17.148997+00	2026-12-07 18:05:17.148997+00
ac130003-a251-1e38-81a2-51ae73dd0176	ac130003-a251-1e38-81a2-51ae73db0174	ac130003-a251-1e38-81a2-51ae6c670027	Pimientos asados	1 ración	150.0	EXACTA	2	2026-12-07 18:05:17.149146+00	2026-12-07 18:05:17.149146+00
ac130003-a251-1e38-81a2-51ae73dd0177	ac130003-a251-1e38-81a2-51ae73db0174	ac130003-a251-1e38-81a2-51ae6f7c00b7	Pan integral	1 rebanada	40.0	EXACTA	3	2026-12-07 18:05:17.149279+00	2026-12-07 18:05:17.149279+00
ac130003-a251-1e38-81a2-51ae73fb0179	ac130003-a251-1e38-81a2-51ae73fa0178	ac130003-a251-1e38-81a2-51ae6fff00d8	Tofu firme	media pastilla	150.0	EXACTA	1	2026-12-07 18:05:17.17946+00	2026-12-07 18:05:17.17946+00
ac130003-a251-1e38-81a2-51ae73fb017a	ac130003-a251-1e38-81a2-51ae73fa0178	ac130003-a251-1e38-81a2-51ae6f4900aa	Arroz integral cocido	1 taza	180.0	EXACTA	2	2026-12-07 18:05:17.179553+00	2026-12-07 18:05:17.179553+00
ac130003-a251-1e38-81a2-51ae73fb017b	ac130003-a251-1e38-81a2-51ae73fa0178	ac130003-a251-1e38-81a2-51ae6c3d0021	Brócoli cocido	1 puñado	100.0	EXACTA	3	2026-12-07 18:05:17.179599+00	2026-12-07 18:05:17.179599+00
ac130003-a251-1e38-81a2-51ae73fb017c	ac130003-a251-1e38-81a2-51ae73fa0178	ac130003-a251-1e38-81a2-51ae71310127	Salsa de soja	1 cucharada	15.0	EXACTA	4	2026-12-07 18:05:17.179645+00	2026-12-07 18:05:17.179645+00
ac130003-a251-1e38-81a2-51ae73fb017d	ac130003-a251-1e38-81a2-51ae73fa0178	ac130003-a251-1e38-81a2-51ae705300ee	Aceite de oliva	1 cucharada	10.0	EXACTA	5	2026-12-07 18:05:17.179712+00	2026-12-07 18:05:17.179712+00
ac130003-a251-1e38-81a2-51ae7417017f	ac130003-a251-1e38-81a2-51ae7416017e	ac130003-a251-1e38-81a2-51ae700700da	Hummus	3 cucharadas	60.0	EXACTA	1	2026-12-07 18:05:17.207921+00	2026-12-07 18:05:17.207921+00
ac130003-a251-1e38-81a2-51ae74180180	ac130003-a251-1e38-81a2-51ae7416017e	ac130003-a251-1e38-81a2-51ae6c440022	Zanahoria cruda	1 zanahoria	80.0	EXACTA	2	2026-12-07 18:05:17.208109+00	2026-12-07 18:05:17.208109+00
ac130003-a251-1e38-81a2-51ae74180181	ac130003-a251-1e38-81a2-51ae7416017e	ac130003-a251-1e38-81a2-51ae6c8a002c	Pepino	medio pepino	80.0	EXACTA	3	2026-12-07 18:05:17.208192+00	2026-12-07 18:05:17.208192+00
ac130003-a251-1e38-81a2-51ae74180182	ac130003-a251-1e38-81a2-51ae7416017e	ac130003-a251-1e38-81a2-51ae6c5a0025	Pimiento rojo	medio pimiento	60.0	EXACTA	4	2026-12-07 18:05:17.208271+00	2026-12-07 18:05:17.208271+00
ac130003-a251-1e38-81a2-51ae74340184	ac130003-a251-1e38-81a2-51ae74330183	ac130003-a251-1e38-81a2-51ae6f9c00bf	Tortitas de arroz	3 tortitas	30.0	EXACTA	1	2026-12-07 18:05:17.236682+00	2026-12-07 18:05:17.236682+00
ac130003-a251-1e38-81a2-51ae74340185	ac130003-a251-1e38-81a2-51ae74330183	ac130003-a251-1e38-81a2-51ae6d5e004d	Fiambre de pechuga de pavo	4 lonchas	60.0	EXACTA	2	2026-12-07 18:05:17.236785+00	2026-12-07 18:05:17.236785+00
ac130003-a251-1e38-81a2-51ae74340186	ac130003-a251-1e38-81a2-51ae74330183	ac130003-a251-1e38-81a2-51ae6eea0093	Queso fresco de Burgos	2 lonchas finas	50.0	EXACTA	3	2026-12-07 18:05:17.236833+00	2026-12-07 18:05:17.236833+00
ac130003-a251-1e38-81a2-51ae744b0188	ac130003-a251-1e38-81a2-51ae744b0187	ac130003-a251-1e38-81a2-51ae6f7800b6	Pan blanco de barra	un trozo	60.0	EXACTA	1	2026-12-07 18:05:17.259793+00	2026-12-07 18:05:17.259793+00
ac130003-a251-1e38-81a2-51ae744b0189	ac130003-a251-1e38-81a2-51ae744b0187	ac130003-a251-1e38-81a2-51ae710f011e	Miel	1 cucharada	15.0	EXACTA	2	2026-12-07 18:05:17.259878+00	2026-12-07 18:05:17.259878+00
ac130003-a251-1e38-81a2-51ae744b018a	ac130003-a251-1e38-81a2-51ae744b0187	ac130003-a251-1e38-81a2-51ae69ea0000	Plátano	1 unidad mediana	120.0	EXACTA	3	2026-12-07 18:05:17.25992+00	2026-12-07 18:05:17.25992+00
ac130003-a251-1e38-81a2-51ae7462018c	ac130003-a251-1e38-81a2-51ae7462018b	ac130003-a251-1e38-81a2-51ae6ee10091	Skyr natural	1 envase	150.0	EXACTA	1	2026-12-07 18:05:17.282873+00	2026-12-07 18:05:17.282873+00
ac130003-a251-1e38-81a2-51ae7462018d	ac130003-a251-1e38-81a2-51ae7462018b	ac130003-a251-1e38-81a2-51ae701500de	Nueces	3 nueces	15.0	EXACTA	2	2026-12-07 18:05:17.282963+00	2026-12-07 18:05:17.282963+00
ac130003-a251-1e38-81a2-51ae7463018e	ac130003-a251-1e38-81a2-51ae7462018b	ac130003-a251-1e38-81a2-51ae710f011e	Miel	1 cucharadita	10.0	EXACTA	3	2026-12-07 18:05:17.283009+00	2026-12-07 18:05:17.283009+00
ac130003-a251-1e38-81a2-51ae747f0190	ac130003-a251-1e38-81a2-51ae747f018f	ac130003-a251-1e38-81a2-51ae6d8a0055	Chuletas de cordero a la plancha	6 chuletas	300.0	EXACTA	1	2026-12-07 18:05:17.311747+00	2026-12-07 18:05:17.311747+00
ac130003-a251-1e38-81a2-51ae747f0191	ac130003-a251-1e38-81a2-51ae747f018f	ac130003-a251-1e38-81a2-51ae6f6400b1	Cuscús cocido	2 tazas	300.0	EXACTA	2	2026-12-07 18:05:17.31182+00	2026-12-07 18:05:17.31182+00
ac130003-a251-1e38-81a2-51ae747f0192	ac130003-a251-1e38-81a2-51ae747f018f	ac130003-a251-1e38-81a2-51ae6c770029	Calabacín a la plancha	1 calabacín	200.0	EXACTA	3	2026-12-07 18:05:17.311861+00	2026-12-07 18:05:17.311861+00
ac130003-a251-1e38-81a2-51ae747f0193	ac130003-a251-1e38-81a2-51ae747f018f	ac130003-a251-1e38-81a2-51ae6c530024	Cebolla	media cebolla	60.0	EXACTA	4	2026-12-07 18:05:17.311896+00	2026-12-07 18:05:17.311896+00
ac130003-a251-1e38-81a2-51ae747f0194	ac130003-a251-1e38-81a2-51ae747f018f	ac130003-a251-1e38-81a2-51ae705000ed	Aceite de oliva virgen extra	1 cucharada	15.0	EXACTA	5	2026-12-07 18:05:17.311931+00	2026-12-07 18:05:17.311931+00
\.


--
-- Data for Name: refresh_token; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.refresh_token (id, usuario_id, token_hash, familia, expira_en, revocado, reemplazado_por, creado_en, actualizado_en, persistente) FROM stdin;
\.


--
-- Data for Name: registro_comida; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.registro_comida (id, usuario_id, fecha, hora, tipo_comida, origen, notas, total_kcal, total_proteina, total_carbohidratos, total_grasa, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: registro_peso; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.registro_peso (id, usuario_id, fecha, peso_kg, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: sugerencia_ia; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.sugerencia_ia (id, usuario_id, comida_planificada_id, receta_id, tipo, receta_ingrediente_id, alimento_id, gramos, texto, delta_kcal_racion, delta_proteina_racion, valida, aplicada_en, receta_derivada_id, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: tipo_actividad; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tipo_actividad (codigo, nombre, met, categoria, activo) FROM stdin;
CARRERA_8KMH	Carrera a 8 km/h	8.3	CARRERA	t
CARRERA_9_7KMH	Carrera a 9,7 km/h	9.8	CARRERA	t
CARRERA_12KMH	Carrera a 12 km/h	11.8	CARRERA	t
CICLISMO_16_19KMH	Ciclismo a 16-19 km/h	6.8	CICLISMO	t
CICLISMO_19_22KMH	Ciclismo a 19-22 km/h	8.0	CICLISMO	t
NATACION_MODERADA	Natación, esfuerzo moderado	5.8	NATACION	t
NATACION_INTENSA	Natación, esfuerzo intenso	9.8	NATACION	t
FUERZA_MODERADA	Entrenamiento de fuerza moderado	3.5	FUERZA	t
FUERZA_INTENSA	Entrenamiento de fuerza intenso	6.0	FUERZA	t
CIRCUITO_INTENSO	Entrenamiento en circuito intenso	8.0	FUERZA	t
CROSSFIT	CrossFit	8.0	FUERZA	t
FUTBOL_PARTIDO	Fútbol, partido	10.0	DEPORTE_EQUIPO	t
BALONCESTO_PARTIDO	Baloncesto, partido	6.5	DEPORTE_EQUIPO	t
TENIS_INDIVIDUAL	Tenis individual	8.0	RAQUETA	t
PADEL	Pádel	6.0	RAQUETA	t
REMO_ERGOMETRO_MODERADO	Remo en ergómetro, esfuerzo moderado	7.0	CARDIO	t
ELIPTICA_MODERADA	Elíptica, esfuerzo moderado	5.0	CARDIO	t
CAMINAR_5_6KMH	Caminar a 5,6 km/h	4.3	CAMINAR	t
SENDERISMO	Senderismo	6.0	CAMINAR	t
YOGA	Yoga	2.5	FLEXIBILIDAD	t
TRAIL	Trail running	9.0	CARRERA	t
FITNESS_HIBRIDO	Fitness híbrido	8.0	FUERZA	t
TRIATLON	Triatlón	8.0	MULTIDEPORTE	t
ESQUI	Esquí	5.3	MONTANA	t
ESCALADA	Escalada	8.0	MONTANA	t
\.


--
-- Data for Name: token_usuario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.token_usuario (id, usuario_id, tipo, token_hash, dato_extra, expira_en, usado_en, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: uso_ia; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.uso_ia (id, usuario_id, funcion, proveedor, modelo, tokens_entrada, tokens_salida, latencia_ms, coste_estimado, exito, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.usuario (id, email, password_hash, nombre, estado, email_verificado_en, mayor_edad_declarada_en, consentimiento_salud_en, consentimiento_salud_version, consentimiento_salud_revocado_en, unidades, ultimo_acceso, eliminado_en, creado_en, actualizado_en, insights_activos) FROM stdin;
\.


--
-- Data for Name: usuario_foto; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.usuario_foto (id, usuario_id, tipo_mime, imagen, creado_en, actualizado_en) FROM stdin;
\.


--
-- Data for Name: usuario_rol; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.usuario_rol (usuario_id, rol) FROM stdin;
\.


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: alimento pk_alimento; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alimento
    ADD CONSTRAINT pk_alimento PRIMARY KEY (id);


--
-- Name: alimento_fuente pk_alimento_fuente; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alimento_fuente
    ADD CONSTRAINT pk_alimento_fuente PRIMARY KEY (id);


--
-- Name: alimento_registrado pk_alimento_registrado; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alimento_registrado
    ADD CONSTRAINT pk_alimento_registrado PRIMARY KEY (id);


--
-- Name: analisis_imagen pk_analisis_imagen; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analisis_imagen
    ADD CONSTRAINT pk_analisis_imagen PRIMARY KEY (id);


--
-- Name: auditoria pk_auditoria; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria
    ADD CONSTRAINT pk_auditoria PRIMARY KEY (id);


--
-- Name: categoria pk_categoria; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT pk_categoria PRIMARY KEY (id);


--
-- Name: comida_planificada pk_comida_planificada; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comida_planificada
    ADD CONSTRAINT pk_comida_planificada PRIMARY KEY (id);


--
-- Name: conversacion_ia pk_conversacion_ia; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversacion_ia
    ADD CONSTRAINT pk_conversacion_ia PRIMARY KEY (id);


--
-- Name: entrenamiento pk_entrenamiento; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entrenamiento
    ADD CONSTRAINT pk_entrenamiento PRIMARY KEY (id);


--
-- Name: insight pk_insight; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.insight
    ADD CONSTRAINT pk_insight PRIMARY KEY (id);


--
-- Name: lista_compra pk_lista_compra; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lista_compra
    ADD CONSTRAINT pk_lista_compra PRIMARY KEY (id);


--
-- Name: mapeo_ingrediente pk_mapeo_ingrediente; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mapeo_ingrediente
    ADD CONSTRAINT pk_mapeo_ingrediente PRIMARY KEY (id);


--
-- Name: mensaje_ia pk_mensaje_ia; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mensaje_ia
    ADD CONSTRAINT pk_mensaje_ia PRIMARY KEY (id);


--
-- Name: menu_semanal pk_menu_semanal; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.menu_semanal
    ADD CONSTRAINT pk_menu_semanal PRIMARY KEY (id);


--
-- Name: objetivo_diario pk_objetivo_diario; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.objetivo_diario
    ADD CONSTRAINT pk_objetivo_diario PRIMARY KEY (id);


--
-- Name: perfil_deportivo pk_perfil_deportivo; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.perfil_deportivo
    ADD CONSTRAINT pk_perfil_deportivo PRIMARY KEY (id);


--
-- Name: perfil_deportivo_tipo_comida pk_perfil_deportivo_tipo_comida; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.perfil_deportivo_tipo_comida
    ADD CONSTRAINT pk_perfil_deportivo_tipo_comida PRIMARY KEY (perfil_id, tipo_comida);


--
-- Name: preferencia_alimentaria pk_preferencia_alimentaria; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_alimentaria
    ADD CONSTRAINT pk_preferencia_alimentaria PRIMARY KEY (id);


--
-- Name: producto_compra pk_producto_compra; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.producto_compra
    ADD CONSTRAINT pk_producto_compra PRIMARY KEY (id);


--
-- Name: receta pk_receta; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta
    ADD CONSTRAINT pk_receta PRIMARY KEY (id);


--
-- Name: receta_favorita pk_receta_favorita; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta_favorita
    ADD CONSTRAINT pk_receta_favorita PRIMARY KEY (usuario_id, receta_id);


--
-- Name: receta_ingrediente pk_receta_ingrediente; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta_ingrediente
    ADD CONSTRAINT pk_receta_ingrediente PRIMARY KEY (id);


--
-- Name: refresh_token pk_refresh_token; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_token
    ADD CONSTRAINT pk_refresh_token PRIMARY KEY (id);


--
-- Name: registro_comida pk_registro_comida; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.registro_comida
    ADD CONSTRAINT pk_registro_comida PRIMARY KEY (id);


--
-- Name: registro_peso pk_registro_peso; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.registro_peso
    ADD CONSTRAINT pk_registro_peso PRIMARY KEY (id);


--
-- Name: sugerencia_ia pk_sugerencia_ia; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sugerencia_ia
    ADD CONSTRAINT pk_sugerencia_ia PRIMARY KEY (id);


--
-- Name: tipo_actividad pk_tipo_actividad; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_actividad
    ADD CONSTRAINT pk_tipo_actividad PRIMARY KEY (codigo);


--
-- Name: token_usuario pk_token_usuario; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.token_usuario
    ADD CONSTRAINT pk_token_usuario PRIMARY KEY (id);


--
-- Name: uso_ia pk_uso_ia; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uso_ia
    ADD CONSTRAINT pk_uso_ia PRIMARY KEY (id);


--
-- Name: usuario pk_usuario; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT pk_usuario PRIMARY KEY (id);


--
-- Name: usuario_foto pk_usuario_foto; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_foto
    ADD CONSTRAINT pk_usuario_foto PRIMARY KEY (id);


--
-- Name: usuario_rol pk_usuario_rol; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_rol
    ADD CONSTRAINT pk_usuario_rol PRIMARY KEY (usuario_id, rol);


--
-- Name: alimento uk_alimento_codigo_barras; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alimento
    ADD CONSTRAINT uk_alimento_codigo_barras UNIQUE (codigo_barras);


--
-- Name: alimento_fuente uk_alimento_fuente_proveedor_referencia; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alimento_fuente
    ADD CONSTRAINT uk_alimento_fuente_proveedor_referencia UNIQUE (proveedor, referencia_externa);


--
-- Name: categoria uk_categoria_tipo_nombre; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT uk_categoria_tipo_nombre UNIQUE (tipo, nombre);


--
-- Name: mapeo_ingrediente uk_mapeo_ingrediente_nombre; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mapeo_ingrediente
    ADD CONSTRAINT uk_mapeo_ingrediente_nombre UNIQUE (nombre_normalizado);


--
-- Name: objetivo_diario uk_objetivo_diario_usuario_id_fecha; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.objetivo_diario
    ADD CONSTRAINT uk_objetivo_diario_usuario_id_fecha UNIQUE (usuario_id, fecha);


--
-- Name: perfil_deportivo uk_perfil_deportivo_usuario_id; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.perfil_deportivo
    ADD CONSTRAINT uk_perfil_deportivo_usuario_id UNIQUE (usuario_id);


--
-- Name: receta_ingrediente uk_receta_ingrediente_orden; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta_ingrediente
    ADD CONSTRAINT uk_receta_ingrediente_orden UNIQUE (receta_id, orden);


--
-- Name: receta uk_receta_origen_referencia; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta
    ADD CONSTRAINT uk_receta_origen_referencia UNIQUE (origen, referencia_externa);


--
-- Name: refresh_token uk_refresh_token_token_hash; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_token
    ADD CONSTRAINT uk_refresh_token_token_hash UNIQUE (token_hash);


--
-- Name: registro_peso uk_registro_peso_usuario_id_fecha; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.registro_peso
    ADD CONSTRAINT uk_registro_peso_usuario_id_fecha UNIQUE (usuario_id, fecha);


--
-- Name: token_usuario uk_token_usuario_token_hash; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.token_usuario
    ADD CONSTRAINT uk_token_usuario_token_hash UNIQUE (token_hash);


--
-- Name: usuario uk_usuario_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT uk_usuario_email UNIQUE (email);


--
-- Name: usuario_foto uk_usuario_foto_usuario; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_foto
    ADD CONSTRAINT uk_usuario_foto_usuario UNIQUE (usuario_id);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: ix_alimento_categoria_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alimento_categoria_id ON public.alimento USING btree (categoria_id);


--
-- Name: ix_alimento_fuente_alimento_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alimento_fuente_alimento_id ON public.alimento_fuente USING btree (alimento_id);


--
-- Name: ix_alimento_nombre_normalizado_trgm; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alimento_nombre_normalizado_trgm ON public.alimento USING gin (nombre_normalizado public.gin_trgm_ops);


--
-- Name: ix_alimento_propietario_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alimento_propietario_id ON public.alimento USING btree (propietario_id);


--
-- Name: ix_alimento_registrado_alimento_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alimento_registrado_alimento_id ON public.alimento_registrado USING btree (alimento_id);


--
-- Name: ix_alimento_registrado_registro_comida_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alimento_registrado_registro_comida_id ON public.alimento_registrado USING btree (registro_comida_id);


--
-- Name: ix_analisis_imagen_alimento_creado_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_analisis_imagen_alimento_creado_id ON public.analisis_imagen USING btree (alimento_creado_id);


--
-- Name: ix_analisis_imagen_estado_creado_en; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_analisis_imagen_estado_creado_en ON public.analisis_imagen USING btree (estado, creado_en);


--
-- Name: ix_analisis_imagen_registro_comida_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_analisis_imagen_registro_comida_id ON public.analisis_imagen USING btree (registro_comida_id);


--
-- Name: ix_analisis_imagen_usuario_id_creado_en; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_analisis_imagen_usuario_id_creado_en ON public.analisis_imagen USING btree (usuario_id, creado_en);


--
-- Name: ix_auditoria_admin_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_auditoria_admin_id ON public.auditoria USING btree (admin_id);


--
-- Name: ix_auditoria_creado_en; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_auditoria_creado_en ON public.auditoria USING btree (creado_en);


--
-- Name: ix_categoria_padre_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_categoria_padre_id ON public.categoria USING btree (padre_id);


--
-- Name: ix_comida_planificada_menu; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_comida_planificada_menu ON public.comida_planificada USING btree (menu_semanal_id, fecha, orden);


--
-- Name: ix_comida_planificada_receta_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_comida_planificada_receta_id ON public.comida_planificada USING btree (receta_id);


--
-- Name: ix_comida_planificada_registro_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_comida_planificada_registro_id ON public.comida_planificada USING btree (registro_comida_id);


--
-- Name: ix_conversacion_ia_usuario_ultimo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_conversacion_ia_usuario_ultimo ON public.conversacion_ia USING btree (usuario_id, ultimo_mensaje_en);


--
-- Name: ix_entrenamiento_tipo_actividad_codigo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_entrenamiento_tipo_actividad_codigo ON public.entrenamiento USING btree (tipo_actividad_codigo);


--
-- Name: ix_entrenamiento_usuario_id_fecha_hora; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_entrenamiento_usuario_id_fecha_hora ON public.entrenamiento USING btree (usuario_id, fecha_hora);


--
-- Name: ix_insight_usuario_vigente; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_insight_usuario_vigente ON public.insight USING btree (usuario_id, vigente, creado_en);


--
-- Name: ix_lista_compra_menu_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_lista_compra_menu_id ON public.lista_compra USING btree (menu_semanal_id);


--
-- Name: ix_lista_compra_usuario_creado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_lista_compra_usuario_creado ON public.lista_compra USING btree (usuario_id, creado_en);


--
-- Name: ix_mapeo_ingrediente_alimento_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_mapeo_ingrediente_alimento_id ON public.mapeo_ingrediente USING btree (alimento_id);


--
-- Name: ix_mapeo_ingrediente_pendientes; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_mapeo_ingrediente_pendientes ON public.mapeo_ingrediente USING btree (revisado) WHERE (revisado = false);


--
-- Name: ix_mensaje_ia_conversacion_creado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_mensaje_ia_conversacion_creado ON public.mensaje_ia USING btree (conversacion_id, creado_en);


--
-- Name: ix_menu_semanal_usuario_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_menu_semanal_usuario_fecha ON public.menu_semanal USING btree (usuario_id, fecha_inicio);


--
-- Name: ix_preferencia_alimentaria_alimento_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_preferencia_alimentaria_alimento_id ON public.preferencia_alimentaria USING btree (alimento_id);


--
-- Name: ix_preferencia_alimentaria_categoria_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_preferencia_alimentaria_categoria_id ON public.preferencia_alimentaria USING btree (categoria_id);


--
-- Name: ix_preferencia_alimentaria_usuario_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_preferencia_alimentaria_usuario_id ON public.preferencia_alimentaria USING btree (usuario_id);


--
-- Name: ix_producto_compra_alimento_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_producto_compra_alimento_id ON public.producto_compra USING btree (alimento_id);


--
-- Name: ix_producto_compra_lista; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_producto_compra_lista ON public.producto_compra USING btree (lista_compra_id, orden);


--
-- Name: ix_receta_categoria_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_receta_categoria_id ON public.receta USING btree (categoria_id);


--
-- Name: ix_receta_favorita_receta_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_receta_favorita_receta_id ON public.receta_favorita USING btree (receta_id);


--
-- Name: ix_receta_ingrediente_alimento_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_receta_ingrediente_alimento_id ON public.receta_ingrediente USING btree (alimento_id);


--
-- Name: ix_receta_nombre_normalizado_trgm; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_receta_nombre_normalizado_trgm ON public.receta USING gin (nombre_normalizado public.gin_trgm_ops);


--
-- Name: ix_receta_propietario_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_receta_propietario_id ON public.receta USING btree (propietario_id);


--
-- Name: ix_refresh_token_familia; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_refresh_token_familia ON public.refresh_token USING btree (familia);


--
-- Name: ix_refresh_token_usuario_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_refresh_token_usuario_id ON public.refresh_token USING btree (usuario_id);


--
-- Name: ix_registro_comida_usuario_id_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_registro_comida_usuario_id_fecha ON public.registro_comida USING btree (usuario_id, fecha);


--
-- Name: ix_sugerencia_ia_alimento; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_sugerencia_ia_alimento ON public.sugerencia_ia USING btree (alimento_id);


--
-- Name: ix_sugerencia_ia_comida; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_sugerencia_ia_comida ON public.sugerencia_ia USING btree (comida_planificada_id);


--
-- Name: ix_sugerencia_ia_ingrediente; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_sugerencia_ia_ingrediente ON public.sugerencia_ia USING btree (receta_ingrediente_id);


--
-- Name: ix_sugerencia_ia_receta; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_sugerencia_ia_receta ON public.sugerencia_ia USING btree (receta_id);


--
-- Name: ix_sugerencia_ia_receta_derivada; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_sugerencia_ia_receta_derivada ON public.sugerencia_ia USING btree (receta_derivada_id);


--
-- Name: ix_sugerencia_ia_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_sugerencia_ia_usuario ON public.sugerencia_ia USING btree (usuario_id);


--
-- Name: ix_token_usuario_usuario_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_token_usuario_usuario_id ON public.token_usuario USING btree (usuario_id);


--
-- Name: ix_uso_ia_usuario_id_funcion_creado_en; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_uso_ia_usuario_id_funcion_creado_en ON public.uso_ia USING btree (usuario_id, funcion, creado_en);


--
-- Name: uk_categoria_codigo_externo; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_categoria_codigo_externo ON public.categoria USING btree (codigo_externo) WHERE (codigo_externo IS NOT NULL);


--
-- Name: alimento fk_alimento_categoria; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alimento
    ADD CONSTRAINT fk_alimento_categoria FOREIGN KEY (categoria_id) REFERENCES public.categoria(id);


--
-- Name: alimento_fuente fk_alimento_fuente_alimento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alimento_fuente
    ADD CONSTRAINT fk_alimento_fuente_alimento FOREIGN KEY (alimento_id) REFERENCES public.alimento(id) ON DELETE CASCADE;


--
-- Name: alimento fk_alimento_propietario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alimento
    ADD CONSTRAINT fk_alimento_propietario FOREIGN KEY (propietario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: alimento_registrado fk_alimento_registrado_alimento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alimento_registrado
    ADD CONSTRAINT fk_alimento_registrado_alimento FOREIGN KEY (alimento_id) REFERENCES public.alimento(id) ON DELETE RESTRICT;


--
-- Name: alimento_registrado fk_alimento_registrado_registro_comida; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alimento_registrado
    ADD CONSTRAINT fk_alimento_registrado_registro_comida FOREIGN KEY (registro_comida_id) REFERENCES public.registro_comida(id) ON DELETE CASCADE;


--
-- Name: analisis_imagen fk_analisis_imagen_alimento_creado; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analisis_imagen
    ADD CONSTRAINT fk_analisis_imagen_alimento_creado FOREIGN KEY (alimento_creado_id) REFERENCES public.alimento(id) ON DELETE SET NULL;


--
-- Name: analisis_imagen fk_analisis_imagen_registro_comida; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analisis_imagen
    ADD CONSTRAINT fk_analisis_imagen_registro_comida FOREIGN KEY (registro_comida_id) REFERENCES public.registro_comida(id) ON DELETE SET NULL;


--
-- Name: analisis_imagen fk_analisis_imagen_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analisis_imagen
    ADD CONSTRAINT fk_analisis_imagen_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: auditoria fk_auditoria_admin; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria
    ADD CONSTRAINT fk_auditoria_admin FOREIGN KEY (admin_id) REFERENCES public.usuario(id) ON DELETE SET NULL;


--
-- Name: categoria fk_categoria_padre; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT fk_categoria_padre FOREIGN KEY (padre_id) REFERENCES public.categoria(id);


--
-- Name: comida_planificada fk_comida_planificada_menu; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comida_planificada
    ADD CONSTRAINT fk_comida_planificada_menu FOREIGN KEY (menu_semanal_id) REFERENCES public.menu_semanal(id) ON DELETE CASCADE;


--
-- Name: comida_planificada fk_comida_planificada_receta; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comida_planificada
    ADD CONSTRAINT fk_comida_planificada_receta FOREIGN KEY (receta_id) REFERENCES public.receta(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: comida_planificada fk_comida_planificada_registro; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comida_planificada
    ADD CONSTRAINT fk_comida_planificada_registro FOREIGN KEY (registro_comida_id) REFERENCES public.registro_comida(id) ON DELETE SET NULL;


--
-- Name: conversacion_ia fk_conversacion_ia_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversacion_ia
    ADD CONSTRAINT fk_conversacion_ia_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: entrenamiento fk_entrenamiento_tipo_actividad; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entrenamiento
    ADD CONSTRAINT fk_entrenamiento_tipo_actividad FOREIGN KEY (tipo_actividad_codigo) REFERENCES public.tipo_actividad(codigo);


--
-- Name: entrenamiento fk_entrenamiento_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entrenamiento
    ADD CONSTRAINT fk_entrenamiento_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: insight fk_insight_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.insight
    ADD CONSTRAINT fk_insight_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: lista_compra fk_lista_compra_menu; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lista_compra
    ADD CONSTRAINT fk_lista_compra_menu FOREIGN KEY (menu_semanal_id) REFERENCES public.menu_semanal(id) ON DELETE SET NULL;


--
-- Name: lista_compra fk_lista_compra_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lista_compra
    ADD CONSTRAINT fk_lista_compra_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: mapeo_ingrediente fk_mapeo_ingrediente_alimento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mapeo_ingrediente
    ADD CONSTRAINT fk_mapeo_ingrediente_alimento FOREIGN KEY (alimento_id) REFERENCES public.alimento(id) ON DELETE SET NULL;


--
-- Name: mensaje_ia fk_mensaje_ia_conversacion; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mensaje_ia
    ADD CONSTRAINT fk_mensaje_ia_conversacion FOREIGN KEY (conversacion_id) REFERENCES public.conversacion_ia(id) ON DELETE CASCADE;


--
-- Name: menu_semanal fk_menu_semanal_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.menu_semanal
    ADD CONSTRAINT fk_menu_semanal_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: objetivo_diario fk_objetivo_diario_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.objetivo_diario
    ADD CONSTRAINT fk_objetivo_diario_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: perfil_deportivo fk_perfil_deportivo_deporte_principal; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.perfil_deportivo
    ADD CONSTRAINT fk_perfil_deportivo_deporte_principal FOREIGN KEY (deporte_principal) REFERENCES public.tipo_actividad(codigo);


--
-- Name: perfil_deportivo_tipo_comida fk_perfil_deportivo_tipo_comida_perfil; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.perfil_deportivo_tipo_comida
    ADD CONSTRAINT fk_perfil_deportivo_tipo_comida_perfil FOREIGN KEY (perfil_id) REFERENCES public.perfil_deportivo(id) ON DELETE CASCADE;


--
-- Name: perfil_deportivo fk_perfil_deportivo_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.perfil_deportivo
    ADD CONSTRAINT fk_perfil_deportivo_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: preferencia_alimentaria fk_preferencia_alimentaria_alimento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_alimentaria
    ADD CONSTRAINT fk_preferencia_alimentaria_alimento FOREIGN KEY (alimento_id) REFERENCES public.alimento(id) ON DELETE CASCADE;


--
-- Name: preferencia_alimentaria fk_preferencia_alimentaria_categoria; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_alimentaria
    ADD CONSTRAINT fk_preferencia_alimentaria_categoria FOREIGN KEY (categoria_id) REFERENCES public.categoria(id) ON DELETE CASCADE;


--
-- Name: preferencia_alimentaria fk_preferencia_alimentaria_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_alimentaria
    ADD CONSTRAINT fk_preferencia_alimentaria_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: producto_compra fk_producto_compra_alimento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.producto_compra
    ADD CONSTRAINT fk_producto_compra_alimento FOREIGN KEY (alimento_id) REFERENCES public.alimento(id) ON DELETE SET NULL;


--
-- Name: producto_compra fk_producto_compra_lista; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.producto_compra
    ADD CONSTRAINT fk_producto_compra_lista FOREIGN KEY (lista_compra_id) REFERENCES public.lista_compra(id) ON DELETE CASCADE;


--
-- Name: receta fk_receta_categoria; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta
    ADD CONSTRAINT fk_receta_categoria FOREIGN KEY (categoria_id) REFERENCES public.categoria(id);


--
-- Name: receta_favorita fk_receta_favorita_receta; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta_favorita
    ADD CONSTRAINT fk_receta_favorita_receta FOREIGN KEY (receta_id) REFERENCES public.receta(id) ON DELETE CASCADE;


--
-- Name: receta_favorita fk_receta_favorita_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta_favorita
    ADD CONSTRAINT fk_receta_favorita_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: receta_ingrediente fk_receta_ingrediente_alimento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta_ingrediente
    ADD CONSTRAINT fk_receta_ingrediente_alimento FOREIGN KEY (alimento_id) REFERENCES public.alimento(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: receta_ingrediente fk_receta_ingrediente_receta; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta_ingrediente
    ADD CONSTRAINT fk_receta_ingrediente_receta FOREIGN KEY (receta_id) REFERENCES public.receta(id) ON DELETE CASCADE;


--
-- Name: receta fk_receta_propietario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta
    ADD CONSTRAINT fk_receta_propietario FOREIGN KEY (propietario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: refresh_token fk_refresh_token_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_token
    ADD CONSTRAINT fk_refresh_token_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: registro_comida fk_registro_comida_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.registro_comida
    ADD CONSTRAINT fk_registro_comida_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: registro_peso fk_registro_peso_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.registro_peso
    ADD CONSTRAINT fk_registro_peso_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: sugerencia_ia fk_sugerencia_ia_alimento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sugerencia_ia
    ADD CONSTRAINT fk_sugerencia_ia_alimento FOREIGN KEY (alimento_id) REFERENCES public.alimento(id) ON DELETE CASCADE;


--
-- Name: sugerencia_ia fk_sugerencia_ia_comida; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sugerencia_ia
    ADD CONSTRAINT fk_sugerencia_ia_comida FOREIGN KEY (comida_planificada_id) REFERENCES public.comida_planificada(id) ON DELETE CASCADE;


--
-- Name: sugerencia_ia fk_sugerencia_ia_ingrediente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sugerencia_ia
    ADD CONSTRAINT fk_sugerencia_ia_ingrediente FOREIGN KEY (receta_ingrediente_id) REFERENCES public.receta_ingrediente(id) ON DELETE CASCADE;


--
-- Name: sugerencia_ia fk_sugerencia_ia_receta; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sugerencia_ia
    ADD CONSTRAINT fk_sugerencia_ia_receta FOREIGN KEY (receta_id) REFERENCES public.receta(id) ON DELETE CASCADE;


--
-- Name: sugerencia_ia fk_sugerencia_ia_receta_derivada; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sugerencia_ia
    ADD CONSTRAINT fk_sugerencia_ia_receta_derivada FOREIGN KEY (receta_derivada_id) REFERENCES public.receta(id) ON DELETE SET NULL;


--
-- Name: sugerencia_ia fk_sugerencia_ia_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sugerencia_ia
    ADD CONSTRAINT fk_sugerencia_ia_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: token_usuario fk_token_usuario_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.token_usuario
    ADD CONSTRAINT fk_token_usuario_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: uso_ia fk_uso_ia_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uso_ia
    ADD CONSTRAINT fk_uso_ia_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: usuario_foto fk_usuario_foto_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_foto
    ADD CONSTRAINT fk_usuario_foto_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: usuario_rol fk_usuario_rol_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_rol
    ADD CONSTRAINT fk_usuario_rol_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict WyIa9hF7jedhPjmp2cOfkbxwwtdUA5pVDT331cZongbhrVhNz6zq2vNNyHo6Yph

