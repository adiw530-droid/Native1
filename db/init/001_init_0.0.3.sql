--
-- PostgreSQL database dump
--

\restrict PkalkKZCbSUG1KPiONFK5yFGQGisCvS1A5O1jwYsunewWD5MoBmwvnI6AFV6cgT

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-12-18 16:04:04

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 369 (class 1255 OID 56654)
-- Name: insert_account_activity(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.insert_account_activity() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
            BEGIN
            INSERT INTO account_activity(account_id) VALUES (NEW.id);
            RETURN NEW;
            END$$;


ALTER FUNCTION public.insert_account_activity() OWNER TO postgres;

--
-- TOC entry 370 (class 1255 OID 56655)
-- Name: insert_player_stats(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.insert_player_stats() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
            BEGIN
            INSERT INTO player_stats(player_id) VALUES (NEW.id);
            RETURN NEW;
            END$$;


ALTER FUNCTION public.insert_player_stats() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 219 (class 1259 OID 56656)
-- Name: account_api_credentials; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.account_api_credentials (
    username character varying(16) NOT NULL,
    password_hash text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.account_api_credentials OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 56667)
-- Name: accounts_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.accounts_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.accounts_seq OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 56668)
-- Name: accounts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.accounts (
    username character varying(16) DEFAULT ''::character varying NOT NULL,
    password character varying(16) DEFAULT ''::character varying NOT NULL,
    player_id bigint DEFAULT nextval('public.accounts_seq'::regclass) NOT NULL,
    email character varying(255) DEFAULT ''::character varying NOT NULL,
    age integer DEFAULT 21 NOT NULL,
    ip4_address character varying(64) DEFAULT 0 NOT NULL,
    mac_address macaddr DEFAULT '00:00:00:00:00:00'::macaddr NOT NULL,
    nickname character varying(16) DEFAULT ''::character varying NOT NULL,
    nick_color integer DEFAULT 0 NOT NULL,
    rank integer DEFAULT 0 NOT NULL,
    experience integer DEFAULT 0 NOT NULL,
    gold integer DEFAULT 100000 NOT NULL,
    cash integer DEFAULT 80000 NOT NULL,
    pc_cafe integer DEFAULT 0 NOT NULL,
    access_level integer DEFAULT 0 NOT NULL,
    online boolean DEFAULT false NOT NULL,
    clan_id integer DEFAULT 0 NOT NULL,
    clan_access integer DEFAULT 0 NOT NULL,
    clan_date bigint DEFAULT 0 NOT NULL,
    coupon_effect bigint DEFAULT 0 NOT NULL,
    status bigint DEFAULT '4294967295'::bigint NOT NULL,
    last_rank_update bigint DEFAULT 0 NOT NULL,
    ban_object_id bigint DEFAULT 0 NOT NULL,
    last_login_date bigint DEFAULT 0 NOT NULL,
    ribbon integer DEFAULT 10 NOT NULL,
    ensign integer DEFAULT 124 NOT NULL,
    medal integer DEFAULT 403 NOT NULL,
    master_medal integer DEFAULT 147 NOT NULL,
    mission_id1 integer DEFAULT 1 NOT NULL,
    mission_id2 integer DEFAULT 0 NOT NULL,
    mission_id3 integer DEFAULT 0 NOT NULL,
    tags integer DEFAULT 0 NOT NULL,
    inventory_plus integer DEFAULT 0 NOT NULL,
    hwid character varying(64) DEFAULT ''::character varying NOT NULL,
    stored_pass character varying(32) DEFAULT ''::character varying NOT NULL,
    token character varying(32) DEFAULT ''::character varying NOT NULL,
    created_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    base_auto_ban character varying(255) DEFAULT ''::character varying NOT NULL,
    token_expires timestamp(6) without time zone,
    macro_notify boolean DEFAULT false,
    country_flags integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.accounts OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 56752)
-- Name: anticheat_detections; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.anticheat_detections (
    id integer NOT NULL,
    player_id integer,
    hwid character varying(255),
    ip_address character varying(15),
    detection_type character varying(50) NOT NULL,
    detected_item character varying(255) NOT NULL,
    action_taken character varying(50) NOT NULL,
    detected_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP,
    details text
);


ALTER TABLE public.anticheat_detections OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 56762)
-- Name: anticheat_detections_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.anticheat_detections_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER SEQUENCE public.anticheat_detections_id_seq OWNER TO postgres;

--
-- TOC entry 6387 (class 0 OID 0)
-- Dependencies: 223
-- Name: anticheat_detections_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.anticheat_detections_id_seq OWNED BY public.anticheat_detections.id;


--
-- TOC entry 224 (class 1259 OID 56763)
-- Name: anticheat_dlls; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.anticheat_dlls (
    id integer NOT NULL,
    dll_name character varying(255) NOT NULL,
    description character varying(255),
    detection_type character varying(50) NOT NULL,
    action character varying(50) NOT NULL,
    added_by character varying(50),
    added_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.anticheat_dlls OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 56773)
-- Name: anticheat_dlls_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.anticheat_dlls_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER SEQUENCE public.anticheat_dlls_id_seq OWNER TO postgres;

--
-- TOC entry 6388 (class 0 OID 0)
-- Dependencies: 225
-- Name: anticheat_dlls_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.anticheat_dlls_id_seq OWNED BY public.anticheat_dlls.id;


--
-- TOC entry 226 (class 1259 OID 56774)
-- Name: anticheat_processes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.anticheat_processes (
    id integer NOT NULL,
    process_name character varying(255) NOT NULL,
    description character varying(255),
    detection_type character varying(50) NOT NULL,
    action character varying(50) NOT NULL,
    added_by character varying(50),
    added_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.anticheat_processes OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 56784)
-- Name: anticheat_processes_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.anticheat_processes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER SEQUENCE public.anticheat_processes_id_seq OWNER TO postgres;

--
-- TOC entry 6389 (class 0 OID 0)
-- Dependencies: 227
-- Name: anticheat_processes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.anticheat_processes_id_seq OWNED BY public.anticheat_processes.id;


--
-- TOC entry 228 (class 1259 OID 56785)
-- Name: auth_tokens; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.auth_tokens (
    token_id integer NOT NULL,
    player_id integer NOT NULL,
    token character varying(255) NOT NULL,
    created_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamp(6) without time zone NOT NULL,
    ip_address character varying(45) NOT NULL
);


ALTER TABLE public.auth_tokens OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 56794)
-- Name: auth_tokens_token_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.auth_tokens_token_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER SEQUENCE public.auth_tokens_token_id_seq OWNER TO postgres;

--
-- TOC entry 6390 (class 0 OID 0)
-- Dependencies: 229
-- Name: auth_tokens_token_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.auth_tokens_token_id_seq OWNED BY public.auth_tokens.token_id;


--
-- TOC entry 230 (class 1259 OID 56795)
-- Name: banned_hwid; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.banned_hwid (
    id integer NOT NULL,
    hwid character varying(255) NOT NULL,
    reason character varying(255),
    banned_by character varying(50),
    banned_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamp(6) without time zone
);


ALTER TABLE public.banned_hwid OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 56803)
-- Name: banned_hwid_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.banned_hwid_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER SEQUENCE public.banned_hwid_id_seq OWNER TO postgres;

--
-- TOC entry 6391 (class 0 OID 0)
-- Dependencies: 231
-- Name: banned_hwid_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.banned_hwid_id_seq OWNED BY public.banned_hwid.id;


--
-- TOC entry 232 (class 1259 OID 56804)
-- Name: base_auto_ban_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.base_auto_ban_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.base_auto_ban_seq OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 56805)
-- Name: base_auto_ban; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.base_auto_ban (
    object_id bigint DEFAULT nextval('public.base_auto_ban_seq'::regclass) NOT NULL,
    owner_id bigint DEFAULT 0 NOT NULL,
    username character varying(16) DEFAULT ''::character varying NOT NULL,
    nickname character varying(32) DEFAULT ''::character varying NOT NULL,
    type character varying(255) DEFAULT ''::character varying NOT NULL,
    "time" character varying(255) DEFAULT ''::character varying NOT NULL,
    ip4_address character varying(255) DEFAULT ''::character varying NOT NULL,
    hack_type character varying(255) DEFAULT ''::character varying NOT NULL
);


ALTER TABLE public.base_auto_ban OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 56826)
-- Name: base_ban_history_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.base_ban_history_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.base_ban_history_seq OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 56827)
-- Name: base_ban_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.base_ban_history (
    object_id bigint DEFAULT nextval('public.base_ban_history_seq'::regclass) NOT NULL,
    owner_id bigint DEFAULT 0 NOT NULL,
    type character varying(255) DEFAULT ''::character varying NOT NULL,
    value character varying(255) DEFAULT ''::character varying NOT NULL,
    reason character varying(255) DEFAULT ''::character varying NOT NULL,
    start_date timestamp(6) without time zone DEFAULT '2000-01-01 00:00:00'::timestamp without time zone NOT NULL,
    expire_date timestamp(6) without time zone DEFAULT '2000-01-01 00:00:00'::timestamp without time zone NOT NULL,
    player_id bigint DEFAULT 0 NOT NULL
);


ALTER TABLE public.base_ban_history OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 56848)
-- Name: base_ban_hwid; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.base_ban_hwid (
    id integer NOT NULL,
    hardware_id character varying(64) NOT NULL,
    username character varying(32) NOT NULL,
    process_name character varying(128) NOT NULL,
    ip_address character varying(45),
    ban_date timestamp(6) without time zone,
    ban_reason text,
    ban_type character varying(10) DEFAULT 'cheat'::character varying NOT NULL,
    CONSTRAINT base_ban_hwid_ban_type_check CHECK (((ban_type)::text = ANY (ARRAY[('cheat'::character varying)::text, ('macro'::character varying)::text])))
);


ALTER TABLE public.base_ban_hwid OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 56860)
-- Name: base_ban_hwid_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.base_ban_hwid_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER SEQUENCE public.base_ban_hwid_id_seq OWNER TO postgres;

--
-- TOC entry 6392 (class 0 OID 0)
-- Dependencies: 237
-- Name: base_ban_hwid_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.base_ban_hwid_id_seq OWNED BY public.base_ban_hwid.id;


--
-- TOC entry 238 (class 1259 OID 56861)
-- Name: base_nick_history_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.base_nick_history_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.base_nick_history_seq OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 56862)
-- Name: base_nick_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.base_nick_history (
    object_id bigint DEFAULT nextval('public.base_nick_history_seq'::regclass) NOT NULL,
    owner_id bigint DEFAULT 0 NOT NULL,
    old_nick character varying(32) DEFAULT ''::character varying NOT NULL,
    new_nick character varying(32) DEFAULT ''::character varying NOT NULL,
    change_date bigint DEFAULT 0 NOT NULL,
    motive character varying(255) DEFAULT ''::character varying NOT NULL
);


ALTER TABLE public.base_nick_history OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 56877)
-- Name: base_redeem_history_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.base_redeem_history_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.base_redeem_history_seq OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 56878)
-- Name: base_redeem_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.base_redeem_history (
    object_id bigint DEFAULT nextval('public.base_redeem_history_seq'::regclass) NOT NULL,
    owner_id bigint DEFAULT 0 NOT NULL,
    used_token character varying DEFAULT ''::character varying NOT NULL,
    used_count integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.base_redeem_history OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 56891)
-- Name: base_report_history_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.base_report_history_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.base_report_history_seq OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 56892)
-- Name: base_report_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.base_report_history (
    object_id bigint DEFAULT nextval('public.base_report_history_seq'::regclass) NOT NULL,
    date bigint DEFAULT 0 NOT NULL,
    owner_id bigint DEFAULT 0 NOT NULL,
    owner_nick character varying(32) DEFAULT ''::character varying NOT NULL,
    sender_id bigint DEFAULT 0 NOT NULL,
    sender_nick character varying(32) DEFAULT ''::character varying NOT NULL,
    type integer DEFAULT 0 NOT NULL,
    message character varying(255) DEFAULT ''::character varying NOT NULL
);


ALTER TABLE public.base_report_history OWNER TO postgres;

--
-- TOC entry 244 (class 1259 OID 56911)
-- Name: bug_reports; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.bug_reports (
    id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    account_id bigint,
    nick text,
    text text NOT NULL,
    room_id integer,
    map text,
    mode text,
    client_build text,
    user_agent text,
    ping integer,
    fps integer,
    p2p_role text,
    last_errors jsonb,
    extra jsonb
);


ALTER TABLE public.bug_reports OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 56920)
-- Name: bug_reports_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.bug_reports_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.bug_reports_id_seq OWNER TO postgres;

--
-- TOC entry 6393 (class 0 OID 0)
-- Dependencies: 245
-- Name: bug_reports_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.bug_reports_id_seq OWNED BY public.bug_reports.id;


--
-- TOC entry 246 (class 1259 OID 56921)
-- Name: events; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.events (
    id integer NOT NULL,
    title character varying(255) NOT NULL,
    description text NOT NULL,
    start_date timestamp(6) without time zone NOT NULL,
    end_date timestamp(6) without time zone NOT NULL,
    image_url character varying(255),
    created_by integer,
    created_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP,
    event_type character varying(50) DEFAULT 'general'::character varying,
    is_featured boolean DEFAULT false
);


ALTER TABLE public.events OWNER TO postgres;

--
-- TOC entry 6394 (class 0 OID 0)
-- Dependencies: 246
-- Name: TABLE events; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.events IS 'Tabela para armazenar eventos do jogo';


--
-- TOC entry 6395 (class 0 OID 0)
-- Dependencies: 246
-- Name: COLUMN events.title; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.events.title IS 'Título do evento';


--
-- TOC entry 6396 (class 0 OID 0)
-- Dependencies: 246
-- Name: COLUMN events.description; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.events.description IS 'Descrição detalhada do evento';


--
-- TOC entry 6397 (class 0 OID 0)
-- Dependencies: 246
-- Name: COLUMN events.start_date; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.events.start_date IS 'Data e hora de início do evento';


--
-- TOC entry 6398 (class 0 OID 0)
-- Dependencies: 246
-- Name: COLUMN events.end_date; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.events.end_date IS 'Data e hora de término do evento';


--
-- TOC entry 6399 (class 0 OID 0)
-- Dependencies: 246
-- Name: COLUMN events.image_url; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.events.image_url IS 'URL da imagem do evento';


--
-- TOC entry 6400 (class 0 OID 0)
-- Dependencies: 246
-- Name: COLUMN events.created_by; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.events.created_by IS 'ID do administrador que criou o evento';


--
-- TOC entry 6401 (class 0 OID 0)
-- Dependencies: 246
-- Name: COLUMN events.created_at; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.events.created_at IS 'Data e hora de criação do registro';


--
-- TOC entry 6402 (class 0 OID 0)
-- Dependencies: 246
-- Name: COLUMN events.updated_at; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.events.updated_at IS 'Data e hora da última atualização do registro';


--
-- TOC entry 6403 (class 0 OID 0)
-- Dependencies: 246
-- Name: COLUMN events.event_type; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.events.event_type IS 'Tipo do evento: tournament, update, seasonal, general';


--
-- TOC entry 6404 (class 0 OID 0)
-- Dependencies: 246
-- Name: COLUMN events.is_featured; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.events.is_featured IS 'Indica se o evento está em destaque';


--
-- TOC entry 247 (class 1259 OID 56935)
-- Name: events_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER SEQUENCE public.events_id_seq OWNER TO postgres;

--
-- TOC entry 6405 (class 0 OID 0)
-- Dependencies: 247
-- Name: events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.events_id_seq OWNED BY public.events.id;


--
-- TOC entry 248 (class 1259 OID 56936)
-- Name: launcher_access; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.launcher_access (
    id integer NOT NULL,
    hwid character varying(255),
    ip_address character varying(15),
    access_time timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.launcher_access OWNER TO postgres;

--
-- TOC entry 249 (class 1259 OID 56941)
-- Name: launcher_access_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.launcher_access_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER SEQUENCE public.launcher_access_id_seq OWNER TO postgres;

--
-- TOC entry 6406 (class 0 OID 0)
-- Dependencies: 249
-- Name: launcher_access_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.launcher_access_id_seq OWNED BY public.launcher_access.id;


--
-- TOC entry 250 (class 1259 OID 56942)
-- Name: macro_suspects; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.macro_suspects (
    id integer NOT NULL,
    username character varying(50) NOT NULL,
    hwid character varying(64) NOT NULL,
    avg_interval integer NOT NULL,
    pattern_accuracy numeric(5,2) NOT NULL,
    detection_count integer NOT NULL,
    ip_address character varying(15) NOT NULL,
    created_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.macro_suspects OWNER TO postgres;

--
-- TOC entry 251 (class 1259 OID 56953)
-- Name: macro_suspects_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.macro_suspects_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER SEQUENCE public.macro_suspects_id_seq OWNER TO postgres;

--
-- TOC entry 6407 (class 0 OID 0)
-- Dependencies: 251
-- Name: macro_suspects_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.macro_suspects_id_seq OWNED BY public.macro_suspects.id;


--
-- TOC entry 252 (class 1259 OID 56954)
-- Name: news; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.news (
    id integer NOT NULL,
    title character varying(255) NOT NULL,
    content text NOT NULL,
    image_url character varying(255) DEFAULT NULL::character varying,
    created_by integer NOT NULL,
    created_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.news OWNER TO postgres;

--
-- TOC entry 253 (class 1259 OID 56968)
-- Name: news_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.news_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER SEQUENCE public.news_id_seq OWNER TO postgres;

--
-- TOC entry 6408 (class 0 OID 0)
-- Dependencies: 253
-- Name: news_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.news_id_seq OWNED BY public.news.id;


--
-- TOC entry 254 (class 1259 OID 56969)
-- Name: notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notifications (
    id integer NOT NULL,
    title character varying(100) NOT NULL,
    message text NOT NULL,
    type character varying(20) DEFAULT 'info'::character varying,
    active boolean DEFAULT true,
    created_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamp(6) without time zone
);


ALTER TABLE public.notifications OWNER TO postgres;

--
-- TOC entry 255 (class 1259 OID 56980)
-- Name: notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.notifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER SEQUENCE public.notifications_id_seq OWNER TO postgres;

--
-- TOC entry 6409 (class 0 OID 0)
-- Dependencies: 255
-- Name: notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notifications_id_seq OWNED BY public.notifications.id;


--
-- TOC entry 256 (class 1259 OID 56981)
-- Name: player_battlepass; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_battlepass (
    owner_id bigint DEFAULT 0 NOT NULL,
    id integer DEFAULT 0 NOT NULL,
    level integer DEFAULT 0 NOT NULL,
    premium boolean DEFAULT false NOT NULL,
    points integer DEFAULT 0 NOT NULL,
    battlepass_id integer,
    battlepass_premium_levels integer,
    battlepass_normal_levels integer,
    battlepass_premium boolean,
    earned_points integer,
    last_record integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_battlepass OWNER TO postgres;

--
-- TOC entry 257 (class 1259 OID 56996)
-- Name: player_bonus; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_bonus (
    owner_id bigint DEFAULT 0 NOT NULL,
    bonuses integer DEFAULT 0 NOT NULL,
    crosshair_color integer DEFAULT 0 NOT NULL,
    free_pass integer DEFAULT 0 NOT NULL,
    fake_rank integer DEFAULT 255 NOT NULL,
    fake_nick character varying(16) DEFAULT ''::character varying NOT NULL,
    muzzle_color integer DEFAULT 0 NOT NULL,
    nick_border_color integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_bonus OWNER TO postgres;

--
-- TOC entry 258 (class 1259 OID 57015)
-- Name: player_characters_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.player_characters_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.player_characters_seq OWNER TO postgres;

--
-- TOC entry 259 (class 1259 OID 57016)
-- Name: player_characters; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_characters (
    object_id bigint DEFAULT nextval('public.player_characters_seq'::regclass) NOT NULL,
    owner_id bigint DEFAULT 0 NOT NULL,
    id integer DEFAULT 0 NOT NULL,
    slot integer DEFAULT 255 NOT NULL,
    name character varying(255) DEFAULT ''::character varying NOT NULL,
    create_date bigint DEFAULT 0 NOT NULL,
    playtime bigint DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_characters OWNER TO postgres;

--
-- TOC entry 260 (class 1259 OID 57033)
-- Name: player_competitive; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_competitive (
    owner_id bigint DEFAULT 0 NOT NULL,
    level integer DEFAULT 0 NOT NULL,
    points integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_competitive OWNER TO postgres;

--
-- TOC entry 261 (class 1259 OID 57042)
-- Name: player_configs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_configs (
    owner_id bigint DEFAULT 0 NOT NULL,
    configs integer DEFAULT 55 NOT NULL,
    show_blood integer DEFAULT 11 NOT NULL,
    crosshair integer DEFAULT 2 NOT NULL,
    hand_pos integer DEFAULT 0 NOT NULL,
    audio_sfx integer DEFAULT 100 NOT NULL,
    audio_bgm integer DEFAULT 50 NOT NULL,
    audio_enable integer DEFAULT 7 NOT NULL,
    sensitivity integer DEFAULT 50 NOT NULL,
    pov_size integer DEFAULT 80 NOT NULL,
    invert_mouse integer DEFAULT 0 NOT NULL,
    enable_invite integer DEFAULT 0 NOT NULL,
    enable_whisper integer DEFAULT 0 NOT NULL,
    macro_enable integer DEFAULT 31 NOT NULL,
    macro1 character varying(255) DEFAULT ''::character varying NOT NULL,
    macro2 character varying(255) DEFAULT ''::character varying NOT NULL,
    macro3 character varying(255) DEFAULT ''::character varying NOT NULL,
    macro4 character varying(255) DEFAULT ''::character varying NOT NULL,
    macro5 character varying(255) DEFAULT ''::character varying NOT NULL,
    keyboard_keys bytea DEFAULT '\x'::bytea NOT NULL,
    nations integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_configs OWNER TO postgres;

--
-- TOC entry 262 (class 1259 OID 57089)
-- Name: player_equipments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_equipments (
    owner_id bigint DEFAULT 0 NOT NULL,
    weapon_primary integer DEFAULT 103004 NOT NULL,
    weapon_secondary integer DEFAULT 202022 NOT NULL,
    weapon_melee integer DEFAULT 301012 NOT NULL,
    weapon_explosive integer DEFAULT 407001 NOT NULL,
    weapon_special integer DEFAULT 508002 NOT NULL,
    chara_red_side integer DEFAULT 601001 NOT NULL,
    chara_blue_side integer DEFAULT 602002 NOT NULL,
    dino_item_chara integer DEFAULT 1500511 NOT NULL,
    part_head integer DEFAULT 0 NOT NULL,
    part_face integer DEFAULT 0 NOT NULL,
    part_jacket integer DEFAULT 0 NOT NULL,
    part_pocket integer DEFAULT 0 NOT NULL,
    part_glove integer DEFAULT 0 NOT NULL,
    part_belt integer DEFAULT 0 NOT NULL,
    part_holster integer DEFAULT 0 NOT NULL,
    part_skin integer DEFAULT 0 NOT NULL,
    beret_item_part integer DEFAULT 0 NOT NULL,
    accesory_id integer DEFAULT 0 NOT NULL,
    spray_id integer DEFAULT 0 NOT NULL,
    namecard_id integer DEFAULT 0 NOT NULL,
    emoticon_0 integer DEFAULT 0 NOT NULL,
    emoticon_1 integer DEFAULT 0 NOT NULL,
    emoticon_2 integer DEFAULT 0 NOT NULL,
    emoticon_3 integer DEFAULT 0 NOT NULL,
    emoticon_4 integer DEFAULT 0 NOT NULL,
    emoticon_5 integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_equipments OWNER TO postgres;

--
-- TOC entry 263 (class 1259 OID 57146)
-- Name: player_events; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_events (
    owner_id bigint DEFAULT 0 NOT NULL,
    last_visit_check_day integer DEFAULT 0 NOT NULL,
    last_visit_seq_type integer DEFAULT 0 NOT NULL,
    last_visit_date bigint DEFAULT 0 NOT NULL,
    last_xmas_date bigint DEFAULT 0 NOT NULL,
    last_playtime_date bigint DEFAULT 0 NOT NULL,
    last_playtime_value integer DEFAULT 0 NOT NULL,
    last_playtime_finish integer DEFAULT 0 NOT NULL,
    last_login_date bigint DEFAULT 0 NOT NULL,
    last_quest_date bigint DEFAULT 0 NOT NULL,
    last_quest_finish integer DEFAULT 0 NOT NULL,
    current_playtime_event_id integer DEFAULT 0 NOT NULL,
    playtime_completed_levels text DEFAULT ''::text NOT NULL,
    next_visit_date integer DEFAULT 0 NOT NULL,
    last_visit_reward_day integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_events OWNER TO postgres;

--
-- TOC entry 264 (class 1259 OID 57181)
-- Name: player_friends_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.player_friends_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.player_friends_seq OWNER TO postgres;

--
-- TOC entry 265 (class 1259 OID 57182)
-- Name: player_friends; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_friends (
    object_id bigint DEFAULT nextval('public.player_friends_seq'::regclass) NOT NULL,
    owner_id bigint DEFAULT 0 NOT NULL,
    id bigint DEFAULT 0 NOT NULL,
    state integer DEFAULT 0 NOT NULL,
    removed boolean DEFAULT false NOT NULL
);


ALTER TABLE public.player_friends OWNER TO postgres;

--
-- TOC entry 266 (class 1259 OID 57195)
-- Name: player_items_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.player_items_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.player_items_seq OWNER TO postgres;

--
-- TOC entry 267 (class 1259 OID 57196)
-- Name: player_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_items (
    object_id bigint DEFAULT nextval('public.player_items_seq'::regclass) NOT NULL,
    owner_id bigint DEFAULT 0 NOT NULL,
    id integer DEFAULT 0 NOT NULL,
    name character varying(255) DEFAULT ''::character varying NOT NULL,
    count bigint DEFAULT 0 NOT NULL,
    equip integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_items OWNER TO postgres;

--
-- TOC entry 268 (class 1259 OID 57211)
-- Name: player_messages_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.player_messages_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.player_messages_seq OWNER TO postgres;

--
-- TOC entry 269 (class 1259 OID 57212)
-- Name: player_messages; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_messages (
    object_id bigint DEFAULT nextval('public.player_messages_seq'::regclass) NOT NULL,
    owner_id bigint DEFAULT 0 NOT NULL,
    sender_id bigint DEFAULT 0 NOT NULL,
    sender_name character varying(255) DEFAULT ''::character varying NOT NULL,
    clan_id integer DEFAULT 0 NOT NULL,
    clan_note integer DEFAULT 0 NOT NULL,
    text character varying(255) DEFAULT ''::character varying NOT NULL,
    type bigint DEFAULT 0 NOT NULL,
    state bigint DEFAULT 0 NOT NULL,
    expire_date bigint DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_messages OWNER TO postgres;

--
-- TOC entry 270 (class 1259 OID 57237)
-- Name: player_mission_slots; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_mission_slots (
    owner_id bigint NOT NULL,
    slot smallint NOT NULL,
    card_set_id integer NOT NULL,
    current_card integer DEFAULT 0 NOT NULL,
    progress bytea DEFAULT decode(repeat('00'::text, 40), 'hex'::text) NOT NULL,
    acquired_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT player_mission_slots_slot_check CHECK (((slot >= 0) AND (slot <= 3)))
);


ALTER TABLE public.player_mission_slots OWNER TO postgres;

--
-- TOC entry 271 (class 1259 OID 57252)
-- Name: player_missions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_missions (
    owner_id bigint DEFAULT 0 NOT NULL,
    current_mission integer DEFAULT 0 NOT NULL,
    card1 integer DEFAULT 0 NOT NULL,
    card2 integer DEFAULT 0 NOT NULL,
    card3 integer DEFAULT 0 NOT NULL,
    card4 integer DEFAULT 0 NOT NULL,
    mission1_raw bytea DEFAULT '\x'::bytea NOT NULL,
    mission2_raw bytea DEFAULT '\x'::bytea NOT NULL,
    mission3_raw bytea DEFAULT '\x'::bytea NOT NULL,
    mission4_raw bytea DEFAULT '\x'::bytea NOT NULL
);


ALTER TABLE public.player_missions OWNER TO postgres;

--
-- TOC entry 272 (class 1259 OID 57277)
-- Name: player_quickstarts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_quickstarts (
    owner_id bigint DEFAULT 0 NOT NULL,
    list0_map_id integer DEFAULT 0 NOT NULL,
    list0_map_rule integer DEFAULT 0 NOT NULL,
    list0_map_stage integer DEFAULT 0 NOT NULL,
    list0_map_type integer DEFAULT 0 NOT NULL,
    list1_map_id integer DEFAULT 0 NOT NULL,
    list1_map_rule integer DEFAULT 0 NOT NULL,
    list1_map_stage integer DEFAULT 0 NOT NULL,
    list1_map_type integer DEFAULT 0 NOT NULL,
    list2_map_id integer DEFAULT 0 NOT NULL,
    list2_map_rule integer DEFAULT 0 NOT NULL,
    list2_map_stage integer DEFAULT 0 NOT NULL,
    list2_map_type integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_quickstarts OWNER TO postgres;

--
-- TOC entry 273 (class 1259 OID 57306)
-- Name: player_reports; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_reports (
    owner_id bigint DEFAULT 0 NOT NULL,
    ticket_count integer DEFAULT 3 NOT NULL,
    reported_count integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_reports OWNER TO postgres;

--
-- TOC entry 274 (class 1259 OID 57315)
-- Name: player_rewards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_rewards (
    player_id integer NOT NULL,
    reward_id integer NOT NULL,
    claimed_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.player_rewards OWNER TO postgres;

--
-- TOC entry 275 (class 1259 OID 57321)
-- Name: player_stat_acemodes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_stat_acemodes (
    owner_id bigint DEFAULT 0 NOT NULL,
    matches integer DEFAULT 0 NOT NULL,
    match_wins integer DEFAULT 0 NOT NULL,
    match_loses integer DEFAULT 0 NOT NULL,
    kills_count integer DEFAULT 0 NOT NULL,
    deaths_count integer DEFAULT 0 NOT NULL,
    headshots_count integer DEFAULT 0 NOT NULL,
    assists_count integer DEFAULT 0 NOT NULL,
    escapes_count integer DEFAULT 0 NOT NULL,
    winstreaks_count integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_stat_acemodes OWNER TO postgres;

--
-- TOC entry 276 (class 1259 OID 57344)
-- Name: player_stat_basics; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_stat_basics (
    owner_id bigint DEFAULT 0 NOT NULL,
    matches integer DEFAULT 0 NOT NULL,
    match_wins integer DEFAULT 0 NOT NULL,
    match_loses integer DEFAULT 0 NOT NULL,
    match_draws integer DEFAULT 0 NOT NULL,
    kills_count integer DEFAULT 0 NOT NULL,
    deaths_count integer DEFAULT 0 NOT NULL,
    headshots_count integer DEFAULT 0 NOT NULL,
    assists_count integer DEFAULT 0 NOT NULL,
    escapes_count integer DEFAULT 0 NOT NULL,
    mvp_count integer DEFAULT 0 NOT NULL,
    total_matches integer DEFAULT 0 NOT NULL,
    total_kills integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_stat_basics OWNER TO postgres;

--
-- TOC entry 277 (class 1259 OID 57373)
-- Name: player_stat_battlecups; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_stat_battlecups (
    owner_id bigint DEFAULT 0 NOT NULL,
    matches integer DEFAULT 0 NOT NULL,
    match_wins integer DEFAULT 0 NOT NULL,
    match_loses integer DEFAULT 0 NOT NULL,
    kills_count integer DEFAULT 0 NOT NULL,
    deaths_count integer DEFAULT 0 NOT NULL,
    headshots_count integer DEFAULT 0 NOT NULL,
    assists_count integer DEFAULT 0 NOT NULL,
    escapes_count integer DEFAULT 0 NOT NULL,
    average_damages integer DEFAULT 0 NOT NULL,
    play_time integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_stat_battlecups OWNER TO postgres;

--
-- TOC entry 278 (class 1259 OID 57398)
-- Name: player_stat_battleroyales; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_stat_battleroyales (
    owner_id bigint DEFAULT 0 NOT NULL,
    matches integer DEFAULT 0 NOT NULL,
    match_wins integer DEFAULT 0 NOT NULL,
    match_loses integer DEFAULT 0 NOT NULL,
    kills_count integer DEFAULT 0 NOT NULL,
    deaths_count integer DEFAULT 0 NOT NULL,
    headshots_count integer DEFAULT 0 NOT NULL,
    assists_count integer DEFAULT 0 NOT NULL,
    escapes_count integer DEFAULT 0 NOT NULL,
    average_damages integer DEFAULT 0 NOT NULL,
    play_time integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_stat_battleroyales OWNER TO postgres;

--
-- TOC entry 279 (class 1259 OID 57423)
-- Name: player_stat_clans; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_stat_clans (
    owner_id bigint DEFAULT 0 NOT NULL,
    clan_matches integer DEFAULT 0 NOT NULL,
    clan_match_wins integer DEFAULT 0 NOT NULL,
    clan_match_loses integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_stat_clans OWNER TO postgres;

--
-- TOC entry 280 (class 1259 OID 57434)
-- Name: player_stat_dailies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_stat_dailies (
    owner_id bigint DEFAULT 0 NOT NULL,
    matches integer DEFAULT 0 NOT NULL,
    match_wins integer DEFAULT 0 NOT NULL,
    match_loses integer DEFAULT 0 NOT NULL,
    match_draws integer DEFAULT 0 NOT NULL,
    kills_count integer DEFAULT 0 NOT NULL,
    deaths_count integer DEFAULT 0 NOT NULL,
    headshots_count integer DEFAULT 0 NOT NULL,
    exp_gained integer DEFAULT 0 NOT NULL,
    point_gained integer DEFAULT 0 NOT NULL,
    playtime bigint DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_stat_dailies OWNER TO postgres;

--
-- TOC entry 281 (class 1259 OID 57459)
-- Name: player_stat_mercenaries; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_stat_mercenaries (
    owner_id bigint NOT NULL,
    matches integer DEFAULT 0 NOT NULL,
    match_wins integer DEFAULT 0 NOT NULL,
    match_loses integer DEFAULT 0 NOT NULL,
    drops_count integer DEFAULT 0 NOT NULL,
    kills_count integer DEFAULT 0 NOT NULL,
    deaths_count integer DEFAULT 0 NOT NULL,
    headshots_count integer DEFAULT 0 NOT NULL,
    assists_count integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_stat_mercenaries OWNER TO postgres;

--
-- TOC entry 282 (class 1259 OID 57479)
-- Name: player_stat_seasons; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_stat_seasons (
    owner_id bigint DEFAULT 0 NOT NULL,
    matches integer DEFAULT 0 NOT NULL,
    match_wins integer DEFAULT 0 NOT NULL,
    match_loses integer DEFAULT 0 NOT NULL,
    match_draws integer DEFAULT 0 NOT NULL,
    kills_count integer DEFAULT 0 NOT NULL,
    deaths_count integer DEFAULT 0 NOT NULL,
    headshots_count integer DEFAULT 0 NOT NULL,
    assists_count integer DEFAULT 0 NOT NULL,
    escapes_count integer DEFAULT 0 NOT NULL,
    mvp_count integer DEFAULT 0 NOT NULL,
    total_matches integer DEFAULT 0 NOT NULL,
    total_kills integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_stat_seasons OWNER TO postgres;

--
-- TOC entry 283 (class 1259 OID 57508)
-- Name: player_stat_weapons; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_stat_weapons (
    owner_id bigint DEFAULT 0 NOT NULL,
    assault_rifle_kills integer DEFAULT 0 NOT NULL,
    assault_rifle_deaths integer DEFAULT 0 NOT NULL,
    sub_machine_gun_kills integer DEFAULT 0 NOT NULL,
    sub_machine_gun_deaths integer DEFAULT 0 NOT NULL,
    sniper_rifle_kills integer DEFAULT 0 NOT NULL,
    sniper_rifle_deaths integer DEFAULT 0 NOT NULL,
    machine_gun_kills integer DEFAULT 0 NOT NULL,
    machine_gun_deaths integer DEFAULT 0 NOT NULL,
    shot_gun_kills integer DEFAULT 0 NOT NULL,
    shot_gun_deaths integer DEFAULT 0 NOT NULL,
    shield_kills integer DEFAULT 0 NOT NULL,
    shield_deaths integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_stat_weapons OWNER TO postgres;

--
-- TOC entry 284 (class 1259 OID 57537)
-- Name: player_titles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_titles (
    owner_id bigint DEFAULT 0 NOT NULL,
    equip_slot1 integer DEFAULT 0 NOT NULL,
    equip_slot2 integer DEFAULT 0 NOT NULL,
    equip_slot3 integer DEFAULT 0 NOT NULL,
    flags bigint DEFAULT 0 NOT NULL,
    slots integer DEFAULT 1 NOT NULL
);


ALTER TABLE public.player_titles OWNER TO postgres;

--
-- TOC entry 285 (class 1259 OID 57552)
-- Name: player_vip; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.player_vip (
    owner_id bigint DEFAULT 0 NOT NULL,
    registered_ip character varying(32) DEFAULT ''::character varying NOT NULL,
    last_benefit character varying(255) DEFAULT ''::character varying NOT NULL,
    expirate bigint DEFAULT 0 NOT NULL
);


ALTER TABLE public.player_vip OWNER TO postgres;

--
-- TOC entry 286 (class 1259 OID 57563)
-- Name: rewards_reward_id_seq1; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.rewards_reward_id_seq1
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.rewards_reward_id_seq1 OWNER TO postgres;

--
-- TOC entry 287 (class 1259 OID 57564)
-- Name: rewards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rewards (
    reward_id integer DEFAULT nextval('public.rewards_reward_id_seq1'::regclass) NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    image_url text,
    duration integer,
    count integer DEFAULT 1,
    equip integer DEFAULT 0,
    active boolean DEFAULT true,
    created_at timestamp(6) without time zone DEFAULT CURRENT_TIMESTAMP,
    item_id integer
);


ALTER TABLE public.rewards OWNER TO postgres;

--
-- TOC entry 288 (class 1259 OID 57576)
-- Name: system_access_levels; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_access_levels (
    key integer NOT NULL,
    name text NOT NULL,
    description text,
    fake_rank integer DEFAULT 255 NOT NULL
);


ALTER TABLE public.system_access_levels OWNER TO postgres;

--
-- TOC entry 289 (class 1259 OID 57585)
-- Name: system_access_rights; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_access_rights (
    level_key integer NOT NULL,
    permission_key integer NOT NULL
);


ALTER TABLE public.system_access_rights OWNER TO postgres;

--
-- TOC entry 290 (class 1259 OID 57590)
-- Name: system_battle_box_rewards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_battle_box_rewards (
    coupon_id integer NOT NULL,
    seq integer NOT NULL,
    good_id integer NOT NULL,
    percent integer NOT NULL
);


ALTER TABLE public.system_battle_box_rewards OWNER TO postgres;

--
-- TOC entry 291 (class 1259 OID 57597)
-- Name: system_battle_boxes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_battle_boxes (
    coupon_id integer NOT NULL,
    require_tags integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_battle_boxes OWNER TO postgres;

--
-- TOC entry 292 (class 1259 OID 57603)
-- Name: system_battle_reward_goods; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_battle_reward_goods (
    reward_type text NOT NULL,
    slot_index integer NOT NULL,
    good_id integer NOT NULL
);


ALTER TABLE public.system_battle_reward_goods OWNER TO postgres;

--
-- TOC entry 293 (class 1259 OID 57611)
-- Name: system_battle_rewards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_battle_rewards (
    reward_type text NOT NULL,
    slot_count integer DEFAULT 0 NOT NULL,
    percentage integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_battle_rewards OWNER TO postgres;

--
-- TOC entry 294 (class 1259 OID 57621)
-- Name: system_battlepass_cards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_battlepass_cards (
    season_id integer NOT NULL,
    card_number integer NOT NULL,
    required_exp integer DEFAULT 0 NOT NULL,
    normal_card integer DEFAULT 0 NOT NULL,
    premium_card_a integer DEFAULT 0 NOT NULL,
    premium_card_b integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_battlepass_cards OWNER TO postgres;

--
-- TOC entry 295 (class 1259 OID 57634)
-- Name: system_battlepass_seasons; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_battlepass_seasons (
    season_id integer NOT NULL,
    name character varying(64) DEFAULT ''::character varying NOT NULL,
    description character varying(255) DEFAULT ''::character varying NOT NULL,
    enabled integer DEFAULT 0 NOT NULL,
    enabled_for_free boolean DEFAULT true NOT NULL,
    enabled_for_premium boolean DEFAULT true NOT NULL,
    price bigint DEFAULT 0 NOT NULL,
    start_date bigint DEFAULT 0 NOT NULL,
    end_date bigint DEFAULT 0 NOT NULL,
    max_daily_points integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_battlepass_seasons OWNER TO postgres;

--
-- TOC entry 296 (class 1259 OID 57656)
-- Name: system_channels; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_channels (
    server_id integer NOT NULL,
    id integer NOT NULL,
    type text DEFAULT 'Public'::text NOT NULL,
    max_rooms integer DEFAULT 20 NOT NULL,
    exp_bonus integer DEFAULT 100 NOT NULL,
    gold_bonus integer DEFAULT 1000 NOT NULL,
    cash_bonus integer DEFAULT 10 NOT NULL,
    password text
);


ALTER TABLE public.system_channels OWNER TO postgres;

--
-- TOC entry 297 (class 1259 OID 57673)
-- Name: system_clan_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.system_clan_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.system_clan_seq OWNER TO postgres;

--
-- TOC entry 298 (class 1259 OID 57674)
-- Name: system_clan; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_clan (
    id integer DEFAULT nextval('public.system_clan_seq'::regclass) NOT NULL,
    name character varying(32) DEFAULT ''::character varying NOT NULL,
    name_color integer DEFAULT 0 NOT NULL,
    owner_id bigint DEFAULT 0 NOT NULL,
    rank integer DEFAULT 0 NOT NULL,
    exp integer DEFAULT 0 NOT NULL,
    point integer DEFAULT 5000 NOT NULL,
    logo bigint DEFAULT 0 NOT NULL,
    info character varying(255) DEFAULT ''::character varying NOT NULL,
    news character varying(255) DEFAULT ''::character varying NOT NULL,
    create_date bigint DEFAULT 0 NOT NULL,
    authority integer DEFAULT 0 NOT NULL,
    rank_limit integer DEFAULT 0 NOT NULL,
    min_age_limit integer DEFAULT 0 NOT NULL,
    max_age_limit integer DEFAULT 0 NOT NULL,
    join_permission integer DEFAULT 0 NOT NULL,
    matches integer DEFAULT 0 NOT NULL,
    match_wins integer DEFAULT 0 NOT NULL,
    match_loses integer DEFAULT 0 NOT NULL,
    max_players integer DEFAULT 50 NOT NULL,
    effects integer DEFAULT 0 NOT NULL,
    best_exp character varying(255) DEFAULT ''::character varying NOT NULL,
    best_participants character varying(255) DEFAULT ''::character varying NOT NULL,
    best_wins character varying(255) DEFAULT ''::character varying NOT NULL,
    best_kills character varying(255) DEFAULT ''::character varying NOT NULL,
    best_headshots character varying(255) DEFAULT ''::character varying NOT NULL
);


ALTER TABLE public.system_clan OWNER TO postgres;

--
-- TOC entry 299 (class 1259 OID 57731)
-- Name: system_clan_invites_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.system_clan_invites_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.system_clan_invites_seq OWNER TO postgres;

--
-- TOC entry 300 (class 1259 OID 57732)
-- Name: system_clan_invites; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_clan_invites (
    object_id bigint DEFAULT nextval('public.system_clan_invites_seq'::regclass) NOT NULL,
    clan_id integer DEFAULT 0 NOT NULL,
    player_id bigint DEFAULT 0 NOT NULL,
    invite_date bigint DEFAULT 0 NOT NULL,
    text character varying(255) DEFAULT ''::character varying NOT NULL
);


ALTER TABLE public.system_clan_invites OWNER TO postgres;

--
-- TOC entry 301 (class 1259 OID 57745)
-- Name: system_clan_ranks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_clan_ranks (
    id integer NOT NULL,
    title text DEFAULT ''::text NOT NULL,
    on_next_level integer DEFAULT 0 NOT NULL,
    on_all_exp integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_clan_ranks OWNER TO postgres;

--
-- TOC entry 302 (class 1259 OID 57757)
-- Name: system_competitive_ranks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_competitive_ranks (
    id integer NOT NULL,
    tourney_level integer DEFAULT 0 NOT NULL,
    points integer DEFAULT 0 NOT NULL,
    name text DEFAULT ''::text NOT NULL
);


ALTER TABLE public.system_competitive_ranks OWNER TO postgres;

--
-- TOC entry 303 (class 1259 OID 57769)
-- Name: system_coupon_effects; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_coupon_effects (
    item_id integer NOT NULL,
    effect_flag text NOT NULL
);


ALTER TABLE public.system_coupon_effects OWNER TO postgres;

--
-- TOC entry 304 (class 1259 OID 57776)
-- Name: system_direct_libraries; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_direct_libraries (
    seq integer NOT NULL,
    name character varying(64) DEFAULT ''::character varying NOT NULL,
    md5 character varying(32) NOT NULL
);


ALTER TABLE public.system_direct_libraries OWNER TO postgres;

--
-- TOC entry 305 (class 1259 OID 57783)
-- Name: system_event_boost; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_event_boost (
    id integer NOT NULL,
    begin_date bigint DEFAULT 0 NOT NULL,
    ended_date bigint DEFAULT 0 NOT NULL,
    boost_type text DEFAULT 'None'::text NOT NULL,
    boost_value integer DEFAULT 0 NOT NULL,
    bonus_exp integer DEFAULT 0 NOT NULL,
    bonus_gold integer DEFAULT 0 NOT NULL,
    percent integer DEFAULT 0 NOT NULL,
    name text DEFAULT ''::text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    period boolean DEFAULT false NOT NULL,
    priority boolean DEFAULT false NOT NULL,
    subtitle text DEFAULT ''::text NOT NULL,
    image smallint DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_event_boost OWNER TO postgres;

--
-- TOC entry 306 (class 1259 OID 57815)
-- Name: system_event_login; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_event_login (
    id integer NOT NULL,
    begin_date bigint DEFAULT 0 NOT NULL,
    ended_date bigint DEFAULT 0 NOT NULL,
    name text DEFAULT ''::text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    period boolean DEFAULT false NOT NULL,
    priority boolean DEFAULT false NOT NULL,
    subtitle text DEFAULT ''::text NOT NULL,
    image smallint DEFAULT 1 NOT NULL
);


ALTER TABLE public.system_event_login OWNER TO postgres;

--
-- TOC entry 307 (class 1259 OID 57837)
-- Name: system_event_login_rewards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_event_login_rewards (
    event_id integer NOT NULL,
    ordinal integer NOT NULL,
    good_id integer NOT NULL
);


ALTER TABLE public.system_event_login_rewards OWNER TO postgres;

--
-- TOC entry 308 (class 1259 OID 57843)
-- Name: system_event_quest; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_event_quest (
    id integer NOT NULL,
    begin_date bigint DEFAULT 0 NOT NULL,
    ended_date bigint DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_event_quest OWNER TO postgres;

--
-- TOC entry 309 (class 1259 OID 57851)
-- Name: system_event_rankup; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_event_rankup (
    id integer NOT NULL,
    begin_date bigint DEFAULT 0 NOT NULL,
    ended_date bigint DEFAULT 0 NOT NULL,
    name text DEFAULT ''::text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    period boolean DEFAULT false NOT NULL,
    priority boolean DEFAULT false NOT NULL,
    subtitle text DEFAULT ''::text NOT NULL,
    image smallint DEFAULT 1 NOT NULL
);


ALTER TABLE public.system_event_rankup OWNER TO postgres;

--
-- TOC entry 310 (class 1259 OID 57873)
-- Name: system_event_rankup_bonuses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_event_rankup_bonuses (
    event_id integer NOT NULL,
    rank_id integer NOT NULL,
    bonus_exp integer DEFAULT 0 NOT NULL,
    bonus_point integer DEFAULT 0 NOT NULL,
    percent integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_event_rankup_bonuses OWNER TO postgres;

--
-- TOC entry 311 (class 1259 OID 57884)
-- Name: system_event_visit; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_event_visit (
    id integer NOT NULL,
    begin_date bigint DEFAULT 0 NOT NULL,
    ended_date bigint DEFAULT 0 NOT NULL,
    title text DEFAULT ''::text NOT NULL,
    check_days integer DEFAULT 31 NOT NULL
);


ALTER TABLE public.system_event_visit OWNER TO postgres;

--
-- TOC entry 312 (class 1259 OID 57898)
-- Name: system_event_visit_boxes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_event_visit_boxes (
    event_id integer NOT NULL,
    day integer NOT NULL,
    good_id_1 integer DEFAULT 0 NOT NULL,
    good_id_2 integer DEFAULT 0 NOT NULL,
    is_both boolean DEFAULT false NOT NULL
);


ALTER TABLE public.system_event_visit_boxes OWNER TO postgres;

--
-- TOC entry 313 (class 1259 OID 57909)
-- Name: system_event_xmas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_event_xmas (
    id integer NOT NULL,
    begin_date bigint DEFAULT 0 NOT NULL,
    ended_date bigint DEFAULT 0 NOT NULL,
    good_id integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_event_xmas OWNER TO postgres;

--
-- TOC entry 314 (class 1259 OID 57919)
-- Name: system_events_visit_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.system_events_visit_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.system_events_visit_seq OWNER TO postgres;

--
-- TOC entry 315 (class 1259 OID 57920)
-- Name: system_game_rule_bans; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_game_rule_bans (
    rule_id integer NOT NULL,
    ordinal integer NOT NULL,
    filter text NOT NULL
);


ALTER TABLE public.system_game_rule_bans OWNER TO postgres;

--
-- TOC entry 316 (class 1259 OID 57928)
-- Name: system_game_rules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_game_rules (
    id integer NOT NULL,
    name text NOT NULL
);


ALTER TABLE public.system_game_rules OWNER TO postgres;

--
-- TOC entry 317 (class 1259 OID 57935)
-- Name: system_internet_cafe_bonuses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_internet_cafe_bonuses (
    id integer NOT NULL,
    basic_exp integer DEFAULT 0 NOT NULL,
    basic_gold integer DEFAULT 0 NOT NULL,
    premium_exp integer DEFAULT 0 NOT NULL,
    premium_gold integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_internet_cafe_bonuses OWNER TO postgres;

--
-- TOC entry 318 (class 1259 OID 57947)
-- Name: system_item_statistics; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_item_statistics (
    seq integer NOT NULL,
    item_id integer NOT NULL,
    name character varying(128) DEFAULT ''::character varying NOT NULL,
    bullet_loaded integer DEFAULT 0 NOT NULL,
    bullet_total integer DEFAULT 0 NOT NULL,
    damage integer DEFAULT 0 NOT NULL,
    fire_delay real DEFAULT 0 NOT NULL,
    helmet_penetrate integer DEFAULT 0 NOT NULL,
    range real DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_item_statistics OWNER TO postgres;

--
-- TOC entry 319 (class 1259 OID 57966)
-- Name: system_map_matches; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_map_matches (
    seq integer NOT NULL,
    mode_id integer NOT NULL,
    mode_name character varying(64) DEFAULT ''::character varying NOT NULL,
    map_id integer NOT NULL,
    map_limit integer DEFAULT 0 NOT NULL,
    tag integer DEFAULT 0 NOT NULL,
    name character varying(64) DEFAULT ''::character varying NOT NULL
);


ALTER TABLE public.system_map_matches OWNER TO postgres;

--
-- TOC entry 320 (class 1259 OID 57980)
-- Name: system_map_rules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_map_rules (
    seq integer NOT NULL,
    mode_id integer NOT NULL,
    rule integer DEFAULT 0 NOT NULL,
    stage_options integer DEFAULT 0 NOT NULL,
    conditions integer DEFAULT 0 NOT NULL,
    name character varying(64) DEFAULT ''::character varying NOT NULL
);


ALTER TABLE public.system_map_rules OWNER TO postgres;

--
-- TOC entry 321 (class 1259 OID 57993)
-- Name: system_mission_awards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_mission_awards (
    id integer NOT NULL,
    master_medal integer DEFAULT 0 NOT NULL,
    exp integer DEFAULT 0 NOT NULL,
    gold integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_mission_awards OWNER TO postgres;

--
-- TOC entry 322 (class 1259 OID 58003)
-- Name: system_mission_stores; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_mission_stores (
    id integer NOT NULL,
    item_id integer DEFAULT 0 NOT NULL,
    enabled boolean DEFAULT false NOT NULL
);


ALTER TABLE public.system_mission_stores OWNER TO postgres;

--
-- TOC entry 323 (class 1259 OID 58011)
-- Name: system_mission_stream_rewards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_mission_stream_rewards (
    mission_id integer NOT NULL,
    record_idx integer NOT NULL,
    price bigint DEFAULT 0 NOT NULL,
    point bigint DEFAULT 0 NOT NULL,
    medals bigint DEFAULT 0 NOT NULL,
    good_id_1 bigint DEFAULT 0 NOT NULL,
    good_count_1 bigint DEFAULT 0 NOT NULL,
    good_id_2 bigint DEFAULT 0 NOT NULL,
    good_count_2 bigint DEFAULT 0 NOT NULL,
    good_id_3 bigint DEFAULT 0 NOT NULL,
    good_count_3 bigint DEFAULT 0 NOT NULL,
    good_id_4 bigint DEFAULT 0 NOT NULL,
    good_count_4 bigint DEFAULT 0 NOT NULL,
    good_id_5 bigint DEFAULT 0 NOT NULL,
    good_count_5 bigint DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_mission_stream_rewards OWNER TO postgres;

--
-- TOC entry 324 (class 1259 OID 58042)
-- Name: system_mission_stream_tasks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_mission_stream_tasks (
    mission_id integer NOT NULL,
    card_idx integer NOT NULL,
    task_idx integer NOT NULL,
    req_type integer DEFAULT 0 NOT NULL,
    task_type integer DEFAULT 0 NOT NULL,
    limit_count integer DEFAULT 0 NOT NULL,
    weapon_series integer DEFAULT 0 NOT NULL,
    flag6 integer DEFAULT 0 NOT NULL,
    map_id bigint DEFAULT 0 NOT NULL,
    extra1 bigint DEFAULT 0 NOT NULL,
    extra2 bigint DEFAULT 0 NOT NULL,
    extra3 bigint DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_mission_stream_tasks OWNER TO postgres;

--
-- TOC entry 325 (class 1259 OID 58066)
-- Name: system_mission_streams; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_mission_streams (
    mission_id integer NOT NULL,
    name character varying(64) NOT NULL,
    description character varying(128) DEFAULT ''::character varying NOT NULL,
    enabled boolean DEFAULT true NOT NULL
);


ALTER TABLE public.system_mission_streams OWNER TO postgres;

--
-- TOC entry 326 (class 1259 OID 58075)
-- Name: system_pc_cafe_rewards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_pc_cafe_rewards (
    cafe_type character varying(16) NOT NULL,
    seq integer NOT NULL,
    item_id integer NOT NULL,
    name character varying(128) DEFAULT ''::character varying NOT NULL
);


ALTER TABLE public.system_pc_cafe_rewards OWNER TO postgres;

--
-- TOC entry 327 (class 1259 OID 58083)
-- Name: system_pc_cafes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_pc_cafes (
    cafe_type character varying(16) NOT NULL,
    exp_up integer DEFAULT 0 NOT NULL,
    point_up integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_pc_cafes OWNER TO postgres;

--
-- TOC entry 328 (class 1259 OID 58091)
-- Name: system_permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_permissions (
    key integer NOT NULL,
    name text NOT NULL,
    description text
);


ALTER TABLE public.system_permissions OWNER TO postgres;

--
-- TOC entry 329 (class 1259 OID 58098)
-- Name: system_player_rank_rewards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_player_rank_rewards (
    rank_id integer NOT NULL,
    ordinal integer NOT NULL,
    good_id integer NOT NULL
);


ALTER TABLE public.system_player_rank_rewards OWNER TO postgres;

--
-- TOC entry 330 (class 1259 OID 58104)
-- Name: system_player_ranks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_player_ranks (
    id integer NOT NULL,
    title text DEFAULT ''::text NOT NULL,
    on_next_level integer DEFAULT 0 NOT NULL,
    on_gold_up integer DEFAULT 0 NOT NULL,
    on_all_exp integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_player_ranks OWNER TO postgres;

--
-- TOC entry 331 (class 1259 OID 58118)
-- Name: system_random_box_rewards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_random_box_rewards (
    box_id integer NOT NULL,
    seq integer NOT NULL,
    idx integer NOT NULL,
    good_id integer NOT NULL,
    percent integer NOT NULL,
    is_special boolean DEFAULT false NOT NULL
);


ALTER TABLE public.system_random_box_rewards OWNER TO postgres;

--
-- TOC entry 332 (class 1259 OID 58128)
-- Name: system_random_boxes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_random_boxes (
    box_id integer NOT NULL,
    items_count integer DEFAULT 0 NOT NULL,
    description text
);


ALTER TABLE public.system_random_boxes OWNER TO postgres;

--
-- TOC entry 333 (class 1259 OID 58136)
-- Name: system_redeem_code_rewards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_redeem_code_rewards (
    token text NOT NULL,
    type text NOT NULL,
    ordinal integer NOT NULL,
    good_id integer NOT NULL
);


ALTER TABLE public.system_redeem_code_rewards OWNER TO postgres;

--
-- TOC entry 334 (class 1259 OID 58145)
-- Name: system_redeem_codes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_redeem_codes (
    token text NOT NULL,
    type text NOT NULL,
    ticket_count bigint DEFAULT 0 NOT NULL,
    player_ration bigint DEFAULT 1 NOT NULL,
    gold_reward integer DEFAULT 0 NOT NULL,
    cash_reward integer DEFAULT 0 NOT NULL,
    tags_reward integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_redeem_codes OWNER TO postgres;

--
-- TOC entry 335 (class 1259 OID 58162)
-- Name: system_rules_room; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_rules_room (
    item_id integer NOT NULL,
    item_name character varying(50) NOT NULL,
    latam boolean DEFAULT true NOT NULL,
    torneo boolean DEFAULT true NOT NULL,
    ic boolean DEFAULT true NOT NULL,
    ligacuchillera boolean DEFAULT true NOT NULL,
    evento1 boolean DEFAULT true NOT NULL,
    evento2 boolean DEFAULT true NOT NULL,
    evento3 boolean DEFAULT true NOT NULL
);


ALTER TABLE public.system_rules_room OWNER TO postgres;

--
-- TOC entry 336 (class 1259 OID 58181)
-- Name: system_servers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_servers (
    id integer NOT NULL,
    state boolean DEFAULT false NOT NULL,
    host text NOT NULL,
    port integer NOT NULL,
    type text DEFAULT 'Public'::text NOT NULL,
    is_mobile boolean DEFAULT false NOT NULL,
    max_players integer DEFAULT 2000 NOT NULL,
    channel_players integer DEFAULT 180 NOT NULL,
    gateway text DEFAULT ''::text NOT NULL,
    name text DEFAULT ''::text NOT NULL,
    category text DEFAULT ''::text NOT NULL
);


ALTER TABLE public.system_servers OWNER TO postgres;

--
-- TOC entry 337 (class 1259 OID 58205)
-- Name: system_shop; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_shop (
    item_id integer DEFAULT 0 NOT NULL,
    item_name character varying(255) DEFAULT ''::character varying NOT NULL,
    item_consume integer DEFAULT 0 NOT NULL,
    "Item_count_list" character varying(255) DEFAULT ''::character varying NOT NULL,
    price_cash_list character varying(255) DEFAULT ''::character varying NOT NULL,
    price_gold_list character varying(255) DEFAULT ''::character varying NOT NULL,
    title_requi integer DEFAULT 0 NOT NULL,
    shop_tag integer DEFAULT 0 NOT NULL,
    item_visible boolean DEFAULT true NOT NULL,
    discount_percent integer DEFAULT 0 NOT NULL,
    count_limited integer DEFAULT 0 NOT NULL,
    start_date bigint DEFAULT 0 NOT NULL,
    end_date bigint DEFAULT 0 NOT NULL,
    sale_type integer DEFAULT 2 NOT NULL,
    variant_code_list character varying DEFAULT ''::character varying NOT NULL
);


ALTER TABLE public.system_shop OWNER TO postgres;

--
-- TOC entry 338 (class 1259 OID 58240)
-- Name: system_shop_effects; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_shop_effects (
    coupon_id integer DEFAULT 0 NOT NULL,
    coupon_name character varying(64) DEFAULT ''::character varying NOT NULL,
    coupon_count_day_list character varying(255) DEFAULT ''::character varying NOT NULL,
    price_cash_list character varying(255) DEFAULT ''::character varying NOT NULL,
    price_gold_list character varying(255) DEFAULT ''::character varying NOT NULL,
    shop_tag integer DEFAULT 0 NOT NULL,
    coupon_visible boolean DEFAULT true NOT NULL,
    discount_percent integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_shop_effects OWNER TO postgres;

--
-- TOC entry 339 (class 1259 OID 58261)
-- Name: system_shop_limited; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_shop_limited (
    id integer NOT NULL,
    item_id integer NOT NULL,
    variant_index integer DEFAULT 0 NOT NULL,
    start_date bigint DEFAULT 0 NOT NULL,
    end_date bigint DEFAULT 0 NOT NULL,
    enabled boolean DEFAULT true NOT NULL
);


ALTER TABLE public.system_shop_limited OWNER TO postgres;

--
-- TOC entry 340 (class 1259 OID 58274)
-- Name: system_shop_limited_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.system_shop_limited_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.system_shop_limited_id_seq OWNER TO postgres;

--
-- TOC entry 6410 (class 0 OID 0)
-- Dependencies: 340
-- Name: system_shop_limited_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.system_shop_limited_id_seq OWNED BY public.system_shop_limited.id;


--
-- TOC entry 341 (class 1259 OID 58275)
-- Name: system_shop_repair; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_shop_repair (
    item_id integer DEFAULT 0 NOT NULL,
    price_cash integer DEFAULT 0 NOT NULL,
    price_gold integer DEFAULT 0 NOT NULL,
    quantity integer DEFAULT 0 NOT NULL,
    repairable boolean DEFAULT false NOT NULL
);


ALTER TABLE public.system_shop_repair OWNER TO postgres;

--
-- TOC entry 342 (class 1259 OID 58288)
-- Name: system_shop_sets; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_shop_sets (
    id integer DEFAULT 0 NOT NULL,
    name character varying(32) DEFAULT ''::character varying NOT NULL,
    visible boolean DEFAULT true NOT NULL
);


ALTER TABLE public.system_shop_sets OWNER TO postgres;

--
-- TOC entry 343 (class 1259 OID 58297)
-- Name: system_sync_endpoints; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_sync_endpoints (
    remote_port integer NOT NULL,
    host text NOT NULL,
    port integer NOT NULL
);


ALTER TABLE public.system_sync_endpoints OWNER TO postgres;

--
-- TOC entry 344 (class 1259 OID 58305)
-- Name: system_template_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_template_items (
    kind character varying(16) NOT NULL,
    seq integer NOT NULL,
    item_id integer NOT NULL,
    name character varying(128) DEFAULT ''::character varying NOT NULL,
    item_count bigint DEFAULT 1 NOT NULL
);


ALTER TABLE public.system_template_items OWNER TO postgres;

--
-- TOC entry 345 (class 1259 OID 58315)
-- Name: system_title_awards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_title_awards (
    title_id integer NOT NULL,
    ordinal integer NOT NULL,
    item_id integer NOT NULL,
    item_count bigint DEFAULT 1 NOT NULL,
    equip_type integer DEFAULT 0 NOT NULL,
    item_name text
);


ALTER TABLE public.system_title_awards OWNER TO postgres;

--
-- TOC entry 346 (class 1259 OID 58327)
-- Name: system_titles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_titles (
    id integer NOT NULL,
    class_id integer DEFAULT 0 NOT NULL,
    ribbon integer DEFAULT 0 NOT NULL,
    ensign integer DEFAULT 0 NOT NULL,
    medal integer DEFAULT 0 NOT NULL,
    master_medal integer DEFAULT 0 NOT NULL,
    rank integer DEFAULT 0 NOT NULL,
    slot integer DEFAULT 0 NOT NULL,
    req_title_1 integer DEFAULT 0 NOT NULL,
    req_title_2 integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.system_titles OWNER TO postgres;

--
-- TOC entry 347 (class 1259 OID 58349)
-- Name: web_adminpanel_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.web_adminpanel_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.web_adminpanel_id_seq OWNER TO postgres;

--
-- TOC entry 348 (class 1259 OID 58350)
-- Name: web_adminpanel_log; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_adminpanel_log (
    id integer DEFAULT nextval('public.web_adminpanel_id_seq'::regclass) NOT NULL,
    description text,
    category character varying(255),
    date character varying,
    ip_address character varying(255)
);


ALTER TABLE public.web_adminpanel_log OWNER TO postgres;

--
-- TOC entry 349 (class 1259 OID 58357)
-- Name: web_config; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_config (
    id character varying(255),
    token character varying(255),
    login character varying(255),
    open character varying(255),
    "txtUsername" character varying(255),
    tk character varying(255),
    "txtPassword" character varying(255),
    password character varying(255),
    registro character varying(255),
    banido character varying(255)
);


ALTER TABLE public.web_config OWNER TO postgres;

--
-- TOC entry 350 (class 1259 OID 58362)
-- Name: web_history_topup; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_history_topup (
    truemoney_pin character varying(255),
    player_id integer,
    amount character varying(255)
);


ALTER TABLE public.web_history_topup OWNER TO postgres;

--
-- TOC entry 351 (class 1259 OID 58367)
-- Name: web_log_registros; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_log_registros (
    mac character varying(255),
    login character varying(255)
);


ALTER TABLE public.web_log_registros OWNER TO postgres;

--
-- TOC entry 352 (class 1259 OID 58372)
-- Name: web_news_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.web_news_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.web_news_id_seq OWNER TO postgres;

--
-- TOC entry 353 (class 1259 OID 58373)
-- Name: web_news; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_news (
    id integer DEFAULT nextval('public.web_news_id_seq'::regclass) NOT NULL,
    news_title character varying(255),
    news_date date,
    news_description text,
    news_img character varying(255),
    news_sub_title character varying(255),
    news_badge character varying(255),
    news_description1 text,
    news_description2 text,
    news_sub_title1 character varying(255),
    news_active_class character varying(255),
    news_img_home character varying(255)
);


ALTER TABLE public.web_news OWNER TO postgres;

--
-- TOC entry 354 (class 1259 OID 58380)
-- Name: web_post_log_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.web_post_log_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.web_post_log_seq OWNER TO postgres;

--
-- TOC entry 355 (class 1259 OID 58381)
-- Name: web_promotion_log; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_promotion_log (
    player_id integer NOT NULL
);


ALTER TABLE public.web_promotion_log OWNER TO postgres;

--
-- TOC entry 356 (class 1259 OID 58385)
-- Name: web_quickslide_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.web_quickslide_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 999999999
    CACHE 1;


ALTER SEQUENCE public.web_quickslide_id_seq OWNER TO postgres;

--
-- TOC entry 357 (class 1259 OID 58386)
-- Name: web_quickslide; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_quickslide (
    id integer DEFAULT nextval('public.web_quickslide_id_seq'::regclass) NOT NULL,
    quickslide_title character varying(255),
    quickslide_description text,
    quickslide_img character varying(255),
    quickslide_date date
);


ALTER TABLE public.web_quickslide OWNER TO postgres;

--
-- TOC entry 358 (class 1259 OID 58393)
-- Name: web_rankinfo_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.web_rankinfo_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 99
    CACHE 1;


ALTER SEQUENCE public.web_rankinfo_id_seq OWNER TO postgres;

--
-- TOC entry 359 (class 1259 OID 58394)
-- Name: web_rankinfo; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_rankinfo (
    id integer DEFAULT nextval('public.web_rankinfo_id_seq'::regclass) NOT NULL,
    rank character varying(255),
    rank_name character varying(255) DEFAULT 0,
    expend character varying(255) DEFAULT 0
);


ALTER TABLE public.web_rankinfo OWNER TO postgres;

--
-- TOC entry 360 (class 1259 OID 58403)
-- Name: web_rcon_config; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_rcon_config (
    ip_address character varying(255),
    port integer,
    password character varying(255)
);


ALTER TABLE public.web_rcon_config OWNER TO postgres;

--
-- TOC entry 361 (class 1259 OID 58408)
-- Name: web_rcon_logger; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_rcon_logger (
    id bigint DEFAULT nextval('public.web_post_log_seq'::regclass) NOT NULL,
    log character varying(255),
    created_at timestamp(0) without time zone DEFAULT now()
);


ALTER TABLE public.web_rcon_logger OWNER TO postgres;

--
-- TOC entry 362 (class 1259 OID 58414)
-- Name: web_rcon_respone; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_rcon_respone (
    config_id bigint DEFAULT 1 NOT NULL,
    text character varying(255),
    created_at timestamp(0) without time zone DEFAULT now()
);


ALTER TABLE public.web_rcon_respone OWNER TO postgres;

--
-- TOC entry 363 (class 1259 OID 58420)
-- Name: web_rcon_token; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_rcon_token (
    token character varying(255)
);


ALTER TABLE public.web_rcon_token OWNER TO postgres;

--
-- TOC entry 364 (class 1259 OID 58423)
-- Name: web_recharge_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.web_recharge_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 999999999
    CACHE 1;


ALTER SEQUENCE public.web_recharge_id_seq OWNER TO postgres;

--
-- TOC entry 365 (class 1259 OID 58424)
-- Name: web_recharge; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_recharge (
    id integer DEFAULT nextval('public.web_recharge_id_seq'::regclass) NOT NULL,
    recharge_title character varying(255) NOT NULL,
    recharge_description text NOT NULL,
    recharge_amount character varying(255) NOT NULL,
    recharge_prize_1 character varying(255),
    recharge_prize_2 character varying(255),
    recharge_prize_3 character varying(255),
    recharge_prize_4 character varying(255),
    recharge_prize_5 character varying(255),
    recharge_prize_6 character varying(255),
    recharge_prize_7 character varying(255),
    recharge_prize_8 character varying(255),
    recharge_prize_9 character varying(255),
    recharge_prize_10 character varying(255)
);


ALTER TABLE public.web_recharge OWNER TO postgres;

--
-- TOC entry 366 (class 1259 OID 58434)
-- Name: web_report_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.web_report_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.web_report_id_seq OWNER TO postgres;

--
-- TOC entry 367 (class 1259 OID 58435)
-- Name: web_report; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_report (
    id integer DEFAULT nextval('public.web_report_id_seq'::regclass) NOT NULL,
    report_title text NOT NULL,
    report_description text NOT NULL,
    report_proof character varying(255) NOT NULL,
    player_name character varying(255) NOT NULL,
    date character varying(255) NOT NULL,
    status character varying(255) NOT NULL
);


ALTER TABLE public.web_report OWNER TO postgres;

--
-- TOC entry 368 (class 1259 OID 58448)
-- Name: web_session; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_session (
    token character varying(255),
    venc character varying(255),
    accounts character varying(255),
    addr character varying(255)
);


ALTER TABLE public.web_session OWNER TO postgres;

--
-- TOC entry 5292 (class 2604 OID 58453)
-- Name: anticheat_detections id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anticheat_detections ALTER COLUMN id SET DEFAULT nextval('public.anticheat_detections_id_seq'::regclass);


--
-- TOC entry 5294 (class 2604 OID 58454)
-- Name: anticheat_dlls id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anticheat_dlls ALTER COLUMN id SET DEFAULT nextval('public.anticheat_dlls_id_seq'::regclass);


--
-- TOC entry 5296 (class 2604 OID 58455)
-- Name: anticheat_processes id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anticheat_processes ALTER COLUMN id SET DEFAULT nextval('public.anticheat_processes_id_seq'::regclass);


--
-- TOC entry 5298 (class 2604 OID 58456)
-- Name: auth_tokens token_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.auth_tokens ALTER COLUMN token_id SET DEFAULT nextval('public.auth_tokens_token_id_seq'::regclass);


--
-- TOC entry 5300 (class 2604 OID 58457)
-- Name: banned_hwid id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.banned_hwid ALTER COLUMN id SET DEFAULT nextval('public.banned_hwid_id_seq'::regclass);


--
-- TOC entry 5318 (class 2604 OID 58458)
-- Name: base_ban_hwid id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.base_ban_hwid ALTER COLUMN id SET DEFAULT nextval('public.base_ban_hwid_id_seq'::regclass);


--
-- TOC entry 5338 (class 2604 OID 58459)
-- Name: bug_reports id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bug_reports ALTER COLUMN id SET DEFAULT nextval('public.bug_reports_id_seq'::regclass);


--
-- TOC entry 5340 (class 2604 OID 58460)
-- Name: events id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.events ALTER COLUMN id SET DEFAULT nextval('public.events_id_seq'::regclass);


--
-- TOC entry 5345 (class 2604 OID 58461)
-- Name: launcher_access id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.launcher_access ALTER COLUMN id SET DEFAULT nextval('public.launcher_access_id_seq'::regclass);


--
-- TOC entry 5347 (class 2604 OID 58462)
-- Name: macro_suspects id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.macro_suspects ALTER COLUMN id SET DEFAULT nextval('public.macro_suspects_id_seq'::regclass);


--
-- TOC entry 5349 (class 2604 OID 58463)
-- Name: news id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.news ALTER COLUMN id SET DEFAULT nextval('public.news_id_seq'::regclass);


--
-- TOC entry 5353 (class 2604 OID 58464)
-- Name: notifications id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications ALTER COLUMN id SET DEFAULT nextval('public.notifications_id_seq'::regclass);


--
-- TOC entry 5808 (class 2604 OID 58465)
-- Name: system_shop_limited id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_shop_limited ALTER COLUMN id SET DEFAULT nextval('public.system_shop_limited_id_seq'::regclass);


--
-- TOC entry 6232 (class 0 OID 56656)
-- Dependencies: 219
-- Data for Name: account_api_credentials; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.account_api_credentials (username, password_hash, created_at, updated_at) FROM stdin;
player	scrypt$16384$8$5$oGuY8EWndZI3LzXgMGffgw$fcs-6EuCuq6cVoa6XKujO4V4eomUWETWz2N7pr04YNY	2026-11-13 08:04:39.875502+07	2026-11-13 08:04:39.875502+07
player1	scrypt$16384$8$5$-6T6OT7JtVWmd34MdlK8oA$dJOHSfMQUjWq4_C7Hcic9qNVLQIjjBqPpYkbSLQ3Mpk	2026-11-17 10:36:25.504246+07	2026-11-17 10:36:25.504246+07
\.


--
-- TOC entry 6234 (class 0 OID 56668)
-- Dependencies: 221
-- Data for Name: accounts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.accounts (username, password, player_id, email, age, ip4_address, mac_address, nickname, nick_color, rank, experience, gold, cash, pc_cafe, access_level, online, clan_id, clan_access, clan_date, coupon_effect, status, last_rank_update, ban_object_id, last_login_date, ribbon, ensign, medal, master_medal, mission_id1, mission_id2, mission_id3, tags, inventory_plus, hwid, stored_pass, token, created_at, base_auto_ban, token_expires, macro_notify, country_flags) FROM stdin;
player1	qJ+7hnIqT7oI	3	player1@gmail.com	21	127.0.0.1	92:b4:87:0c:41:d5	player1	0	0	136	100157	80065	0	0	t	0	0	0	0	4278320896	0	0	2612180900	10	124	403	147	1	0	0	0	0			h:JO7Twz0rfufR1rI7J3CiLoSugwQnoa	2026-11-17 10:36:25.504246		\N	f	0
player	P69glIXIrMsm	1	player@webclient.local	21	127.0.0.1	92:b4:87:0c:41:d5	player	0	53	35942	162750	86113	0	100	f	1	1	20261118	0	4294967295	0	0	2612180859	0	102	382	133	1	0	0	0	0			h:k7yBdjrhOp1Z2U9IAMHiqlhCNhGsMm	2026-11-13 08:04:39.875502		\N	f	0
\.


--
-- TOC entry 6235 (class 0 OID 56752)
-- Dependencies: 222
-- Data for Name: anticheat_detections; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.anticheat_detections (id, player_id, hwid, ip_address, detection_type, detected_item, action_taken, detected_at, details) FROM stdin;
\.


--
-- TOC entry 6237 (class 0 OID 56763)
-- Dependencies: 224
-- Data for Name: anticheat_dlls; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.anticheat_dlls (id, dll_name, description, detection_type, action, added_by, added_at) FROM stdin;
1	speedhack.dll	Cheat Engine Speedhack	block	ban	system	2025-03-17 00:26:15.820204
2	d3d9_hook.dll	Direct3D 9 Hook	block	ban	system	2025-03-17 00:26:15.820204
3	opengl32_hook.dll	OpenGL Hook	block	ban	system	2025-03-17 00:26:15.820204
4	minhook.dll	MinHook Library	block	terminate	system	2025-03-17 00:26:15.820204
5	easyhook.dll	EasyHook Library	block	terminate	system	2025-03-17 00:26:15.820204
6	detours.dll	Microsoft Detours	block	terminate	system	2025-03-17 00:26:15.820204
7	frida.dll	Frida Instrumentation	block	ban	system	2025-03-17 00:26:15.820204
8	memscan.dll	Memory Scanner	block	ban	system	2025-03-17 00:26:15.820204
9	aimbot.dll	Aimbot	block	ban	system	2025-03-17 00:26:15.820204
10	wallhack.dll	Wallhack	block	ban	system	2025-03-17 00:26:15.820204
\.


--
-- TOC entry 6239 (class 0 OID 56774)
-- Dependencies: 226
-- Data for Name: anticheat_processes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.anticheat_processes (id, process_name, description, detection_type, action, added_by, added_at) FROM stdin;
1	cheatengine.exe	Cheat Engine	block	terminate	system	2025-03-17 00:26:15.684869
2	x64dbg.exe	x64dbg Debugger	block	terminate	system	2025-03-17 00:26:15.684869
3	ollydbg.exe	OllyDbg Debugger	block	terminate	system	2025-03-17 00:26:15.684869
4	ida64.exe	IDA Pro Disassembler	block	terminate	system	2025-03-17 00:26:15.684869
5	hxd.exe	HxD Hex Editor	warn	notify	system	2025-03-17 00:26:15.684869
6	processhacker.exe	Process Hacker	block	terminate	system	2025-03-17 00:26:15.684869
7	dnspy.exe	dnSpy .NET Debugger	block	terminate	system	2025-03-17 00:26:15.684869
8	fiddler.exe	Fiddler Web Debugger	warn	notify	system	2025-03-17 00:26:15.684869
9	wireshark.exe	Wireshark Network Analyzer	warn	notify	system	2025-03-17 00:26:15.684869
10	charles.exe	Charles Web Debugging Proxy	warn	notify	system	2025-03-17 00:26:15.684869
12	teste	awdaw	System.Windows.Controls.ComboBoxItem: log	add_process	evandro	2025-03-17 00:36:56.768999
13	Notepad++.exe		System.Windows.Controls.ComboBoxItem: block	add_process	evandro	2025-03-17 00:38:19.283516
\.


--
-- TOC entry 6241 (class 0 OID 56785)
-- Dependencies: 228
-- Data for Name: auth_tokens; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.auth_tokens (token_id, player_id, token, created_at, expires_at, ip_address) FROM stdin;
\.


--
-- TOC entry 6243 (class 0 OID 56795)
-- Dependencies: 230
-- Data for Name: banned_hwid; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.banned_hwid (id, hwid, reason, banned_by, banned_at, expires_at) FROM stdin;
\.


--
-- TOC entry 6246 (class 0 OID 56805)
-- Dependencies: 233
-- Data for Name: base_auto_ban; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.base_auto_ban (object_id, owner_id, username, nickname, type, "time", ip4_address, hack_type) FROM stdin;
\.


--
-- TOC entry 6248 (class 0 OID 56827)
-- Dependencies: 235
-- Data for Name: base_ban_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.base_ban_history (object_id, owner_id, type, value, reason, start_date, expire_date, player_id) FROM stdin;
\.


--
-- TOC entry 6249 (class 0 OID 56848)
-- Dependencies: 236
-- Data for Name: base_ban_hwid; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.base_ban_hwid (id, hardware_id, username, process_name, ip_address, ban_date, ban_reason, ban_type) FROM stdin;
\.


--
-- TOC entry 6252 (class 0 OID 56862)
-- Dependencies: 239
-- Data for Name: base_nick_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.base_nick_history (object_id, owner_id, old_nick, new_nick, change_date, motive) FROM stdin;
\.


--
-- TOC entry 6254 (class 0 OID 56878)
-- Dependencies: 241
-- Data for Name: base_redeem_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.base_redeem_history (object_id, owner_id, used_token, used_count) FROM stdin;
\.


--
-- TOC entry 6256 (class 0 OID 56892)
-- Dependencies: 243
-- Data for Name: base_report_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.base_report_history (object_id, date, owner_id, owner_nick, sender_id, sender_nick, type, message) FROM stdin;
\.


--
-- TOC entry 6257 (class 0 OID 56911)
-- Dependencies: 244
-- Data for Name: bug_reports; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.bug_reports (id, created_at, account_id, nick, text, room_id, map, mode, client_build, user_agent, ping, fps, p2p_role, last_errors, extra) FROM stdin;
\.


--
-- TOC entry 6259 (class 0 OID 56921)
-- Dependencies: 246
-- Data for Name: events; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.events (id, title, description, start_date, end_date, image_url, created_by, created_at, updated_at, event_type, is_featured) FROM stdin;
\.


--
-- TOC entry 6261 (class 0 OID 56936)
-- Dependencies: 248
-- Data for Name: launcher_access; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.launcher_access (id, hwid, ip_address, access_time) FROM stdin;
\.


--
-- TOC entry 6263 (class 0 OID 56942)
-- Dependencies: 250
-- Data for Name: macro_suspects; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.macro_suspects (id, username, hwid, avg_interval, pattern_accuracy, detection_count, ip_address, created_at) FROM stdin;
\.


--
-- TOC entry 6265 (class 0 OID 56954)
-- Dependencies: 252
-- Data for Name: news; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.news (id, title, content, image_url, created_by, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 6267 (class 0 OID 56969)
-- Dependencies: 254
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notifications (id, title, message, type, active, created_at, expires_at) FROM stdin;
\.


--
-- TOC entry 6269 (class 0 OID 56981)
-- Dependencies: 256
-- Data for Name: player_battlepass; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_battlepass (owner_id, id, level, premium, points, battlepass_id, battlepass_premium_levels, battlepass_normal_levels, battlepass_premium, earned_points, last_record) FROM stdin;
2	0	0	f	0	1	\N	\N	\N	\N	0
1	0	0	f	59	1	\N	\N	\N	59	20261117
3	0	0	f	15	1	\N	\N	\N	15	20261117
12	0	0	f	0	\N	\N	\N	\N	\N	0
15	0	0	f	0	\N	\N	\N	\N	\N	0
16	0	0	f	0	\N	\N	\N	\N	\N	0
17	0	0	f	0	\N	\N	\N	\N	\N	0
18	0	0	f	0	\N	\N	\N	\N	\N	0
19	0	0	f	0	\N	\N	\N	\N	\N	0
20	0	0	f	0	\N	\N	\N	\N	\N	0
\.


--
-- TOC entry 6270 (class 0 OID 56996)
-- Dependencies: 257
-- Data for Name: player_bonus; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_bonus (owner_id, bonuses, crosshair_color, free_pass, fake_rank, fake_nick, muzzle_color, nick_border_color) FROM stdin;
1	0	0	0	255		0	0
2	0	0	0	255		0	0
3	0	0	0	255		0	0
12	0	0	0	255		0	0
15	0	0	0	255		0	0
16	0	0	0	255		0	0
17	0	0	0	255		0	0
18	0	0	0	255		0	0
19	0	0	0	255		0	0
20	0	0	0	255		0	0
\.


--
-- TOC entry 6272 (class 0 OID 57016)
-- Dependencies: 259
-- Data for Name: player_characters; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_characters (object_id, owner_id, id, slot, name, create_date, playtime) FROM stdin;
5	2	601003	0	Tarantula	2611130131	0
6	2	602004	1	Keen Eyes	2611130131	0
7	2	601001	2	REBEL_Male	2611130131	0
8	2	602002	3	SWAT_Male	2611130131	0
9	3	601003	0	Tarantula	2611170336	0
10	3	602004	1	Keen Eyes	2611170336	0
11	3	601001	2	REBEL_Male	2611170336	0
12	3	602002	3	SWAT_Male	2611170336	0
1	1	601003	0	Tarantula	2611130105	0
2	1	602004	1	Keen Eyes	2611130105	0
3	1	601001	2	REBEL_Male	2611130105	0
4	1	602002	3	SWAT_Male	2611130105	0
\.


--
-- TOC entry 6273 (class 0 OID 57033)
-- Dependencies: 260
-- Data for Name: player_competitive; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_competitive (owner_id, level, points) FROM stdin;
1	0	0
2	0	0
3	0	0
12	0	0
15	0	0
16	0	0
17	0	0
18	0	0
19	0	0
20	0	0
\.


--
-- TOC entry 6274 (class 0 OID 57042)
-- Dependencies: 261
-- Data for Name: player_configs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_configs (owner_id, configs, show_blood, crosshair, hand_pos, audio_sfx, audio_bgm, audio_enable, sensitivity, pov_size, invert_mouse, enable_invite, enable_whisper, macro_enable, macro1, macro2, macro3, macro4, macro5, keyboard_keys, nations) FROM stdin;
1	55	11	2	0	100	50	7	50	80	0	0	0	31						\\x	0
2	55	11	2	0	100	50	7	50	80	0	0	0	31						\\x	0
3	55	11	2	0	100	50	7	50	80	0	0	0	31						\\x	0
12	55	11	2	0	100	50	7	50	80	0	0	0	31						\\x	0
15	55	11	2	0	100	50	7	50	80	0	0	0	31						\\x	0
16	55	11	2	0	100	50	7	50	80	0	0	0	31						\\x	0
17	55	11	2	0	100	50	7	50	80	0	0	0	31						\\x	0
18	55	11	2	0	100	50	7	50	80	0	0	0	31						\\x	0
19	55	11	2	0	100	50	7	50	80	0	0	0	31						\\x	0
20	55	11	2	0	100	50	7	50	80	0	0	0	31						\\x	0
\.


--
-- TOC entry 6275 (class 0 OID 57089)
-- Dependencies: 262
-- Data for Name: player_equipments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_equipments (owner_id, weapon_primary, weapon_secondary, weapon_melee, weapon_explosive, weapon_special, chara_red_side, chara_blue_side, dino_item_chara, part_head, part_face, part_jacket, part_pocket, part_glove, part_belt, part_holster, part_skin, beret_item_part, accesory_id, spray_id, namecard_id, emoticon_0, emoticon_1, emoticon_2, emoticon_3, emoticon_4, emoticon_5) FROM stdin;
2	103004	202022	301012	407001	508002	601001	602002	1500511	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0
3	103004	202022	301012	407001	508002	601001	602002	1500511	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0
12	103004	202022	301012	407001	508002	601001	602002	1500511	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0
15	103004	202022	301012	407001	508002	601001	602002	1500511	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0
16	103004	202022	301012	407001	508002	601001	602002	1500511	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0
17	103004	202022	301012	407001	508002	601001	602002	1500511	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0
18	103004	202022	301012	407001	508002	601001	602002	1500511	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0
19	103004	202022	301012	407001	508002	601001	602002	1500511	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0
20	103004	202022	301012	407001	508002	601001	602002	1500511	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0
1	103004	202022	301012	407001	508002	601001	602004	1500511	0	0	0	0	0	0	0	0	2700008	0	0	0	0	0	0	0	0	0
\.


--
-- TOC entry 6276 (class 0 OID 57146)
-- Dependencies: 263
-- Data for Name: player_events; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_events (owner_id, last_visit_check_day, last_visit_seq_type, last_visit_date, last_xmas_date, last_playtime_date, last_playtime_value, last_playtime_finish, last_login_date, last_quest_date, last_quest_finish, current_playtime_event_id, playtime_completed_levels, next_visit_date, last_visit_reward_day) FROM stdin;
12	0	0	0	0	0	0	0	0	0	0	0		0	0
20	0	0	0	0	0	0	0	0	0	0	0		0	0
15	0	0	0	0	0	0	0	0	0	0	0		0	0
16	0	0	0	0	0	0	0	0	0	0	0		0	0
17	0	0	0	0	0	0	0	0	0	0	0		0	0
18	0	0	0	0	0	0	0	0	0	0	0		0	0
19	0	0	0	0	0	0	0	0	0	0	0		0	0
2	0	0	0	0	2611130000	0	0	0	2611130131	0	1		0	0
1	0	0	0	0	2611130000	0	0	0	2611130105	0	1		0	0
3	0	0	0	0	2611170000	0	0	0	2611170336	0	1		0	0
\.


--
-- TOC entry 6278 (class 0 OID 57182)
-- Dependencies: 265
-- Data for Name: player_friends; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_friends (object_id, owner_id, id, state, removed) FROM stdin;
\.


--
-- TOC entry 6280 (class 0 OID 57196)
-- Dependencies: 267
-- Data for Name: player_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_items (object_id, owner_id, id, name, count, equip) FROM stdin;
1	1	103001	SG550 DotSight (10 Qty)	10	1
\.


--
-- TOC entry 6282 (class 0 OID 57212)
-- Dependencies: 269
-- Data for Name: player_messages; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_messages (object_id, owner_id, sender_id, sender_name, clan_id, clan_note, text, type, state, expire_date) FROM stdin;
\.


--
-- TOC entry 6283 (class 0 OID 57237)
-- Dependencies: 270
-- Data for Name: player_mission_slots; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_mission_slots (owner_id, slot, card_set_id, current_card, progress, acquired_at) FROM stdin;
1	0	13	0	\\x06030501000000000000000000000000000000000000000000000000000000000000000000000000	2026-11-16 14:28:47.643204+07
3	0	13	0	\\x02000002000000000000000000000000000000000000000000000000000000000000000000000000	2026-11-17 12:29:05.860708+07
\.


--
-- TOC entry 6284 (class 0 OID 57252)
-- Dependencies: 271
-- Data for Name: player_missions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_missions (owner_id, current_mission, card1, card2, card3, card4, mission1_raw, mission2_raw, mission3_raw, mission4_raw) FROM stdin;
1	0	0	0	0	0	\\x	\\x	\\x	\\x
2	0	0	0	0	0	\\x	\\x	\\x	\\x
3	0	0	0	0	0	\\x	\\x	\\x	\\x
\.


--
-- TOC entry 6285 (class 0 OID 57277)
-- Dependencies: 272
-- Data for Name: player_quickstarts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_quickstarts (owner_id, list0_map_id, list0_map_rule, list0_map_stage, list0_map_type, list1_map_id, list1_map_rule, list1_map_stage, list1_map_type, list2_map_id, list2_map_rule, list2_map_stage, list2_map_type) FROM stdin;
1	0	0	0	0	0	0	0	0	0	0	0	0
2	0	0	0	0	0	0	0	0	0	0	0	0
3	0	0	0	0	0	0	0	0	0	0	0	0
12	0	0	0	0	0	0	0	0	0	0	0	0
15	0	0	0	0	0	0	0	0	0	0	0	0
16	0	0	0	0	0	0	0	0	0	0	0	0
17	0	0	0	0	0	0	0	0	0	0	0	0
18	0	0	0	0	0	0	0	0	0	0	0	0
19	0	0	0	0	0	0	0	0	0	0	0	0
20	0	0	0	0	0	0	0	0	0	0	0	0
\.


--
-- TOC entry 6286 (class 0 OID 57306)
-- Dependencies: 273
-- Data for Name: player_reports; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_reports (owner_id, ticket_count, reported_count) FROM stdin;
1	3	0
2	3	0
3	3	0
12	3	0
15	3	0
16	3	0
17	3	0
18	3	0
19	3	0
20	3	0
\.


--
-- TOC entry 6287 (class 0 OID 57315)
-- Dependencies: 274
-- Data for Name: player_rewards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_rewards (player_id, reward_id, claimed_at) FROM stdin;
\.


--
-- TOC entry 6288 (class 0 OID 57321)
-- Dependencies: 275
-- Data for Name: player_stat_acemodes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_stat_acemodes (owner_id, matches, match_wins, match_loses, kills_count, deaths_count, headshots_count, assists_count, escapes_count, winstreaks_count) FROM stdin;
1	0	0	0	0	0	0	0	0	0
2	0	0	0	0	0	0	0	0	0
3	0	0	0	0	0	0	0	0	0
12	0	0	0	0	0	0	0	0	0
15	0	0	0	0	0	0	0	0	0
16	0	0	0	0	0	0	0	0	0
17	0	0	0	0	0	0	0	0	0
18	0	0	0	0	0	0	0	0	0
19	0	0	0	0	0	0	0	0	0
20	0	0	0	0	0	0	0	0	0
\.


--
-- TOC entry 6289 (class 0 OID 57344)
-- Dependencies: 276
-- Data for Name: player_stat_basics; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_stat_basics (owner_id, matches, match_wins, match_loses, match_draws, kills_count, deaths_count, headshots_count, assists_count, escapes_count, mvp_count, total_matches, total_kills) FROM stdin;
2	0	0	0	0	0	0	0	0	0	0	0	0
3	6	4	1	1	2	9	0	0	0	2	6	2
1	6	1	4	1	8	1	5	0	0	3	6	8
12	0	0	0	0	0	0	0	0	0	0	0	0
15	0	0	0	0	0	0	0	0	0	0	0	0
16	0	0	0	0	0	0	0	0	0	0	0	0
17	0	0	0	0	0	0	0	0	0	0	0	0
18	0	0	0	0	0	0	0	0	0	0	0	0
19	0	0	0	0	0	0	0	0	0	0	0	0
20	0	0	0	0	0	0	0	0	0	0	0	0
\.


--
-- TOC entry 6290 (class 0 OID 57373)
-- Dependencies: 277
-- Data for Name: player_stat_battlecups; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_stat_battlecups (owner_id, matches, match_wins, match_loses, kills_count, deaths_count, headshots_count, assists_count, escapes_count, average_damages, play_time) FROM stdin;
1	0	0	0	0	0	0	0	0	0	0
2	0	0	0	0	0	0	0	0	0	0
3	0	0	0	0	0	0	0	0	0	0
12	0	0	0	0	0	0	0	0	0	0
15	0	0	0	0	0	0	0	0	0	0
16	0	0	0	0	0	0	0	0	0	0
17	0	0	0	0	0	0	0	0	0	0
18	0	0	0	0	0	0	0	0	0	0
19	0	0	0	0	0	0	0	0	0	0
20	0	0	0	0	0	0	0	0	0	0
\.


--
-- TOC entry 6291 (class 0 OID 57398)
-- Dependencies: 278
-- Data for Name: player_stat_battleroyales; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_stat_battleroyales (owner_id, matches, match_wins, match_loses, kills_count, deaths_count, headshots_count, assists_count, escapes_count, average_damages, play_time) FROM stdin;
\.


--
-- TOC entry 6292 (class 0 OID 57423)
-- Dependencies: 279
-- Data for Name: player_stat_clans; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_stat_clans (owner_id, clan_matches, clan_match_wins, clan_match_loses) FROM stdin;
1	0	0	0
2	0	0	0
3	0	0	0
12	0	0	0
15	0	0	0
16	0	0	0
17	0	0	0
18	0	0	0
19	0	0	0
20	0	0	0
\.


--
-- TOC entry 6293 (class 0 OID 57434)
-- Dependencies: 280
-- Data for Name: player_stat_dailies; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_stat_dailies (owner_id, matches, match_wins, match_loses, match_draws, kills_count, deaths_count, headshots_count, exp_gained, point_gained, playtime) FROM stdin;
1	0	0	0	0	0	0	0	0	0	0
2	0	0	0	0	0	0	0	0	0	0
3	0	0	0	0	0	0	0	0	0	0
12	0	0	0	0	0	0	0	0	0	0
15	0	0	0	0	0	0	0	0	0	0
16	0	0	0	0	0	0	0	0	0	0
17	0	0	0	0	0	0	0	0	0	0
18	0	0	0	0	0	0	0	0	0	0
19	0	0	0	0	0	0	0	0	0	0
20	0	0	0	0	0	0	0	0	0	0
\.


--
-- TOC entry 6294 (class 0 OID 57459)
-- Dependencies: 281
-- Data for Name: player_stat_mercenaries; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_stat_mercenaries (owner_id, matches, match_wins, match_loses, drops_count, kills_count, deaths_count, headshots_count, assists_count) FROM stdin;
1	0	0	0	0	0	0	0	0
2	0	0	0	0	0	0	0	0
3	0	0	0	0	0	0	0	0
12	0	0	0	0	0	0	0	0
15	0	0	0	0	0	0	0	0
16	0	0	0	0	0	0	0	0
17	0	0	0	0	0	0	0	0
18	0	0	0	0	0	0	0	0
19	0	0	0	0	0	0	0	0
20	0	0	0	0	0	0	0	0
\.


--
-- TOC entry 6295 (class 0 OID 57479)
-- Dependencies: 282
-- Data for Name: player_stat_seasons; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_stat_seasons (owner_id, matches, match_wins, match_loses, match_draws, kills_count, deaths_count, headshots_count, assists_count, escapes_count, mvp_count, total_matches, total_kills) FROM stdin;
2	0	0	0	0	0	0	0	0	0	0	0	0
3	6	4	1	1	2	9	0	0	0	2	6	2
1	6	1	4	1	8	1	5	0	0	3	6	8
12	0	0	0	0	0	0	0	0	0	0	0	0
15	0	0	0	0	0	0	0	0	0	0	0	0
16	0	0	0	0	0	0	0	0	0	0	0	0
17	0	0	0	0	0	0	0	0	0	0	0	0
18	0	0	0	0	0	0	0	0	0	0	0	0
19	0	0	0	0	0	0	0	0	0	0	0	0
20	0	0	0	0	0	0	0	0	0	0	0	0
\.


--
-- TOC entry 6296 (class 0 OID 57508)
-- Dependencies: 283
-- Data for Name: player_stat_weapons; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_stat_weapons (owner_id, assault_rifle_kills, assault_rifle_deaths, sub_machine_gun_kills, sub_machine_gun_deaths, sniper_rifle_kills, sniper_rifle_deaths, machine_gun_kills, machine_gun_deaths, shot_gun_kills, shot_gun_deaths, shield_kills, shield_deaths) FROM stdin;
1	0	0	0	0	0	0	0	0	0	0	0	0
2	0	0	0	0	0	0	0	0	0	0	0	0
3	0	0	0	0	0	0	0	0	0	0	0	0
12	0	0	0	0	0	0	0	0	0	0	0	0
15	0	0	0	0	0	0	0	0	0	0	0	0
16	0	0	0	0	0	0	0	0	0	0	0	0
17	0	0	0	0	0	0	0	0	0	0	0	0
18	0	0	0	0	0	0	0	0	0	0	0	0
19	0	0	0	0	0	0	0	0	0	0	0	0
20	0	0	0	0	0	0	0	0	0	0	0	0
\.


--
-- TOC entry 6297 (class 0 OID 57537)
-- Dependencies: 284
-- Data for Name: player_titles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_titles (owner_id, equip_slot1, equip_slot2, equip_slot3, flags, slots) FROM stdin;
2	0	0	0	0	1
3	0	0	0	0	1
12	0	0	0	0	1
15	0	0	0	0	1
16	0	0	0	0	1
17	0	0	0	0	1
18	0	0	0	0	1
19	0	0	0	0	1
20	0	0	0	0	1
1	13	4	29	35184372088830	3
\.


--
-- TOC entry 6298 (class 0 OID 57552)
-- Dependencies: 285
-- Data for Name: player_vip; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.player_vip (owner_id, registered_ip, last_benefit, expirate) FROM stdin;
\.


--
-- TOC entry 6300 (class 0 OID 57564)
-- Dependencies: 287
-- Data for Name: rewards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.rewards (reward_id, name, description, image_url, duration, count, equip, active, created_at, item_id) FROM stdin;
\.


--
-- TOC entry 6301 (class 0 OID 57576)
-- Dependencies: 288
-- Data for Name: system_access_levels; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_access_levels (key, name, description, fake_rank) FROM stdin;
0	NORMAL	Access level for Normal Users	255
50	MODERATOR	Access level for MOD (Moderator)	59
100	GAMEMASTER	Access level for GM (GameMaster)	58
\.


--
-- TOC entry 6302 (class 0 OID 57585)
-- Dependencies: 289
-- Data for Name: system_access_rights; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_access_rights (level_key, permission_key) FROM stdin;
0	2
0	3
50	1
50	2
50	3
50	4
50	5
100	1
100	2
100	3
100	4
100	5
100	6
100	7
\.


--
-- TOC entry 6303 (class 0 OID 57590)
-- Dependencies: 290
-- Data for Name: system_battle_box_rewards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_battle_box_rewards (coupon_id, seq, good_id, percent) FROM stdin;
\.


--
-- TOC entry 6304 (class 0 OID 57597)
-- Dependencies: 291
-- Data for Name: system_battle_boxes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_battle_boxes (coupon_id, require_tags) FROM stdin;
2800001	10
2800004	10
2800012	50
2800015	10
2800017	10
\.


--
-- TOC entry 6305 (class 0 OID 57603)
-- Dependencies: 292
-- Data for Name: system_battle_reward_goods; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_battle_reward_goods (reward_type, slot_index, good_id) FROM stdin;
\.


--
-- TOC entry 6306 (class 0 OID 57611)
-- Dependencies: 293
-- Data for Name: system_battle_rewards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_battle_rewards (reward_type, slot_count, percentage) FROM stdin;
MVP	4	80
AssistKing	4	80
MultiKill	4	80
\.


--
-- TOC entry 6307 (class 0 OID 57621)
-- Dependencies: 294
-- Data for Name: system_battlepass_cards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_battlepass_cards (season_id, card_number, required_exp, normal_card, premium_card_a, premium_card_b) FROM stdin;
1	1	500	31500912	10355712	10387012
1	2	1500	31501612	10357012	10387412
1	3	3000	31502112	10359912	10388412
1	4	5000	31502712	10361112	10388512
1	5	7500	31503212	60132712	10389212
1	6	10500	31503312	10364312	10389312
1	7	14000	31500312	10365112	10389412
1	8	18000	31501012	10367712	10390212
1	9	22500	31504312	10370012	10390712
1	10	27500	32300412	60134712	10390812
1	11	33000	32300212	10384912	10391012
1	12	39000	31502412	10386112	10391712
1	13	45500	10401412	10560412	10391812
1	14	52500	10402112	10560912	10392212
1	15	60000	31500212	60206212	10392312
1	16	68000	10524012	10561012	10392412
1	17	76500	10501512	10561912	10392512
1	18	85500	10503612	10563012	10392612
1	19	95000	10509212	10563112	10392712
1	20	105000	10512712	60206312	10393312
1	21	115500	10516912	10564812	10393812
1	22	126500	10522512	10565112	10393912
1	23	138000	10528412	10565512	10394012
1	24	150000	10531912	10566312	10394612
1	25	162500	10536712	60206512	10394712
1	26	175500	10544412	10570512	10394812
1	27	189000	10551012	10507312	10394912
1	28	203000	10309212	10507912	10395312
1	29	217500	10322112	10508312	10396312
1	30	232500	10326412	60232712	10396412
1	31	248000	10345912	10508712	31501112
1	32	264000	10348512	10509912	31502512
1	33	280500	10350312	10512112	31502912
1	34	297500	10353112	10513212	10381412
1	35	315000	10355412	60235112	10395412
1	36	333000	11600512	10513812	10451312
1	37	351500	11600612	10513912	10631912
1	38	370500	10515812	10514012	13608612
1	39	390000	10521712	10514712	13638512
1	40	410000	10530912	60102812	13638712
1	41	430500	10531012	10514812	13642812
1	42	451500	10556312	10515912	13643912
1	43	473000	10557912	10516112	10568012
1	44	495000	10558212	10516812	10632312
1	45	517500	10558312	60202912	13650312
1	46	540500	10558412	10517012	13650512
1	47	564000	10559012	10517112	13651012
1	48	588000	10559212	10517312	13904312
1	49	612500	10559612	10517712	13904912
1	50	637500	10560112	60102612	10627612
\.


--
-- TOC entry 6308 (class 0 OID 57634)
-- Dependencies: 295
-- Data for Name: system_battlepass_seasons; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_battlepass_seasons (season_id, name, description, enabled, enabled_for_free, enabled_for_premium, price, start_date, end_date, max_daily_points) FROM stdin;
1	Britannia Season 1	Suba de nivel jogando e desbloqueie skins e personagens exclusivos.	1	t	t	10000	2502010559	2612120559	0
\.


--
-- TOC entry 6309 (class 0 OID 57656)
-- Dependencies: 296
-- Data for Name: system_channels; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_channels (server_id, id, type, max_rooms, exp_bonus, gold_bonus, cash_bonus, password) FROM stdin;
1	0	Public	20	100	1000	10	\N
2	0	Public	20	100	1000	10	\N
3	0	Clan	20	100	1000	10	\N
1	1	Public	20	100	1000	10	\N
2	1	Public	20	100	1000	10	\N
3	1	Clan	20	100	1000	10	\N
1	2	Public	20	100	1000	10	\N
2	2	Public	20	100	1000	10	\N
3	2	Clan	20	100	1000	10	\N
1	3	Public	20	100	1000	10	\N
2	3	Public	20	100	1000	10	\N
3	3	Clan	20	100	1000	10	\N
1	4	Public	20	100	1000	10	\N
2	4	Public	20	100	1000	10	\N
3	4	Clan	20	100	1000	10	\N
1	5	Public	20	100	1000	10	\N
2	5	Public	20	100	1000	10	\N
3	5	Clan	20	100	1000	10	\N
1	6	Public	20	100	1000	10	\N
2	6	Public	20	100	1000	10	\N
3	6	Clan	20	100	1000	10	\N
1	7	Public	20	100	1000	10	\N
2	7	Public	20	100	1000	10	\N
3	7	Clan	20	100	1000	10	\N
1	8	Public	20	100	1000	10	\N
2	8	Public	20	100	1000	10	\N
3	8	Clan	20	100	1000	10	\N
1	9	Public	20	100	1000	10	\N
2	9	Public	20	100	1000	10	\N
3	9	Clan	20	100	1000	10	\N
1	10	Unk_14	20	100	1000	10	\N
2	10	Unk_14	20	100	1000	10	\N
3	10	Unk_14	20	100	1000	10	\N
\.


--
-- TOC entry 6311 (class 0 OID 57674)
-- Dependencies: 298
-- Data for Name: system_clan; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_clan (id, name, name_color, owner_id, rank, exp, point, logo, info, news, create_date, authority, rank_limit, min_age_limit, max_age_limit, join_permission, matches, match_wins, match_loses, max_players, effects, best_exp, best_participants, best_wins, best_kills, best_headshots) FROM stdin;
1	PBLabs	0	1	0	0	5000	134826505	Welcome to PBLabs	Playing Happily	20261118	0	0	0	0	0	0	0	0	250	0	0-0	0-0	0-0	0-0	0-0
\.


--
-- TOC entry 6313 (class 0 OID 57732)
-- Dependencies: 300
-- Data for Name: system_clan_invites; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_clan_invites (object_id, clan_id, player_id, invite_date, text) FROM stdin;
\.


--
-- TOC entry 6314 (class 0 OID 57745)
-- Dependencies: 301
-- Data for Name: system_clan_ranks; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_clan_ranks (id, title, on_next_level, on_all_exp) FROM stdin;
0		24000	0
1		40000	24000
2		48000	64000
3		56000	112000
4		72000	168000
5		80000	240000
6		120000	320000
7		160000	440000
8		120000	600000
9		200000	720000
10		240000	920000
11		280000	1160000
12		320000	1440000
13		360000	1760000
14		360000	2120000
15		400000	2480000
16		480000	2880000
17		560000	3360000
18		640000	3920000
19		720000	4560000
20		560000	5280000
21		640000	5840000
22		720000	6480000
23		800000	7200000
24		880000	8000000
25		960000	8880000
26		1870000	9840000
27		1120000	11710000
28		1200000	12830000
29		1280000	14030000
30		1600000	15310000
31		1620000	16910000
32		1440000	18530000
33		2560000	19970000
34		2880000	22530000
35		3200000	25410000
36		3520000	28610000
37		3840000	32130000
38		4160000	35970000
39		4480000	40130000
40		4800000	44610000
41		5120000	49410000
42		5440000	54530000
43		5760000	59970000
44		6080000	65730000
45		6800000	71810000
46		7200000	78610000
47		7600000	85810000
48		9200000	93410000
\.


--
-- TOC entry 6315 (class 0 OID 57757)
-- Dependencies: 302
-- Data for Name: system_competitive_ranks; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_competitive_ranks (id, tourney_level, points, name) FROM stdin;
0	0	50	Normal
1	1	100	Bronze 1
2	2	150	Bronze 2
3	3	200	Bronze 3
4	4	250	Iron 1
5	5	300	Iron 2
6	6	350	Iron 3
7	7	400	Silver 1
8	8	450	Silver 2
9	9	500	Silver 3
10	10	550	Gold 1
11	11	600	Gold 2
12	12	650	Gold 3
13	13	700	Diamond 1
14	14	750	Diamond 2
15	15	800	Diamond 3
16	16	850	Emerald 1
17	17	900	Emerald 2
18	18	1000	Champion
19	19	1500	Grand Champion
20	20	2500	War Hero
\.


--
-- TOC entry 6316 (class 0 OID 57769)
-- Dependencies: 303
-- Data for Name: system_coupon_effects; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_coupon_effects (item_id, effect_flag) FROM stdin;
1600065	Defense90
1600079	Defense20
1600078	HollowPointPlus
1600044	Defense10
1600040	HP5
1600036	JackHollowPoint
1600035	ExtraGrenade
1600034	C4SpeedKit
1600032	HollowPoint
1600031	FullMetalJack
1600030	Defense5
1600029	Invincible
1600028	HP10
1600027	QuickChangeReload
1600026	QuickChangeWeapon
1600033	FlashProtect
1600017	GetDroppedWeapon
1600008	Ammo40
1600077	Respawn20
1600007	Respawn30
1600064	Respawn50
1600080	Respawn100
1600185	Ammo10
1600191	ExtraThrowGrenade
1600208	Camoflage50
1600209	Camoflage99
1600183	Respawn50
1600211	ExtraThrowGrenade
1600169	HollowPoint
1600170	FullMetalJack
1600167	Invincible
1600168	GetDroppedWeapon
1600165	QuickChangeWeapon
1600166	QuickChangeReload
1600163	Respawn30
1600164	Respawn20
1600182	Respawn100
\.


--
-- TOC entry 6317 (class 0 OID 57776)
-- Dependencies: 304
-- Data for Name: system_direct_libraries; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_direct_libraries (seq, name, md5) FROM stdin;
0	D3D9	8ead5f0bc40579b106cdd9d2591cfec5
1	D3D9	fbe5b7df18cd87c7c193e4fa503cba9f
2	D3D9	d85f310b0871af13961d1c9a9695d756
3	D3D9	949e0e42daad0418513b44c31a697ca5
4	D3D9	d10ce25f7304cd6f69e1ef859d52e43e
5	D3D9	0936955770489965eb9041d00636369d
6	D3D9	6ef5f3f18413c367195f06e503ab86a6
7	D3D9	7459301d21c2e21468823f73042d9f87
8	D3D9	118ba3061b4040bdc17432b775f3a292
9	D3D9	4102898869c3f72fbd50e7a7d003f530
10	D3D9	4a4f18a6befa9d27e1c33c47dc617775
11	D3D9	6a23068f2043726f706931d0f7867eed
12	D3D9	e731e28520e527e9eac2049b3147d536
13	D3D9	0dbba022ec74c68bcb66677c374f5898
14	D3D9	89c616a2351571c80a1c8e59f06993c0
15	D3D9	9d8bc943f18912a09c5724f35691b765
16	D3D9	17c406d38c3989ff3bdb17d08c1991ce
\.


--
-- TOC entry 6318 (class 0 OID 57783)
-- Dependencies: 305
-- Data for Name: system_event_boost; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_event_boost (id, begin_date, ended_date, boost_type, boost_value, bonus_exp, bonus_gold, percent, name, description, period, priority, subtitle, image) FROM stdin;
1	2509270000	2610272359	Mode	0	5000	10000	10	Point Blank	Point Blank	f	f		0
2	2509270000	2610272359	PcCafe	1	250	1000	10	Point Blank	Point Blank!	f	f		0
3	2509270000	2610272359	PcCafe	2	500	5000	10	Point Blank	Point Blank	f	f		0
\.


--
-- TOC entry 6319 (class 0 OID 57815)
-- Dependencies: 306
-- Data for Name: system_event_login; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_event_login (id, begin_date, ended_date, name, description, period, priority, subtitle, image) FROM stdin;
1	2510010000	2612012359	Login Event	Login	t	f		1
\.


--
-- TOC entry 6320 (class 0 OID 57837)
-- Dependencies: 307
-- Data for Name: system_event_login_rewards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_event_login_rewards (event_id, ordinal, good_id) FROM stdin;
\.


--
-- TOC entry 6321 (class 0 OID 57843)
-- Dependencies: 308
-- Data for Name: system_event_quest; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_event_quest (id, begin_date, ended_date) FROM stdin;
1	2509281500	2612012359
\.


--
-- TOC entry 6322 (class 0 OID 57851)
-- Dependencies: 309
-- Data for Name: system_event_rankup; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_event_rankup (id, begin_date, ended_date, name, description, period, priority, subtitle, image) FROM stdin;
1	2510010000	2612012359	Rank Up Event	RANK	t	f		1
\.


--
-- TOC entry 6323 (class 0 OID 57873)
-- Dependencies: 310
-- Data for Name: system_event_rankup_bonuses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_event_rankup_bonuses (event_id, rank_id, bonus_exp, bonus_point, percent) FROM stdin;
1	0	150	500	10
1	1	150	500	10
1	2	150	500	10
1	3	150	500	10
1	4	150	500	10
1	5	150	500	10
1	6	150	500	10
1	7	150	500	10
1	8	150	500	10
1	9	150	500	10
1	10	500	1000	10
1	11	500	1000	10
1	12	500	1000	10
1	13	500	1000	10
1	14	500	1000	10
1	15	500	1000	10
1	16	500	1000	10
1	17	500	1000	10
1	18	500	1000	10
1	19	500	1000	10
1	20	500	1000	10
1	21	10000	15000	10
1	22	10000	15000	10
1	23	10000	15000	10
1	24	10000	15000	10
1	25	10000	15000	10
1	26	10000	15000	10
1	27	10000	15000	10
1	28	10000	25000	10
1	29	10000	25000	10
1	30	10000	25000	10
1	31	10000	25000	10
1	32	10000	25000	10
1	33	50000	75000	10
1	34	50000	75000	10
1	35	50000	75000	10
1	36	50000	75000	10
1	37	50000	75000	10
1	38	50000	75000	10
1	39	50000	75000	10
1	40	50000	75000	10
1	41	50000	75000	10
1	42	50000	75000	10
1	43	50000	75000	10
1	44	50000	75000	10
1	45	50000	75000	10
1	46	98000	250000	10
1	47	98000	250000	10
1	48	98000	250000	10
1	49	98000	250000	10
1	50	98000	250000	10
1	51	98000	250000	10
1	52	98000	250000	10
1	53	98000	250000	10
1	54	98000	250000	10
1	55	98000	250000	10
1	56	98000	250000	10
\.


--
-- TOC entry 6324 (class 0 OID 57884)
-- Dependencies: 311
-- Data for Name: system_event_visit; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_event_visit (id, begin_date, ended_date, title, check_days) FROM stdin;
1	2607010000	2612312359	ATTENDANCE TEST 31 DAYS	31
2	2701010000	2712312359	ATTENDANCE CHECK P2	4
3	2701010000	2712312359	ATTENDANCE CHECK P3	4
4	2701010000	2712312359	ATTENDANCE CHECK P4	4
5	2701010000	2712312359	POINT BLANK LATINO Visit Event!	4
6	2701010000	2712312359	POINT BLANK LATINO Visit Event!	4
7	2701010000	2712312359	POINT BLANK LATINO Visit Event!	4
\.


--
-- TOC entry 6325 (class 0 OID 57898)
-- Dependencies: 312
-- Data for Name: system_event_visit_boxes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_event_visit_boxes (event_id, day, good_id_1, good_id_2, is_both) FROM stdin;
\.


--
-- TOC entry 6326 (class 0 OID 57909)
-- Dependencies: 313
-- Data for Name: system_event_xmas; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_event_xmas (id, begin_date, ended_date, good_id) FROM stdin;
\.


--
-- TOC entry 6328 (class 0 OID 57920)
-- Dependencies: 315
-- Data for Name: system_game_rule_bans; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_game_rule_bans (rule_id, ordinal, filter) FROM stdin;
1	0	OA-93 10th year
1	1	CS Gas
1	2	Cerberus
1	3	Remington
1	4	Azure
1	5	TEC 9
1	6	AS VAL
1	7	AS VAL Silver
1	8	AS VAL Gold
1	9	APC9
1	10	MP9
1	11	P90 Ext. Bike
1	12	Kriss SV
1	13	OA-93
1	14	Demonic
1	15	Kriss
1	16	Rash guard
1	17	Scorpion Vz61
1	18	Scorpion Vz61
1	19	CRB
1	20	M1887
1	21	870MCS
1	22	Barret
1	23	TAR-21
1	24	HBAR
1	25	OA-
1	26	OA 93
1	27	AS-Val
1	28	As Val
1	29	Groza
1	30	T77
1	31	Dual Uzi
1	32	WP Smoke
1	33	Compound Blow
1	34	K2C
1	35	HK-417
1	36	Dolphin
1	37	Cerberus
1	38	HK 417
1	39	Vz52
1	40	Hat
1	41	Mask
1	42	Fammas M203
1	43	FC
1	44	Couple Breaker
1	45	OA-93
1	46	Cerberus
1	47	AK-12
1	48	Hat
1	49	Zombie Slayer
1	50	Compound Bow
1	51	Halloween
1	52	Demonic
1	53	Barret
1	54	Headgear
1	55	Bope
1	56	Kopassus
1	57	SWAT
1	58	Midnight
1	59	Beyond
1	60	EVO-3
1	61	Hat
1	62	High School
1	63	General
1	64	Ninja
1	65	Elite
1	66	XMAS
1	67	X-MAS
1	68	Hitman
1	69	Medical
1	70	Vacance
1	71	Halloween
1	72	Dajeong
1	73	Gwoon
1	74	Dasom
1	75	Hair
1	76	SignaturePB
1	77	KAR98 Songhran
1	78	RPG7
1	79	Aitor Oso Negro Faca NOVA
1	80	Pig Hammer
1	81	TrenchKnife
1	82	Leopard
1	83	Wig
1	84	Shot Brown
1	85	Shot Black
1	86	Beret
2	0	OA-93 10th year
2	1	TEC 9
2	2	AS VAL
2	3	CS Gas
2	4	AS VAL Silver
2	5	AS VAL Gold
2	6	APC9
2	7	MP9
2	8	P90 Ext. Bike
2	9	Kriss SV
2	10	OA-93
2	11	Demonic
2	12	Kriss
2	13	Rash guard
2	14	Scorpion Vz61
2	15	Scorpion Vz61
2	16	CRB
2	17	M1887
2	18	870MCS
2	19	Barret
2	20	TAR-21
2	21	HBAR
2	22	OA-
2	23	OA 93
2	24	AS-Val
2	25	As Val
2	26	Groza
2	27	T77
2	28	Dual Uzi
2	29	WP Smoke
2	30	Compound Blow
2	31	K2C
2	32	HK-417
2	33	Dolphin
2	34	Cerberus
2	35	HK 417
2	36	Vz52
2	37	Hat
2	38	Mask
2	39	Fammas M203
2	40	FC
2	41	Couple Breaker
2	42	OA-93
2	43	SC-2010
2	44	Cerberus
2	45	AK-12
2	46	Hat
2	47	Zombie Slayer
2	48	Compound Bow
2	49	Halloween
2	50	Demonic
2	51	Barret
2	52	Headgear
2	53	Bope
2	54	Kopassus
2	55	SWAT
2	56	Midnight
2	57	Beyond
2	58	EVO-3
2	59	Hat
2	60	High School
2	61	General
2	62	Ninja
2	63	Elite
2	64	XMAS
2	65	X-MAS
2	66	Hitman
2	67	Medical
2	68	Vacance
2	69	Halloween
2	70	Dajeong
2	71	Gwoon
2	72	Dasom
2	73	Hair
2	74	SignaturePB
2	75	KAR98 Songhran
2	76	RPG7
2	77	Aitor Oso Negro Faca NOVA
2	78	Pig Hammer
2	79	TrenchKnife
2	80	Leopard
2	81	Wig
2	82	Shot Brown
2	83	Shot Black
2	84	SC-2010
2	85	PINDAD
2	86	Beret
2	87	Sun Glasses
2	88	Skull Warmer
2	89	Sunglasses
2	90	Faceguard
2	91	Pindad
2	92	Natasha Rein
3	0	Demonic
3	1	Dolphin
3	2	Cupid
3	3	Cerberus
4	0	Kunai Gamer
4	1	Kunai
4	2	Ballistic Knife
4	3	TrenchKnife
4	4	Butterfly Knife
4	5	Shark Knife
4	6	WP Smoke
4	7	WP Smoke D
4	8	WP Smoke Plus
4	9	Mini Axe
4	10	Keris
4	11	Arabian Sword
4	12	Frying Pan
4	13	Badmintor Racket
4	14	Chinese Cleaver
4	15	Goat Hammer
4	16	Bamboo Runcing
4	17	Monkey Hammer
4	18	Karambit
4	19	Aitor Oso Negro Faca NOVA
4	20	Mercury Saber
4	21	Ancient Thai Sword
4	22	Pig Hammer
4	23	Natasha
4	24	Queen
4	25	Dajeong
4	26	Gwoon
4	27	Dasom
4	28	Hair
4	29	Tarantula_FireFight
4	30	Tarantula_Chipao
4	31	Tarantula_BunnyGirl
4	32	Tarantula_Demolition
4	33	Tarantula_Bouncer
4	34	Vacance 2017 Viper Red
4	35	Ninja Rica
4	36	Nurse Rica
4	37	Chinese Dress Rica
4	38	Bunny Girl Rica
4	39	Army Chic Rica
4	40	Rider Rica
4	41	Hitman Red Bulls
4	42	Hitman D-Fox
4	43	Vacance 2017 Tarantula
4	44	Tarantula_Halloween
4	45	Tarantula_General
4	46	General Rica
4	47	Tarantula_Fanatic
4	48	PB Quinn Rica
4	49	Robot Santa Rica
4	50	Astrogirl Rica
4	51	Red Eye Rica
4	52	General Viper Red
4	53	Pilot Rica
4	54	Spy Rica
4	55	Rogue Warrior Rica
4	56	Valentine Witch Rica
4	57	Android Rica
4	58	Rugby Rica
4	59	Invasion Rica
4	60	High School Rica
4	61	Priest Rica
4	62	Muaythai Rica
4	63	Steam Punk Rica
4	64	Swimsuit 2017 Rica
4	65	Medic Rica
4	66	Rider Rica
4	67	Tarantula_Camocoat
4	68	Camocoat Rica
4	69	Ranger Rica
4	70	Halloween Nurse Tarantula
4	71	Psycho Nurse Rica
4	72	Rangda Rica
4	73	Racer Rica
4	74	Pharaoh Rica
4	75	Rudolph Rica
4	76	Bomb Squad Rica
4	77	Tarantula_EOD
4	78	Puppy Rica
4	79	Vampire Hunter Rica
4	80	Sweet Heart Rica
4	81	Shopholic Rica
4	82	Secret Agent Rica
4	83	VampireHunter Rica (Normal)
4	84	Archaeologist D-Fox
4	85	Diver Rica
4	86	Tarantula_Diver
4	87	Tarantula_BRMode
4	88	Shopholic Rica (Normal)
4	89	Diver Viper Red (Normal)
4	90	Wrestler Rica
4	91	Rica the Death in Black
4	92	Redeye Viper Red (Normal)
4	93	Coast Guard Viper Red (Normal)
4	94	Rash guard Rica
4	95	Rash guard Viper Red
4	96	Bat Girl Viper Red
4	97	Tarantula_BatGirl_Normal
4	98	ZombieButcher D-Fox (Normal)
4	99	Air Force Rica (Normal)
4	100	ARB-101 D-Fox
4	101	Badminton D-Fox (Normal)
4	102	Spacesuit Viper Red (Normal)
4	103	Medic Viper Red (Normal)
4	104	SteamPunk D-Fox (Normal)
4	105	Fusion Hanbok Viper Red
4	106	Fusion Hanbok Rica (Normal)
4	107	Pumpkin Viper Red
4	108	Sekhmet Viper Red (Normal)
4	109	WWII Officer Viper Red
4	110	WWII Officer Rica (Normal)
4	111	Office D-Fox
4	112	X-Mas Tree Dress Rica
4	113	WWII Nurse Rica
4	114	WW2 Soldier D-Fox (Normal)
4	115	Pig Mask Play D-Fox (Normal)
4	116	Zombie Killer Viper Red (Normal)
4	117	Afreeca Hunter Viper Red
4	118	Tarantula_AfreecanBuffalo_Normal
4	119	Persian Warrior Rica (Normal)
4	120	Valentine Girl Viper Red
4	121	Cat Rica
4	122	Terroris D-Fox
4	123	Vampire Rica
4	124	Santa Rica (Normal)
4	125	Natasha
4	126	Natasha Rein
4	127	Mermaid Rica
4	128	Natasha Superstar
4	129	Halloween Witch Rica
4	130	Viking Rica
4	131	Camouflage uniform D-Fox
4	132	KESGAB ViperRed (Normal)
4	133	Coast Guard D-Fox
4	134	Pirate Captain Rica
4	135	Tarantula_Biker
4	136	Spy Black Rica
4	137	Tracksuit Rica
4	138	Tarantula_FunkyGirl
4	139	FunkyGirl Viper Red (Normal)
4	140	Military D-Fox (Normal)
4	141	BulletProof Rica
4	142	Tarantula_BulletProof_Normal
4	143	Mafia Black Rica (Normal)
4	144	Berserker D-Fox
4	145	Sorceress Rica
4	146	Samurai Girl Rica
4	147	Wordcup Tarantula
4	148	Soccer Hide
4	149	Vacance 2017 Keen Eyes
4	150	Double Agent Keen Eyes
4	151	Zombie KeenEyes
4	152	Nurse Keen Eyes
4	153	Chinese Dress Keen Eyes
4	154	Bunny Girl Keen Eyes
4	155	Chou the Death in White
4	156	Army Agent Keen Eyes
4	157	Rider Keen Eyes
4	158	Vacance 2017 Hide
4	159	Ninja Chou
4	160	Hitman Acid Poll
4	161	Hitman Leopard
4	162	General Keen Eyes
4	163	Fanatic Keen Eyes
4	164	Space Keen Eyes
4	165	Santa Guard Keen Eyes
4	166	Red Eye KeenEyes
4	167	General Hide
4	168	Pilot KeenEyes
4	169	Rogue Agent Keen Eyes
4	170	Valentine Witch Keen Eyes
4	171	Android Keen Eyes
4	172	Rugby Keen Eyes
4	173	Invasion Keen Eyes
4	174	High School Chou
4	175	Highschool Keen Eyes
4	176	Priest Keen Eyes
4	177	Muaythai Keen Eyes
4	178	Steam Punk Keen Eyes
4	179	Swimsuit 2017 Keen Eyes
4	180	Medic KeenEyes
4	181	Rider Keen Eyes
4	182	Gangsta Keen Eyes
4	183	Camocoat Chou
4	184	Ranger KeenEyes
4	185	Ranger Chou
4	186	Halloween Nurse Keen Eyes
4	187	Psycho Nurse Chou
4	188	Pocong Chou
4	189	Pocong KeenEyes
4	190	Racer Chou
4	191	Racer Keen Eyes
4	192	Pharaoh Chou
4	193	Pharaoh Keen Eyes
4	194	Rudolph Keen Eyes
4	195	Rudolph Chou
4	196	Bomb Squad Chou
4	197	Bomb Squad Keen Eyes
4	198	Puppy Keen Eyes
4	199	Puppy Chou
4	200	Vampire Hunter Chou
4	201	Vampire Hunter KeenEyes
4	202	Sweet Heart Keen Eyes
4	203	Sweet Heart Chou
4	204	Shopholic Keen Eyes
4	205	Shopholic Chou
4	206	Secret Agent Chou
4	207	Secret Agent Keen Eyes
4	208	VampireHunter Chou (Normal)
4	209	Diver Chou
4	210	Diver Keen Eyes
4	211	Shopholic Chou (Normal)
4	212	Wrestler Chou
4	213	Wrestler KeenEyes (Normal)
4	214	Chou the Death in White
4	215	Vacance KeenEyes (Normal)
4	216	Rash guard Chou
4	217	Bat Girl Keen Eyes (Normal)
4	218	Airforce KeenEyes
4	219	Air Force Chou (Normal)
4	220	Keeneyes Ninja (Normal)
4	221	Libra KeenEyes (Normal)
4	222	Fusion Hanbok Chou (Normal)
4	223	Pumpkin KeenEyes (Normal)
4	224	WWII Officer Keen Eyes (Normal)
4	225	X-Mas Tree Dress Chou
4	226	WWII Nurse Keen Eyes
4	227	Keeneyes Madness2
4	228	Zombiekiller KeenEyes
4	229	Afreeca Hunter KeenEyes (Normal)
4	230	Skull Warrior KeenEyes
4	231	Stewardess KeenEyes
4	232	Persian Warrior KeenEyes
4	233	Valentine Gir Keen Eyes(Normal)
4	234	Cat Chou
4	235	Millitary police KeenEyes (Normal)
4	236	Vampire Chou
4	237	Santa Chou
4	238	Queen
4	239	Queen Rein
4	240	Valentine suit Keen Eyes
4	241	Valentine suit Chou (Normal)
4	242	Mermaid Chou
4	243	Queen Superboxer
4	244	Halloween Witch Chou (Normal)
4	245	Santa Hood Chou
4	246	Viking Chou
4	247	Valentine Prom Queen Chou
4	248	KESGAB KeenEyes
4	249	KESGAB KeenEyes (Normal)
4	250	New Kopassus KeenEyes (Normal)
4	251	Pirate Captain Chou
4	252	Biker KeenEyes (Normal)
4	253	Spy Black Chou
4	254	Skull Bride KeenEyes (Normal)
4	255	Christmas 2021 KeenEyes (Normal)
4	256	Tracksuit Chou
4	257	FunkyGirl KeenEyes
4	258	BulletProof Chou
4	259	Mafia Black Chou (Normal)
4	260	Knight Keen Eyes (Normal)
4	261	Tactical Keen Eyes
4	262	Tactical Keen Eyes (Normal)
4	263	Tactical Keen Eyes (Normal)
4	264	Dajeong Office FR
4	265	Dasom Office FR
4	266	Gwoon Office FR
4	267	Dajeong Office CT
4	268	Dasom Office CT
4	269	Gwoon Office CT
5	0	Medical
\.


--
-- TOC entry 6329 (class 0 OID 57928)
-- Dependencies: 316
-- Data for Name: system_game_rules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_game_rules (id, name) FROM stdin;
1	camp
2	haze
3	cnpb
4	79
5	DS
\.


--
-- TOC entry 6330 (class 0 OID 57935)
-- Dependencies: 317
-- Data for Name: system_internet_cafe_bonuses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_internet_cafe_bonuses (id, basic_exp, basic_gold, premium_exp, premium_gold) FROM stdin;
1	100	5000	120	9000
2	150	7000	310	18000
3	300	15000	500	42000
\.


--
-- TOC entry 6331 (class 0 OID 57947)
-- Dependencies: 318
-- Data for Name: system_item_statistics; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_item_statistics (seq, item_id, name, bullet_loaded, bullet_total, damage, fire_delay, helmet_penetrate, range) FROM stdin;
0	103002	AK-47 DualMag	30	240	33	0.1	85	140
1	103119	AK-47 Elite	45	225	33	0.09	85	160
2	103078	AK-47 DualMag	30	240	33	0.1	85	140
3	103009	AK-47 Gold	45	360	33	0.1	85	140
4	103054	AK-47 Gold	45	360	33	0.1	85	140
5	103124	AK-47 Gold	45	360	33	0.1	85	140
6	103059	AK-47 Non Ext	30	90	33	0.1	85	140
7	103072	AK-47 Silver	40	320	31	0.1	85	140
8	103122	AK-47 PBIC2013	45	225	33	0.09	85	160
9	103025	AK-47 Silver	40	320	33	0.1	85	140
10	103076	AK-47 Silver	40	320	33	0.1	85	140
11	103221	AK-47 SOPMOD Gold	45	225	33	0.09	85	160
12	103225	AK-47 SOPMOD Medical	45	225	33	0.09	85	160
13	103017	AK-47 Silver	40	320	33	0.1	85	140
14	103086	AK-47 Taiwan1	45	360	33	0.1	85	140
15	103015	AK-47 SOPMOD	30	150	33	0.09	85	160
16	103152	AK-47 SOPMOD BR Camo	45	225	33	0.09	85	160
17	103039	AK-47 SOPMOD	40	200	33	0.09	85	160
18	103074	AK-47 SOPMOD	30	150	33	0.09	85	160
19	103033	AK-47 SOPMOD	30	150	33	0.09	85	160
20	103099	AK-47 SOPMOD GRS	45	225	33	0.09	85	160
21	103041	AK-47 SOPMOD KingCobra	45	225	33	0.09	85	160
22	103126	AK-47 SOPMOD KingCobra	45	225	33	0.09	85	160
23	103101	AK-47 SOPMOD PBNC	45	225	33	0.09	85	160
24	103092	AK-47 SOPMOD R	30	150	33	0.09	85	160
25	103252	AK-47 SOPMOD Sakura	45	225	33	0.09	85	160
26	103058	GrenadeLauncher AK47	45	225	33	0.1	95	140
27	103125	GrenadeLauncher AK47	45	225	33	0.1	95	140
28	103068	GrenadeLauncher AK47 RED	45	235	35	0.1	95	140
29	103115	AN-94	30	150	31	0.08	85	160
30	103167	AN94 Gold	45	225	31	0.08	85	160
31	103036	AUG-A3	30	150	26	0.07	85	100
32	103040	AUG-A3 D.	40	200	26	0.07	85	100
33	103129	AUG-A3 BLOODY	45	225	26	0.07	85	100
34	103111	AUG A3 BR-Camo	45	225	30	0.07	85	100
35	103224	AUG A3 Basketball	45	225	26	0.07	85	100
36	103048	AUG-A3 Black	30	150	26	0.07	76	100
37	103107	AUG-A3 Black	30	150	26	0.07	76	100
38	103093	AUG A3 Blaze	40	200	26	0.07	85	100
39	103065	AUG A3 Blue	40	160	29	0.07	75	100
40	103195	AUG A3 Brazil	40	200	26	0.07	85	100
41	103155	AUG A3 Brazuca	45	225	30	0.07	85	100
42	103228	AUG A3 Camo-Soldier	40	200	26	0.07	85	100
43	103227	AUG A3 Cobra	45	225	26	0.07	85	100
44	103178	AUG A3 EvilCupid	45	225	26	0.07	85	100
45	103217	AUG A3 Dark-Days	45	225	26	0.07	85	100
46	103063	AUG A3 ESports	45	225	26	0.07	85	100
47	103075	AUG-A3	30	150	26	0.07	85	100
48	103210	AUG A3 Egypt	45	225	26	0.07	85	100
49	103028	AUG-A3	30	150	26	0.07	85	120
50	103183	AUG A3 GRS2	45	225	26	0.07	85	100
51	103037	AUG-A3 Gold	45	225	26	0.07	85	100
52	103130	AUG-A3 Gold BLOODY	45	225	30	0.07	85	100
53	103089	AUG-A3 Gold	45	225	30	0.07	85	100
54	103071	AUG-A3 IC	40	200	26	0.07	85	100
55	103106	AUG-A3 ITALIA	45	225	30	0.07	85	100
56	103147	AUG A3 Inferno	45	225	30	0.07	85	100
57	103211	AUG A3 Jordan	45	225	26	0.07	85	100
58	103131	AUG-A3 Latin3	45	225	30	0.07	85	100
59	103161	AUG A3 Latin3 Non-Logo	45	225	30	0.07	85	100
60	103207	AUG A3 Lebaran2015	30	150	26	0.07	85	100
61	103216	AUG A3 Mech	45	225	26	0.07	85	100
62	103184	AUG A3 NEWBORN 2015	45	225	30	0.07	85	100
63	103188	AUG A3 Ongame	45	225	30	0.07	85	100
64	103120	AUG-A3 PBIC2013	45	225	28	0.07	85	100
65	103219	AUG A3 PBIC2015	45	225	26	0.07	85	100
66	103214	AUG A3 PBNC2015	45	225	26	0.07	85	100
67	103148	AUG A3 PBNC5	45	225	30	0.07	85	100
68	103187	AUG A3 PBNC6	45	255	26	0.07	85	100
69	103215	AUG A3 PBTC2015	45	225	26	0.07	85	100
70	103163	AUG A3 PC Cafe	30	150	26	0.07	76	100
71	103189	AUG A3 Redemption	45	225	30	0.07	85	100
72	103251	AUG A3 Sakura	45	225	26	0.07	85	100
73	103212	AUG A3 Saudi	45	225	26	0.07	85	100
74	103181	Aug A3 sheep	45	225	30	0.07	85	100
75	103190	AUG A3 Summer	45	225	30	0.07	85	100
76	103112	AUG A3 Turkey	45	225	30	0.07	85	100
77	103213	AUG A3 UAE	45	225	26	0.07	85	100
78	103222	AUG A3 VeraCruz	45	225	26	0.07	85	100
79	103197	AUG A3 4Game	30	150	26	0.07	85	100
80	103198	AUG A3 4Game-SE	45	225	26	0.07	85	100
81	103245	AUG A3 Arena-Deluxe	30	150	26	0.07	76	100
82	103244	AUG A3 Arena-Normal	30	150	26	0.07	85	100
83	103128	AUG A3 Azerbaijan	45	225	26	0.07	85	100
84	103160	AUG A3 BR 4th Anniversary	45	225	26	0.07	85	100
85	103180	AUG A3 CNY-2015	45	225	28	0.07	85	100
86	103173	AUG A3 Cangaceiro	45	225	26	0.07	85	100
87	103250	AUG A3 Cupid	45	225	26	0.07	85	100
88	103240	AUG A3 DFN	45	225	26	0.07	85	100
89	103204	AUG A3 Emblem-Argentian	45	225	26	0.07	85	100
90	103200	AUG A3 Emblem-Bolivia	45	225	26	0.07	85	100
91	103205	AUG A3 Emblem-Chile	45	225	26	0.07	85	100
92	103202	AUG A3 Emblem-Columbia	45	225	26	0.07	85	100
93	103201	AUG A3 Emblem-Ecuador	45	225	26	0.07	85	100
94	103199	AUG A3 Emblem-Mexico	45	225	26	0.07	85	100
95	103206	AUG A3 Emblem-Peru	45	225	26	0.07	85	100
96	103203	AUG A3 Emblem-Venezuela	45	225	26	0.07	85	100
97	103097	AUG-A3 GRS	45	225	30	0.07	85	100
98	103108	AUG-A3 GRS EV	45	225	30	0.07	85	100
99	103104	AUG-A3 GSL	45	225	30	0.07	85	100
100	103149	AUG A3 GSL 2014	45	225	28	0.07	85	100
101	103186	AUG A3 GSL2015	45	225	26	0.07	85	100
102	103164	AUG A3 G E-Sports	45	225	28	0.07	85	100
103	103232	AUG A3 Halloween	45	225	26	0.07	85	100
104	103194	AUG A3 Independence	45	225	26	0.07	85	100
105	103171	AUG A3 Latin4	45	225	28	0.07	85	100
106	103234	AUG A3 Latin5	45	225	26	0.07	85	100
107	103193	AUG A3 LionFlame	45	225	26	0.07	85	100
108	103243	AUG A3 Monkey	45	225	26	0.07	85	100
109	103235	AUG A3 Obsidian	45	225	26	0.07	85	100
110	103159	AUG A3 PBIC2014	45	225	28	0.07	85	100
111	103196	AUG A3 PBST2015	45	225	28	0.07	85	100
112	103144	AUG A3 Russia	45	225	30	0.07	85	100
113	103192	AUG A3 Rose	45	225	26	0.07	85	100
115	103249	AUG A3 Silence	45	225	26	0.07	85	100
116	103238	AUG A3 Spy-Deluxe	45	225	26	0.07	85	100
117	103231	AUG A3 Steam	45	225	26	0.07	85	100
118	103142	AUG A3 1st-Garena	45	225	30	0.07	85	100
119	103109	AUG A3 TW1st	40	200	26	0.07	85	100
120	103110	AUG A3 TW1st	40	200	26	0.07	85	100
121	103165	AUG A3 Toy	45	225	26	0.07	85	100
122	103248	AUG A3 VeraCruz2016	45	225	26	0.07	85	100
123	103158	AUG A3 WOE	45	225	30	0.07	85	100
124	103241	AUG A3 Xmas2015	45	225	26	0.07	85	100
125	103005	F2000	30	150	26	0.07	76	120
126	103116	F2000 Reload	30	150	26	0.07	76	120
127	103032	F2000 SL	40	200	26	0.07	76	120
128	103077	F2000 SL	40	200	26	0.07	76	120
129	103046	F2000 SL	40	200	27	0.07	76	120
130	103049	FAMAS G2	25	150	24	0.06	85	100
131	103090	FAMAS G2M	25	150	24	0.06	85	100
132	103050	FAMAS G2 Commando	25	150	24	0.06	85	100
133	103062	FAMAS G2 Commando ESports	25	150	24	0.06	85	100
134	103105	FAMAS G2 Commando GSL	40	240	24	0.06	85	100
135	103064	FAMAS G2 Commando Gold	40	240	24	0.06	85	100
136	103091	Famas G2 Commando PBTN	25	150	25	0.06	85	100
137	103100	FAMAS G2 GRS	40	240	24	0.06	85	100
138	103113	FAMAS G2 GRS EV	40	240	24	0.06	85	100
139	103052	FAMAS G2 M203	25	150	24	0.06	85	100
140	103051	FAMAS G2 Scope	25	150	24	0.06	87	100
141	103087	FAMAS G2 Silver	30	195	24	0.06	85	100
142	103143	FG42	20	100	45	0.11	85	140
143	103145	FG42 Gold	30	150	45	0.11	85	140
144	103013	G36C	30	150	25	0.08	73	100
145	103038	G36C	40	200	25	0.08	73	100
146	103229	G36C Camo-Soldier	40	200	25	0.08	73	100
147	103146	G36C Elite	45	225	29	0.07	73	100
148	103027	G36C	30	150	25	0.08	73	100
149	103067	G36C NON EX	30	90	25	0.08	73	100
150	103029	G36C Silver	40	200	25	0.08	73	100
151	103034	G36C Silver	30	150	25	0.08	73	100
152	103031	G36C Silver	30	150	25	0.08	73	100
153	103102	HK417 12	30	150	33	0.08	85	160
154	103168	HK417 12 Gold	45	225	33	0.08	85	160
155	103004	K-2	30	90	27	0.08	55	140
156	103047	K-2	30	90	27	0.08	79	140
157	103011	K201	30	90	27	0.08	79	140
158	103236	K2C	30	150	28	0.07	80	140
159	103237	K2C Gold	45	225	28	0.07	80	140
160	103223	M14-EBR	20	100	42	0.13	95	140
161	103239	M14-EBR Gold	30	150	42	0.13	95	140
162	103045	M4-SR16-FC	50	250	26	0.07	76	100
163	103042	M4-SR16-LV1	50	250	26	0.07	76	100
164	103082	M4-SR16-LV1	50	250	26	0.07	76	100
165	103043	M4-SR16-LV2	50	250	26	0.07	76	100
166	103083	M4-SR16-LV2	50	250	26	0.07	76	100
167	103044	M4-SR16-LV3	50	250	26	0.07	76	100
168	103084	M4-SR16-LV3	50	250	26	0.07	76	100
169	103114	M4A1 Elite	45	225	26	0.07	85	100
170	103079	M4A1 Scope2	30	150	26	0.07	76	100
171	103103	M4-SR16-FC	50	250	26	0.07	76	100
172	103098	M4A1 GRS	45	225	26	0.07	76	100
173	103208	M4A1 GRS EV	45	225	26	0.07	76	100
174	103024	M4A1 Gold	45	225	26	0.07	76	100
175	103023	M4A1 Gold	45	225	26	0.07	76	100
176	103121	M4A1 PBIC2013	45	225	26	0.07	85	100
177	103010	M4A1 SE	45	225	26	0.07	76	100
178	103127	M4A1 SE	45	225	26	0.07	76	100
179	103080	M4A1 SE	45	225	26	0.07	76	100
180	103003	M4A1 Scope2	30	150	26	0.07	76	100
181	103021	M4A1 Silver	40	200	26	0.07	76	100
182	103081	M4A1 Silver	40	200	26	0.07	76	100
183	103022	M4A1 White	30	150	26	0.07	76	100
184	103055	M4A1 White	30	150	26	0.07	76	100
185	103060	M4 NON EXT	30	90	26	0.07	76	100
186	103053	Pindad SS2 V4	30	120	27	0.07	82	75
188	103156	Pindad SS2 V4 Gold	45	180	27	0.07	82	75
189	103118	Pindad SS2 V4 Reload	30	150	26	0.07	82	100
190	103226	SC-2010 Medical	45	225	30	0.08	85	105
191	103191	SC-2010 Rose	45	225	30	0.08	85	105
192	103242	SC-2010 Xmas2015	45	225	30	0.08	85	105
193	103069	SCAR-H CQC	20	100	29	0.1	76	80
194	103094	SCAR-L Cabine	30	150	26	0.07	85	100
195	103175	SCAR-L Cabine	40	200	26	0.07	85	100
196	103170	SCAR-L Cabine Gold	45	225	26	0.07	85	100
197	103096	SCAR-L FC	30	150	26	0.07	95	100
198	103218	SCAR-L FC PBNC2015 US	45	225	26	0.07	95	100
199	103095	SCAR-L Recon	30	150	26	0.07	85	100
200	103176	SCAR-L Recon	40	200	26	0.07	85	100
203	103153	SC-2010	30	150	30	0.08	85	105
204	103154	SC-2010 Gold	45	225	30	0.08	85	105
205	103185	SC-2010 NEWBORN 2015	45	225	30	0.08	85	105
206	103166	SC-2010	40	200	30	0.08	85	105
209	103001	SG550 DotSight	30	150	30	0.09	82	160
210	103018	SG550 MB	30	150	30	0.09	82	160
211	103030	SG550 MB	30	150	30	0.09	82	160
212	103066	SG550 NON EX	30	90	30	0.09	82	160
213	103026	SG550 MB	30	150	30	0.09	82	160
214	103117	SG550 Reload	30	150	33	0.09	82	160
215	103073	SG550 SE	45	225	30	0.09	82	160
216	103019	SG550 Silver	40	200	30	0.09	82	160
217	103056	SG550 Silver	40	200	30	0.09	82	160
218	103020	SG550 White	30	150	30	0.09	82	160
220	103123	TAR-21	30	180	25	0.06	85	100
221	103151	TAR-21 BR Camo	45	225	25	0.06	85	100
222	103169	TAR-21 Gold	45	225	25	0.06	85	100
223	103150	TAR-21 Midnight	40	225	25	0.06	85	100
224	103162	Tar-21 Midnight Non-Logo	40	225	25	0.06	85	100
225	103182	TAR-21 Sheep	45	225	25	0.06	85	100
226	103057	vz52	15	75	56	0.16	73	160
227	103209	Vz52 Black-Pearl	23	115	56	0.16	73	160
228	103174	XM8	30	150	25	0.07	73	100
229	103177	XM8 Gold	45	225	25	0.07	73	100
230	5009001	C4	1	1	100	5	100	35
231	5009002	C4	1	1	100	5	100	35
232	5009016	CrownWatermelon	1	1	100	5	100	35
233	5009004	DummyLV1	1	1	90	5	100	35
234	5009005	DummyLV2	1	1	100	5	100	35
235	5009006	DummyLV3	1	1	100	5	100	35
236	5009007	DummyLV4	1	1	100	5	100	35
237	5009003	DummyLV1	1	1	100	5	100	35
238	5009009	SentryGunLV1	1	1	100	5	100	35
239	5009010	SentryGunLV2	1	1	100	5	100	35
240	5009011	SentryGunLV3	1	1	100	5	100	35
241	5009012	SentryGunLV4	1	1	100	5	100	35
242	5009008	SentryGunLV1	1	1	100	5	100	35
243	5009015	SkillShop	1	1	100	5	100	35
244	5009013	SupplyAmmo	1	1	100	5	100	35
245	5009014	SupplyHP	1	1	100	5	100	35
246	301022	Compound Bow Blue Arrow	3	3	47	1	75	120
247	411023	Compound Bow Blue GrenadeArrow	3	3	0	0.5	100	20
248	411022	Compound Bow Blue GrenadeArrow	1	1	80	0.5	95	20
249	411020	Compound Bow Blue GrenadeArrow	1	1	0	0.5	94	20
250	411021	Compound Bow Blue GrenadeArrow	1	1	1	0.5	94	20
256	119010	M-7	0	0	40	0.4	43	2
257	119011	M-7	0	0	40	0.8	43	8
258	119021	M-7	0	0	85	0.4	43	2
259	119022	M-7	0	0	120	0.8	43	9.5
260	119015	M-7	0	0	70	0.4	43	2
261	119016	M-7	0	0	120	0.8	43	8
262	119017	M-7	0	0	0	0.4	43	1.5
263	119018	M-7	0	0	60	0.4	43	1.5
264	119019	M-7	0	0	55	0.4	43	1.5
265	119020	M-7	0	0	40	0.4	43	100
266	119013	M-7	0	0	30	0.4	43	1.5
267	119012	M-7	0	0	70	0.4	43	1.5
268	119001	M-7	0	0	70	0.4	43	1.5
269	119023	M-7	0	0	0	0.4	43	1.5
270	119024	M-7	0	0	70	0.4	43	1.5
271	119002	M-7	0	0	30	0.4	43	1.5
272	119014	M-7	0	0	55	0.4	43	1.5
273	119007	M-7	0	0	25	0.4	43	1.5
274	119025	M-7	0	0	90	0.4	43	1.5
275	119026	M-7	0	0	60	0.4	43	100
276	119006	M-7	0	0	10	0.4	43	100
277	119003	M-7	0	0	100	0.4	43	3.5
278	119005	M-7	0	0	200	0.4	43	1.5
279	119004	M-7	0	0	20	0.4	43	30
280	119008	M-7	0	0	25	0.8	43	6
281	119009	M-7	0	0	10	0	43	1.7
283	135001	Cerberus Shotgun	36	36	44	1.5	30	65
284	213008	ColtPython Black-Pearl	11	44	47	0.29	79	45
287	214004	DesertEagle Gold	21	63	28	0.35	58	45
288	214010	DesertEagle Gold	21	63	28	0.35	58	45
289	214015	DesertEagle BR Camo	21	63	28	0.35	58	45
291	214011	DesertEagle GRS	21	63	28	0.35	58	45
292	214016	DesertEagle G E-Sports	21	63	28	0.35	58	45
293	315003	BoneKnife	0	0	49	1.2	43	1.5
294	315010	BoneKnife Camo-Soldier	0	0	49	1.2	43	1.5
295	315005	BoneKnife GRS	0	0	49	1.2	43	1.5
296	315007	BoneKnife GRS2	0	0	49	1.2	43	1.5
297	315009	BoneKnife PBNC2015	0	0	49	1.2	43	1.5
298	315008	Kunai Dual	10	10	65	0.05	60	1.7
299	118004	Uzi	60	300	19	0.08	80	60
300	118006	Uzi Micro	60	300	15	0.07	80	56
301	118009	Uzi Micro	60	300	14	0.07	80	55
303	118005	Uzi Mini	60	300	17	0.07	80	58
304	118013	Uzi Mini Gold	80	400	17	0.07	80	58
305	118008	Uzi Mini	60	300	16	0.07	80	57
306	118007	Uzi	60	300	18	0.08	80	59
307	214007	HK45 Dual	20	60	21	0.32	58	42
308	214012	HK45 Dual Halloween	30	90	21	0.32	58	42
309	118001	KrissSuperV	60	60	21	0.06	80	60
310	118024	KrissSuperV 4th Anniversary	60	60	21	0.06	80	60
311	118068	KrissSuperV Basketball	60	60	21	0.06	80	60
312	118012	KrissSuperV Batik	60	60	21	0.06	80	60
313	118015	KrissSuperV Batik	60	60	21	0.06	80	60
314	118010	KrissSuperV Black	60	60	21	0.06	80	60
315	118022	KrissSuperV Black	60	60	21	0.06	80	60
316	118035	KrissSuperV Brazuca	60	60	21	0.06	80	60
317	118047	KrissSuperV CNY-2015	60	60	22	0.06	80	60
318	118036	KrissSuperV Champion	60	60	21	0.06	80	60
319	118046	KrissSuperV EvilCupid	60	60	21	0.06	80	60
320	118078	KrissSuperV Cupid	60	60	21	0.06	80	60
321	118003	KrissSuperV	60	60	21	0.06	80	60
322	118073	KrissSuperV DFN	60	60	21	0.06	80	60
323	118062	KrissSuperV Dark-Days	60	60	21	0.06	80	60
324	118018	KrissSuperV	60	60	21	0.06	80	60
325	118014	KrissSuperV ESports	60	60	21	0.06	80	60
326	118020	KrissSuperV GRS	60	60	21	0.06	80	60
327	118048	KrissSuperV GRS2	60	60	21	0.06	80	60
328	118023	KrissSuperV GRS EV	60	60	21	0.06	80	60
329	118021	KrissSuperV GSL	60	60	21	0.06	80	60
330	118031	KrissSuperV GSL 2014	60	60	21	0.06	80	60
331	118041	KrissSuperV G E-Sports	60	60	21	0.06	80	60
332	118002	KrissSuperV G	60	60	21	0.06	80	60
333	118071	KrissSuperV Halloween	60	60	21	0.06	80	60
334	118055	KrissSuperV Harimau	60	60	21	0.06	80	60
335	118017	KrissSuperV IC	60	60	21	0.06	80	60
336	118030	KrissSuperV Inferno	60	60	21	0.06	80	60
337	118061	KrissSuperV Mech	60	60	21	0.06	80	60
338	118032	KrissSuperV Midnight	60	60	21	0.06	80	60
339	118038	KrissSuperV Midnight Non-Logo	60	60	21	0.06	80	60
340	118077	KrissSuperV Monkey	60	60	21	0.06	80	60
341	118049	KrissSuperV NEWBORN 2015	60	60	21	0.06	80	60
342	118072	KrissSuperV Obsidian	60	60	21	0.06	80	60
343	118052	Kriss S V Ongame	60	60	21	0.06	80	60
344	118025	KrissSuperV PBIC2013	60	60	21	0.06	80	60
345	118064	KrissSuperV PBIC2015	60	60	21	0.06	80	60
346	118059	KrissSuperV PBNC2015	60	60	21	0.06	80	60
347	118051	KrissSuperV Silence PBNC6	60	60	21	0.06	80	60
348	118040	KrissSuperV PBSC2014	60	60	21	0.06	80	60
349	118060	KrissSuperV PBTC2015	60	60	21	0.06	80	60
350	118019	Kriss S V PBTN	60	60	21	0.06	80	60
351	118039	KrissSuperV PC-Cafe	60	60	21	0.06	80	60
352	118029	KrissSuperV Russia	60	60	21	0.06	80	60
353	118058	KrissSuperV Red	60	60	22	0.06	80	60
354	118053	KrissSuperV Redemption	60	60	21	0.06	80	60
355	118026	KrissSuperV Silence	60	60	21	0.06	80	60
356	118079	KrissSuperV Sakura	60	60	21	0.06	80	60
357	118067	KrissSuperV Sheep	60	60	21	0.06	80	60
358	118070	Kriss S V Steam	60	60	21	0.06	80	60
359	118054	KrissSuperV Summer	60	60	21	0.06	80	60
361	118042	KrissSuperV Toy	60	60	21	0.06	80	60
362	118027	KrissSuperV Turkey	60	60	21	0.06	80	60
363	118016	Kriss Vector SV	60	60	21	0.06	80	60
364	118037	KrissSuperV WOE	60	60	21	0.06	80	60
365	118045	KrissSuperV Xmas	60	60	22	0.06	80	60
366	118075	KrissSuperV Xmas2015	60	60	21	0.06	80	60
367	315001	M-9	0	0	45	1.2	43	1.5
368	315002	M-9	0	0	45	1.2	43	1.5
369	315004	M-9	0	0	45	1.2	43	1.5
370	315006	M-9 PBNC	0	0	45	1.2	43	1.5
371	315011	M-9 VeraCruz2016	0	0	45	1.2	43	1.5
372	214001	MK23	24	72	19	0.3	58	40
373	214005	MK23	32	98	19	0.3	58	40
374	214008	MK23	24	72	19	0.3	58	40
375	118065	OA-93 Cobra	60	60	22	0.06	80	60
376	118066	OA-93 Medical	60	60	22	0.06	80	60
377	118076	OA-93 Xmas2015	60	60	22	0.06	80	60
378	118033	OA-93	60	60	22	0.06	80	60
379	118069	OA-93 Basketball	60	60	22	0.06	80	60
380	118074	OA-93 DFN	60	60	22	0.06	80	60
381	118050	OA-93 GSL2015	60	60	22	0.06	80	60
382	118034	OA-93 Gold	60	60	22	0.06	80	60
383	118056	OA-93 Independence	60	60	22	0.06	80	60
384	118063	OA-93 PBNC2015 US	60	60	22	0.06	80	60
385	118057	OA-93 PBST2015	60	60	22	0.06	80	60
386	118044	OA-93 Xmas	60	60	23	0.06	80	60
387	118043	OA-93	60	60	21	0.06	80	60
388	213001	P99	12	48	20	0.16	55	40
389	213003	P99	16	64	20	0.16	55	40
390	213006	P99	16	64	20	0.16	55	40
391	213005	P99	12	48	20	0.16	55	40
392	213007	P99 Reload	12	48	23	0.16	55	40
393	213002	P99 Silver	16	64	20	0.16	55	40
394	213004	P99 Silver	16	64	20	0.16	55	40
395	214017	Scorpion Vz61	40	160	16	0.08	75	50
396	214018	Scorpion Vz61 Gold	60	240	16	0.08	75	50
397	411001	GrenadeShell	1	0	65	0.5	95	30
398	411008	GrenadeShell	1	0	65	0.5	95	30
399	411019	GrenadeShell	1	0	65	0.5	95	30
400	411013	GrenadeShell	1	0	65	0.5	95	30
401	411002	GrenadeShell	1	2	65	0.5	95	30
402	411026	GrenadeShell	1	0	0	0.5	95	30
403	411027	GrenadeShell	1	0	0	0.5	95	30
404	411007	GrenadeShell	1	0	65	0.5	95	30
405	411014	GrenadeShell	1	0	50	0.5	95	30
406	411025	GrenadeShell	1	0	50	0.5	95	30
407	411011	GrenadeShell	1	0	42	0.5	95	30
408	411015	GrenadeShell	1	0	65	0.5	95	30
409	411006	GrenadeShell	1	0	65	0.5	95	30
410	411005	GrenadeShell	1	0	65	0.5	95	30
411	411012	GrenadeShell	1	0	25	0.6	95	30
412	411024	GrenadeShell	1	0	50	0.5	95	30
413	411009	PoisonGrenade	1	0	20	0.5	95	20
414	411017	GrenadeShell	1	0	65	0.5	95	30
415	411028	GrenadeShell	1	0	65	0.5	95	30
416	411004	RPG7Shell	1	0	2100	0.5	95	30
417	411003	RPG7Shell	1	0	1500	0.5	95	30
418	411016	RPG7Shell	1	0	2100	0.5	95	30
419	323007	BallockKnuckle	0	0	35	0.1	50	1.65
420	323001	BarefistKnuckle	0	0	32	0.1	50	1.4
421	323002	BlackKnuckle	0	0	35	0.1	50	1.5
422	323003	BrassKnuckle	0	0	35	0.1	50	1.5
423	323009	Garenaknuckle	0	0	35	0.1	50	1.5
424	323005	PumpkinKnuckle	0	0	35	0.1	50	1.5
425	323004	SilverKnuckle	0	0	37	0.1	50	1.5
426	323006	SpikedKnuckle	0	0	35	0.1	60	1.5
427	323010	Knuckle Holloween	0	0	35	0.1	50	1.5
428	110004	L86 LSW	75	300	26	0.07	76	120
429	110010	L86 LSW XMAS	113	450	26	0.07	76	120
430	110005	MK46 SteadyAim	150	300	25	0.08	79	120
431	110009	MK46 SteadyAim	150	200	25	0.08	79	120
432	110002	MK46 Silver	195	390	25	0.08	79	120
433	110001	MK46 SteadyAim	150	300	25	0.08	79	120
434	110003	RPD	100	300	33	0.1	85	160
435	110006	RPD	100	300	33	0.1	85	160
436	110008	RPD	100	300	33	0.1	85	160
437	110007	RPD Silver	130	390	33	0.1	85	160
438	110011	Ultimax-100	100	200	28	0.08	85	120
439	110012	Ultimax-100 Gold	150	300	28	0.08	85	120
440	110013	Ultimax-100 Madness	150	300	28	0.08	85	120
441	301041	Arabian sword	0	0	88	0.55	56	2.2
442	301049	Arabian sword2	0	0	88	0.55	56	2.2
443	301082	Arabian Sword Midnight	0	0	88	0.55	56	2.2
444	301064	BadmintonRacket	0	0	88	0.55	56	2
445	301018	BallisticKnife	5	5	60	0.8	60	1.5
446	301037	BallisticKnife GRS	5	5	60	0.8	60	1.5
447	301039	Ballistic	5	1	60	0.8	60	70
448	301020	Ballistic	5	1	60	0.8	60	70
450	301114	BallisticKnife Spy-Deluxe	5	5	60	0.8	60	1.5
451	301116	Ballistic Spy-Deluxe	5	1	60	0.8	60	70
453	301103	Bamboo-Runcing	0	0	85	0.6	70	3
454	301016	BoneKnife	0	0	64	0.4	43	1.5
455	301109	BoneKnife Camo-Soldier	0	0	64	0.4	43	1.5
456	301040	BoneKnife GRS	0	0	64	0.4	43	1.5
457	301075	BoneKnife GRS2	0	0	64	0.4	43	1.5
458	301102	BoneKnife PBNC2015	0	0	64	0.4	43	1.5
459	301122	Butterfly Knife	0	0	86	0.5	56	1.5
460	301024	CandyCane	0	0	40	0.2	56	2
461	301058	ChineseCleaver	3	3	86	1	46	1.7
462	301073	ChineseCleaver CNY-2015	5	5	86	1	46	1.7
463	301074	ChineseCleaver CNY-2015	5	5	86	1	46	70
464	301060	ChineseCleaver	3	3	86	1	46	70
465	301061	ChineseCleaver	30	30	86	1	46	1.7
466	301062	ChineseCleaver	30	30	86	1	46	70
467	301105	Cutlass Black-Pearl	0	0	84	1.6	47	2
468	301066	Death-Scythe	0	0	92	1	65	2.85
469	301017	FangBlade	0	0	88	0.55	56	2.2
470	301124	FangBlade Arena-Deluxe	0	0	88	0.55	56	2.2
471	301123	FangBlade Arena-Normal	0	0	88	0.55	56	2.2
472	301052	FangBlade Brazuca	0	0	88	0.55	56	2.2
473	301108	Fangblade Cobra	0	0	88	0.55	56	2.2
474	301051	Fang Blade GSL 2014	0	0	88	0.55	56	2.2
475	301057	FangBlade Inferno	0	0	88	0.55	56	2.2
476	301067	FangBlade Latin4	0	0	88	0.55	56	2.2
477	301113	FangBlade Latin5	0	0	88	0.55	56	2.2
478	301077	FangBlade NEWBORN 2015	0	0	88	0.55	56	2.2
479	301079	FangBlade Ongame	0	0	88	0.55	56	2.2
480	301050	FangBlade PBNC5	0	0	88	0.55	56	2.2
481	301078	FangBlade PBNC6	0	0	88	0.55	56	2.2
482	301094	FangBlade PBST2015	0	0	88	0.55	56	2.2
483	301127	FangBlade Sakura	0	0	88	0.55	56	2.2
484	301101	Fangblade PBNC2015	0	0	88	0.55	56	2.2
485	301025	Spetnatz Field Shovel	2	2	108	0.6	46	1.95
486	301063	Spetnatz Field Shovel	2	2	108	0.6	46	70
487	301080	Spetnatz Field Shovel Royal	6	6	108	0.6	46	1.95
488	301081	Spetnatz Field Shovel Royal	6	6	108	0.6	46	70
491	301014	GH5007	0	0	72	0.5	47	1.9
492	301095	GH5007 4Game	0	0	72	0.5	47	1.9
493	301096	GH5007 4Game-SE	0	0	72	0.5	47	1.9
494	301093	GH5007 Brazil	0	0	72	0.5	47	1.9
495	301070	GH5007 Cangaceiro	0	0	72	0.5	47	1.9
496	301119	GH5007 DFN	0	0	72	0.5	47	1.9
497	301043	GH5007 Gold	0	0	72	0.5	47	1.9
498	301044	GH5007 PBSC2013	0	0	72	0.5	47	1.9
499	301059	GH5007 PBSC2013 Non-Logo	0	0	72	0.5	47	1.9
500	301084	GH5007 Rose	0	0	72	0.5	47	1.9
501	301106	GH5007 VeraCruz	0	0	72	0.5	47	1.9
502	301071	Stick Goat	4	4	108	0.6	46	1.95
503	301072	Stick Goat	3	3	108	0.6	46	70
504	301098	HairDryer	99	99	30	1	46	1.7
505	301099	HairDryer	1	1	30	1	46	70
506	301031	Hak	0	0	75	0.9	43	1.5
507	301003	Hak	0	0	75	0.9	43	1.5
508	301029	Hak	0	0	75	0.9	43	1.5
509	301030	Hak	0	0	75	0.9	43	1.5
510	301045	Hak	0	0	75	0.9	43	1.5
511	301032	Hak	0	0	75	0.9	43	1.5
512	301010	Hak	0	0	75	0.9	43	1.5
513	301069	Ice Fork	0	0	86	0.5	47	2.2
515	301021	Keris	0	0	86	0.83	65	1.7
516	301065	Keris G E-Sports	0	0	86	0.83	65	1.7
517	301104	Keris PBIC2015	0	0	88	0.83	65	1.7
518	301023	Keris SE	0	0	88	0.83	65	1.7
519	301047	Keris XMAS	0	0	88	0.83	65	1.7
520	301004	Kukrii	0	0	84	0.6	47	2
521	301011	Kukrii	0	0	84	0.6	47	2
522	301026	Kukrii	0	0	84	0.6	47	2
523	301046	Kukri Turkey	0	0	84	0.6	47	2
524	301107	Kunai Dual	0	0	65	0.05	43	70
525	301001	M-7	0	0	60	0.4	43	1.5
526	301036	M-7	0	0	60	0.4	43	1.5
527	301117	M-7	0	0	60	0.4	43	1.5
528	301118	M-7	0	0	60	0.4	43	1.5
529	301009	M-7 Gold	0	0	60	0.4	43	1.5
530	301033	M-7	0	0	60	0.4	43	1.5
531	301034	M-7	0	0	60	0.4	43	1.5
532	301035	M-7	0	0	60	0.4	43	1.5
533	301002	M-9	0	0	64	0.4	43	1.5
534	301042	M-9 PBNC	0	0	64	0.4	43	1.5
535	301125	M-9 VeraCruz2016	0	0	64	0.4	43	1.5
536	301090	Arabian sword	0	0	35	0.55	56	2.2
537	301091	Death-Scythe	0	0	70	1	65	2.85
538	301088	FangBlade	0	0	40	0.55	56	2.2
539	301092	GH5007	0	0	40	0.5	47	1.9
540	301089	Keris	0	0	35	0.83	65	1.7
541	301086	Kukrii	0	0	35	0.6	47	2
542	301085	M-7	0	0	30	0.4	43	1.5
543	301007	MiniAxe	2	2	60	1	46	1.7
544	301012	MiniAxe	2	2	60	1	46	1.7
545	301006	MiniAxe	1	1	60	1	46	70
546	301013	MiniAxe	1	1	60	1	46	70
547	301028	MiniAxe	1	1	60	1	46	70
549	301027	MiniAxe	2	2	60	1	46	1.7
550	301120	Stick Monkey	4	4	108	0.6	46	1.95
551	301121	Stick Monkey	3	3	108	0.6	46	70
553	202022	Colt45	7	28	25	0.2	83	55
554	202031	Colt45	7	28	25	0.2	83	55
555	202007	ColtPython	7	28	47	0.29	79	45
556	202080	ColtPython Arena-Deluxe	7	28	47	0.29	79	45
557	202079	ColtPython Arena-Normal	7	28	47	0.29	79	45
558	202060	ColtPython Brazil	7	28	47	0.29	79	45
559	202049	ColtPython Brazuca	11	44	47	0.29	79	45
560	202012	ColtPython	7	28	47	0.29	79	45
561	202017	ColtPython Gold	11	44	47	0.29	79	45
562	202018	ColtPython Gold	14	53	47	0.29	79	45
563	202010	ColtPython Gold	7	28	47	0.29	79	45
564	202076	ColtPython Latin5	11	44	47	0.29	79	45
565	202020	ColtPython	7	28	47	0.29	79	45
566	202067	ColtPython PBNC2015	11	44	47	0.29	79	45
567	202040	ColtPython PBNC5	11	44	47	0.29	79	45
568	202056	ColtPython PBNC6	11	44	47	0.29	79	45
569	202059	ColtPython Rose	11	44	47	0.29	79	45
570	202082	ColtPython Sakura	11	44	47	0.29	79	45
571	202058	ColtPython Summer	11	44	47	0.29	79	45
572	202052	ColtPython Toy	11	44	47	0.29	79	45
573	202072	ColtPython VeraCruz	11	44	47	0.29	79	45
574	202001	DesertEagle	7	28	28	0.29	79	45
575	202048	DesertEagle BR Camo	11	44	28	0.29	79	45
576	202030	DesertEagle	7	28	28	0.29	79	45
577	202032	DesertEagle GRS	11	44	28	0.29	79	45
578	202051	DesertEagle G E-Sports	11	44	28	0.29	79	45
579	202008	DesertEagle Gold	11	44	28	0.29	79	45
580	202064	DesertEagle Lebaran2015	7	35	33	0.29	79	45
581	202057	DesertEagle Ongame	9	36	28	0.29	79	45
582	202005	DesertEagle REF	11	44	28	0.29	79	45
583	202036	DesertEagle Reload	7	35	33	0.29	79	45
584	202011	Glock18	17	68	17	0.09	55	45
585	202021	Glock18	20	80	17	0.09	55	45
586	202062	Glock18 4Game	17	68	17	0.09	55	45
587	202063	Glock18 4Game-SE	25	100	17	0.09	55	45
588	202039	Glock18 Azerbaijan	20	80	17	0.09	55	45
589	202047	Glock18 EX BR Camo	25	100	17	0.09	55	45
590	202071	Glock18 Gold	25	100	17	0.09	55	45
591	202033	Glock18 PBNC	25	100	17	0.09	55	45
592	202061	Glock18 PBST2015	20	80	17	0.09	55	45
593	202037	Glock18 Ex Turkey	20	80	17	0.09	55	45
594	202025	HK45 Dual	10	30	22	0.4	79	45
595	202038	HK45 Dual Halloween	10	30	22	0.4	79	45
597	202003	K5	12	48	17	0.22	38	45
598	202009	K5	12	48	17	0.22	55	45
599	202024	Kriss Vector SDP	13	39	17	0.07	55	40
600	202074	Kriss Vector SDP Camo-Soldier	17	51	17	0.07	55	40
601	202069	Kriss Vector SDP Dark-Days	20	60	17	0.07	55	40
602	202035	MK23 Reload	12	48	23	0.16	64	45
604	202002	MK23	12	48	20	0.16	64	45
605	202019	MK23	16	64	20	0.16	64	45
606	202027	MK23 SILVER	16	64	20	0.16	64	45
607	202077	MK23 Spy-Deluxe	16	64	20	0.16	64	45
608	202006	P99	12	48	17	0.16	55	40
609	202073	Taurus 454SS Scope Cobra	8	40	75	0.1	79	55
610	202013	Taurus 454SS 2M	5	25	64	0.1	79	45
611	202014	Taurus 454SS 5M	5	25	71	0.1	79	45
612	202015	Taurus 454SS 8M	5	25	75	0.1	79	45
613	202016	Taurus 454SS Scope	5	25	75	0.1	79	50
614	202068	Taurus 454SS Scope Mech	8	40	75	0.1	79	50
615	202070	Taurus 454SS Scope PBIC2015	8	40	75	0.1	79	55
616	202034	Tarus 454SS Scope PBSC2013	8	40	75	0.1	79	55
617	202050	Tarus 454SS Scope PBSC2013 Non-Logo	8	40	75	0.1	79	55
618	202081	Taurus 454SS Scope VeraCruz2016	8	40	75	0.1	79	50
619	202029	GL 06	1	3	50	0.5	95	40
620	202054	GL 06 CNY-2015	1	5	50	0.5	95	40
621	202026	HK69	1	3	42	0.5	95	30
622	202028	M79	1	3	25	0.6	95	45
624	116002	RPG7	1	3	2100	0.3	100	70
625	116003	RPG7 Boss	1	1	1000	0.3	100	70
626	116001	RPG7 Outpost	1	1	2100	0.3	100	70
627	104096	AKS74U Reload	30	210	24	0.07	85	65
628	104033	AKS74U	30	210	26	0.09	85	60
629	104076	AKS74U	30	210	26	0.09	85	60
630	104193	GrenadeLauncher EVO-3	30	210	23	0.05	57	100
631	104194	GrenadeLauncher EVO-3 Gold	45	225	23	0.05	57	100
632	104006	K-1	30	120	23	0.08	51	70
633	104021	K-1 SE	40	280	23	0.08	73	70
634	104003	K-1	30	210	23	0.08	73	70
635	104013	KrissSuperV	30	210	21	0.06	80	60
636	104101	KrissSuperV 4th Anniversary	45	315	21	0.06	80	60
637	104102	KrissSuperV 4th Anniversary	30	210	21	0.07	80	60
638	104223	KrissSuperV Basketball	45	315	21	0.06	80	60
639	104224	KrissSuperV Basketball	35	210	21	0.07	80	60
640	104052	KrissSuperV Batik	30	210	21	0.06	80	60
641	104047	KrissSuperV Batik D	40	280	21	0.06	80	60
642	104053	KrissSuperV Batik	30	210	21	0.07	80	60
643	104048	KrissSuperV Batik	40	280	21	0.07	80	60
644	104039	KrissSuperV Black	30	210	21	0.06	80	60
645	104040	KrissSuperV Black	30	210	21	0.07	80	60
646	104090	KrissSuperV Black	30	210	21	0.06	80	60
647	104091	KrissSuperV Black	30	210	21	0.07	80	60
648	104139	KrissSuperV Brazuca	45	315	21	0.06	80	60
649	104140	KrissSuperV Brazuca	35	210	21	0.07	80	60
650	104172	KrissSuperV CNY-2015	45	315	21	0.06	80	60
651	104173	KrissSuperV CNY-2015	45	315	21	0.06	80	60
652	104142	KrissSuperV Champion	30	210	21	0.06	80	60
653	104143	KrissSuperV Champion	30	210	21	0.07	80	60
654	104170	KrissSuperV EvilCupid	45	315	21	0.06	80	60
655	104171	KrissSuperV EvilCupid	30	210	21	0.07	80	60
656	104005	KrissSuperV Cupid	45	315	21	0.06	80	60
657	104018	KrissSuperV Cupid	35	210	21	0.07	80	60
658	104031	KrissSuperV	40	280	21	0.06	80	60
659	104245	KrissSuperV DFN	45	315	21	0.06	80	60
660	104246	KrissSuperV DFN	35	210	21	0.07	80	60
661	104212	KrissSuperV Dark-Days	45	315	21	0.06	80	60
662	104213	KrissSuperV Dark-Days	45	315	21	0.07	80	60
663	104012	KrissSuperV	30	210	21	0.07	80	60
664	104030	KrissSuperV	40	280	21	0.07	80	60
665	104050	KrissSuperV ESports	45	315	21	0.06	80	60
666	104051	KrissSuperV ESports	30	210	21	0.06	80	60
667	104065	KrissSuperV	30	210	21	0.06	80	60
668	104073	KrissSuperV	30	210	21	0.07	80	60
669	104019	KrissSuperV	30	210	21	0.06	80	60
670	104083	KrissSuperV GRS	45	315	21	0.06	80	60
671	104175	KrissSuperV GRS2	45	315	21	0.06	80	60
672	104176	KrissSuperV GRS2	45	315	21	0.06	80	60
673	104084	KrissSuperV GRS	45	315	21	0.06	80	60
674	104093	KrissSuperV GRS EV	45	315	21	0.06	80	60
675	104094	KrissSuperV GRS EV	45	315	21	0.06	80	60
676	104087	KrissSuperV GSL	45	315	21	0.06	80	60
677	104130	KrissSuperV GSL 2014	45	315	21	0.06	80	60
678	104131	KrissSuperV GSL 2014	45	315	21	0.07	80	60
679	104088	KrissSuperV GSL	45	315	21	0.06	80	60
680	104155	KrissSuperV G E-Sports	45	315	21	0.06	80	60
681	104156	KrissSuperV G E-Sports	35	210	21	0.07	80	60
682	104026	KrissSuperV G	45	315	21	0.06	80	60
683	104028	KrissSuperV G	35	210	21	0.07	80	60
684	104237	KrissSuperV Halloween	45	315	21	0.06	80	60
685	104238	KrissSuperV Halloween	35	210	21	0.07	80	60
686	104196	KrissSuperV Harimau	45	315	21	0.06	80	60
687	104197	KrissSuperV Harimau	35	210	21	0.07	80	60
688	104060	KrissSuperV IC	40	280	21	0.06	80	60
689	104061	KrissSuperV IC	40	280	21	0.07	80	60
690	104126	KrissSuperV Inferno	45	315	21	0.06	80	60
691	104127	KrissSuperV Inferno	45	315	21	0.06	80	60
692	104209	KrissSuperV Mech	45	315	21	0.06	80	60
693	104211	KrissSuperV Mech	45	315	21	0.07	80	60
694	104132	KrissSuperV Midnight	45	315	21	0.06	80	60
695	104133	KrissSuperV Midnight	45	315	21	0.07	80	60
696	104149	KrissSuperV Midnight Non-Logo	45	315	21	0.06	80	60
697	104150	KrissSuperV Midnight Non-Logo	45	315	21	0.07	80	60
698	104253	KrissSuperV Monkey	45	315	21	0.06	80	60
699	104254	KrissSuperV Monkey	35	210	21	0.07	80	60
700	104178	KrissSuperV NEWBORN 2015	45	315	21	0.06	80	60
701	104179	KrissSuperV NEWBORN 2015	35	210	21	0.07	80	60
702	104242	KrissSuperV Obsidian	45	315	21	0.06	80	60
703	104243	KrissSuperV Obsidian	35	210	21	0.07	80	60
704	104185	Kriss S V Ongame	45	315	21	0.06	80	60
705	104186	Kriss S V Ongame	35	210	21	0.07	80	60
706	104103	KrissSuperV PBIC2013	45	315	21	0.06	80	60
707	104104	KrissSuperV PBIC2013	35	210	21	0.07	80	60
708	104216	KrissSuperV PBIC2015	45	315	21	0.06	80	60
709	104217	KrissSuperV PBIC2015	45	315	21	0.07	80	60
710	104205	KrissSuperV PBNC2015	45	315	21	0.06	80	60
711	104206	KrissSuperV PBNC2015	35	210	21	0.07	80	60
712	104183	KrissSuperV Silence PBNC6	45	315	21	0.06	80	60
713	104184	KrissSuperV Silence PBNC6	30	210	21	0.07	80	60
714	104153	KrissSuperV PBSC2014	45	315	21	0.06	80	60
715	104154	KrissSuperV PBSC2014	30	210	21	0.07	80	60
716	104207	KrissSuperV PBTC2015	45	315	21	0.06	80	60
717	104208	KrissSuperV PBTC2015	35	210	21	0.07	80	60
718	104079	Kriss S V PBTN	30	210	22	0.06	80	60
719	104080	Kriss S V PBTN	40	280	21	0.07	80	60
720	104151	KrissSuperV PC-Cafe	30	210	21	0.06	80	60
721	104152	KrissSuperV PC-Cafe	30	210	21	0.07	80	60
724	104201	KrissSuperV Red	45	315	22	0.06	80	60
725	104202	KrissSuperV Red	45	315	21	0.07	80	60
726	104188	KrissSuperV Redemption	45	315	21	0.06	80	60
727	104189	KrissSuperV Redemption	45	315	21	0.06	80	60
728	104108	KrissSuperV Silence	45	315	21	0.06	80	60
729	104109	KrissSuperV Silence	35	210	21	0.07	80	60
730	104115	KrissSuperV Sakura	45	315	21	0.06	80	60
731	104044	KrissSuperV Sakura	35	210	21	0.07	80	60
732	104221	KrissSuperV Sheep	45	315	21	0.06	80	60
733	104222	KrissSuperV Sheep	35	210	21	0.07	80	60
734	104235	Kriss S V Steam	45	315	21	0.06	80	60
735	104236	Kriss S V Steam	35	210	21	0.07	80	60
736	104191	KrissSuperV Summer	45	315	21	0.06	80	60
737	104192	KrissSuperV Summer	30	210	21	0.07	80	60
740	104157	KrissSuperV Toy	45	315	21	0.06	80	60
741	104158	KrissSuperV Toy	35	210	21	0.07	80	60
742	104110	KrissSuperV Turkey	45	315	21	0.06	80	60
743	104111	KrissSuperV Turkey	45	315	21	0.06	80	60
744	104054	Kriss Vector SV	30	210	21	0.06	80	60
745	104055	Kriss Vector SV	30	210	21	0.06	80	60
746	104144	KrissSuperV WOE	45	315	21	0.06	80	60
747	104145	KrissSuperV WOE	45	315	21	0.06	80	60
748	104168	KrissSuperV Xmas	45	315	22	0.06	80	60
749	104249	KrissSuperV Xmas2015	45	315	21	0.06	80	60
750	104250	KrissSuperV Xmas2015	30	210	21	0.07	80	60
751	104169	KrissSuperV Xmas	45	315	21	0.07	80	60
752	104034	M4-CQBR-LV1	30	210	23	0.07	76	80
753	104070	M4-CQBR-LV1	30	210	23	0.07	76	80
754	104035	M4-CQBR-LV2	30	210	23	0.07	76	80
755	104071	M4-CQBR-LV2	30	210	23	0.07	76	80
756	104036	M4-CQBR-LV3	30	210	23	0.07	76	80
757	104072	M4-CQBR-LV3	30	210	23	0.07	76	80
758	104063	MP5K SERIF	45	320	23	0.07	70	45
759	104100	MP5K Reload	30	210	21	0.06	70	60
760	104007	MP5K SERIF	45	320	23	0.07	70	45
761	104024	MP5K SERIF	45	320	23	0.07	70	45
762	104001	MP5K	30	210	22	0.07	70	45
763	104014	MP5K Silver	40	280	22	0.07	70	45
764	104041	MP5K Silver	40	280	22	0.07	70	45
765	104067	MP5K Silver	40	280	22	0.07	70	45
766	104015	MP5K White	30	210	22	0.07	70	45
767	104038	MP7 Camo	45	315	22	0.06	80	60
768	104004	MP7 DotSight	30	210	21	0.06	80	60
769	104045	MP7 DotSight	40	280	21	0.06	80	60
770	104066	MP7 DotSight	30	210	21	0.06	80	60
771	104081	MP7 GRS	30	210	21	0.06	80	60
772	104105	MP7 GRS EV	45	315	21	0.06	80	60
773	104056	MP7 NON EX	30	120	21	0.06	80	60
774	104059	MP7 SE2	35	210	22	0.06	80	70
775	104022	MP7 SL	40	280	21	0.06	80	60
776	104037	MP7 SL	40	280	21	0.06	80	60
777	104107	MP9 Ext	30	210	20	0.06	55	60
778	104231	MP9 Ext D	40	280	20	0.06	55	60
779	104161	MP9 Ext Gold	45	315	20	0.06	55	60
780	104164	MP9 Ext Xmas	45	315	21	0.06	55	60
781	104232	OA-93 Cobra	45	315	22	0.06	80	60
782	104233	OA-93 Cobra	45	315	22	0.06	80	60
783	104228	OA-93 Medical	45	315	22	0.06	80	60
784	104229	OA-93 Medical	45	315	22	0.06	80	60
785	104251	OA-93 Xmas2015	45	315	22	0.06	80	60
786	104252	OA-93 Xmas2015	45	315	22	0.06	80	60
787	104134	OA-93	30	210	22	0.06	80	60
788	104225	OA-93 Basketball	45	315	22	0.06	80	60
789	104226	OA-93 Basketball	45	315	22	0.06	80	60
790	104247	OA-93 DFN	45	315	22	0.06	80	60
791	104248	OA-93 DFN	45	315	22	0.06	80	60
792	104135	OA-93	30	210	22	0.06	80	60
793	104180	OA-93 GSL2015	45	315	22	0.06	80	60
794	104181	OA-93 GSL2015	45	315	22	0.06	80	60
795	104136	OA-93 Gold	45	315	22	0.06	80	60
796	104137	OA-93 Gold	45	315	22	0.06	80	60
797	104198	OA-93 Independence	45	315	22	0.06	80	60
798	104199	OA-93 Independence	45	315	22	0.06	80	60
799	104214	OA-93 PBNC2015 US	45	315	22	0.06	80	60
800	104215	OA-93 PBNC2015 US	45	315	22	0.06	80	60
801	104203	OA-93 PBST2015	45	315	22	0.06	80	60
802	104204	OA-93 PBST2015	45	315	22	0.06	80	60
803	104159	OA-93	40	280	22	0.06	80	60
804	104160	OA-93	40	280	22	0.06	80	60
805	104165	OA-93 Xmas	45	315	23	0.06	80	60
806	104166	OA-93 Xmas	45	315	23	0.06	80	60
807	104010	P90MC	30	150	22	0.07	85	100
808	104027	P90MC Camo	45	225	22	0.07	85	100
809	104234	P90 MC Camo-Soldier	40	200	22	0.07	85	100
810	104032	P90MC	40	200	22	0.07	85	100
811	104113	P90MC Latin3	45	225	22	0.07	85	100
812	104148	P90 MC Latin3 Non-Logo	45	225	22	0.07	85	100
813	104086	P90MC PBNC	45	225	22	0.07	85	100
815	104064	P90MC Camo	45	225	22	0.07	85	100
816	104174	P90 MC Sheep	45	225	22	0.07	85	100
817	104114	P90 BR-Camo	75	300	24	0.07	85	65
818	104227	P90 Ext Basketball	75	300	24	0.07	85	65
819	104011	P90 Ext	50	200	24	0.07	85	65
820	104029	P90 Ext	65	260	24	0.07	85	65
821	104141	P90 Ext 5th Anniversary	75	300	24	0.07	85	65
822	104138	P90 EXT Brazuca	75	300	24	0.07	85	65
823	104017	P90 EXT Cupid	75	300	24	0.07	85	65
824	104069	P90 Ext	50	200	24	0.07	85	65
825	104239	P90 Ext Halloween	75	300	24	0.07	85	65
826	104128	P90 Ext Inferno	75	300	24	0.07	85	65
827	104163	P90 Ext Latin4	75	300	24	0.07	85	65
828	104210	P90 Ext Mech	75	300	24	0.07	85	65
829	104230	P90 Ext Medical	75	300	24	0.07	85	65
830	104187	P90 Ext Ongame	75	300	24	0.07	85	65
831	104146	P90 Ext PBIC2014	75	300	24	0.07	85	65
832	104218	P90 Ext PBIC2015	75	300	24	0.07	85	65
833	104129	P90 Ext PBNC5	75	300	24	0.07	85	65
834	104190	P90 Ext Redemption	75	300	24	0.07	85	65
835	104182	P90 Ext Silence GSL2015	75	300	24	0.07	85	65
836	104089	P90 GSL	75	300	24	0.07	85	65
837	104075	P90 Gold	75	300	24	0.07	85	65
838	104220	P90 MC VeraCruz	45	225	22	0.07	85	100
839	104112	P90MC BLOODY	50	200	24	0.07	85	65
840	104200	P90 MC Brazil	40	200	22	0.07	85	100
841	104082	P90MC GRS	45	225	22	0.07	85	100
842	104095	P90MC GRS EV	45	225	22	0.07	85	100
843	104219	P90 MC Gold	45	225	22	0.07	85	100
844	104241	P90 MC Latin5	45	225	22	0.07	85	100
845	104195	P90 MC Rose	45	225	22	0.07	85	100
846	104244	P90 MC Spy-Deluxe	45	225	22	0.07	85	100
847	104255	P90 MC VeraCruz2016	45	225	22	0.07	85	100
848	104085	P90 NEWBORN	75	300	24	0.07	85	65
849	104125	P90 NEWBORN 2014	75	300	24	0.07	85	65
850	104177	P90 NEWBORN 2015	75	300	24	0.07	85	65
851	104078	P90 PBTN	50	200	22	0.07	85	65
852	104077	P90 Wh PBSC	50	250	24	0.07	85	65
853	104147	P90 Wh PBSC Non-Logo	50	250	24	0.07	85	65
854	104106	PP19-BIZON	53	212	24	0.07	85	65
855	104162	PP19-BIZON Gold	80	320	24	0.07	85	65
856	104167	PP19-BIZON Xmas	80	320	25	0.07	85	65
860	104057	Spectre NON EX	50	120	23	0.07	70	45
861	104098	Spectre Reload	50	300	22	0.07	70	65
862	104009	Spectre SE	50	300	22	0.07	70	45
863	104020	Spectre Silver	65	390	22	0.07	70	45
864	104042	Spectre Silver	65	390	23	0.07	70	45
865	104074	Spectre Silver	65	390	23	0.07	70	45
866	104002	Spectre	50	300	22	0.07	70	45
867	104062	Spectre SE	50	300	23	0.07	70	45
868	104016	Spectre White	50	300	22	0.07	70	45
869	104025	Spectre SE	65	390	22	0.07	70	45
870	104058	UMP45 Black	25	200	25	0.09	70	50
871	104092	UMP45 Black	25	200	25	0.09	70	50
872	104008	UMP45	25	200	25	0.09	70	50
873	104046	UMP45	33	260	25	0.09	70	50
874	104097	UMP45 Reload	25	200	25	0.07	70	65
877	106001	870MCS	8	32	23	1	30	65
878	106015	870MCS	8	32	23	1	30	65
879	106002	870MCS E	8	32	23	1	30	65
880	106007	870MCS	8	32	22	1	50	65
881	106008	870MCS SL	10	40	23	1	50	65
882	106014	870MCS SL	11	44	23	1	50	65
883	106004	870MCS W	8	32	23	1	50	65
884	106011	870MCS W	10	40	23	1	50	65
885	106023	870MCS W	8	32	23	1	50	65
886	106047	Cerberus Shotgun	15	45	50	1.1	30	65
887	106019	JackHammer	8	32	19	0.2	25	20
888	106020	Kel Tec KSG 15	14	32	21	1	30	65
889	106036	Kel Tec KSG 15 GSL 2014	14	32	21	1	30	65
890	106005	M1887	8	32	23	1.1	30	65
891	106010	M1887 SE	8	24	23	1.1	30	65
892	106026	M1887 GRS	10	40	23	1.1	30	65
893	106028	M1887 GRS EV	10	40	23	1.1	30	65
894	106034	M1887 GRS	10	40	23	1.1	30	65
895	106033	M1887 1st-Garena	10	40	23	1.1	30	65
896	106064	M1887 Arena-Deluxe	8	32	23	1.1	30	65
897	106063	M1887 Arena-Normal	8	32	23	1.1	30	65
898	106030	M1887 BLOODY	10	40	23	1.1	30	65
899	106037	M1887 Brazuca	10	40	23	1.1	30	65
900	106065	M1887 Cupid	12	48	23	1.1	30	65
901	106017	M1887	10	40	23	1.1	30	65
902	106049	M1887 GSL2015	10	40	23	1.1	30	65
903	106059	M1887 Gold	12	48	23	1.1	30	65
904	106041	M1887 Lion-Heart	10	40	23	1.1	30	65
905	106056	M1887 Mech	10	40	23	1.1	30	65
906	106060	M1887 Medical	12	48	23	1.1	30	65
907	106062	M1887 Obsidian	12	48	23	1.1	30	65
908	106038	M1887 PBIC2014	10	42	23	1.1	30	65
909	106058	M1887 PBIC2015	10	40	23	1.1	30	65
910	106027	M1887 PBNC	10	40	23	1.1	30	65
911	106053	M1887 PBNC2015	10	40	23	1.1	30	65
912	106035	M1887 PBNC5	10	40	23	1.1	30	65
913	106055	M1887 PBTC2015	10	40	23	1.1	30	65
914	106021	M1887 SL	10	40	23	1.1	30	65
915	106061	M1887 Steam	12	48	23	1.1	30	65
916	106052	M1887 Summer	10	40	23	1.1	30	65
917	106043	Remington ETA	8	32	15	0.72	3	65
918	106044	Remington ETA Gold	12	48	15	0.72	3	65
919	106003	SPAS15	6	30	25	0.75	50	65
920	106012	SPAS15	8	40	25	0.75	50	65
921	106022	SPAS15	6	30	25	0.75	50	65
922	106032	SPAS15 Elite	9	45	50	0.71	50	100
923	106018	SPAS15 MSC	10	40	19	0.7	30	90
924	106057	SPAS15 MSC PBNC2015 US	15	80	19	0.7	30	90
925	106054	SPAS15 PBNC2015	10	50	25	0.75	50	65
926	106050	SPAS15 PBNC6	10	50	50	0.71	50	100
927	106029	SPAS 15 PBSC2013	10	50	25	0.75	50	65
928	106040	SPAS15 PBSC2013 Non-Logo	10	50	25	0.75	50	65
929	106006	SPAS15 Silver	8	40	25	0.75	50	65
930	106016	SPAS15 Silver	8	40	25	0.75	50	65
931	106024	SPAS15 Silver	8	40	25	0.75	50	65
932	106009	SPAS15 Silver	6	30	25	0.75	30	65
934	106039	UTS-15	14	56	19	0.7	10	60
935	106046	UTS-15	18	72	19	0.7	10	60
936	106048	UTS-15 Gold	21	84	19	0.7	10	60
937	106051	WaterGun	6	20000	14	0.35	25	65
938	106042	Zombie Slayer	12	48	22	0.88	10	70
939	105032	Barrett M82A1	10	30	200	0.66	150	200
940	105118	Cheytac M200 Dark-Days	7	42	95	0.35	100	200
941	105030	Cheytac	5	30	95	0.35	100	200
942	105112	Cheytac M200 4Game	5	30	95	0.35	100	200
943	105113	Cheytac M200 4Game-SE	7	42	95	0.35	100	200
944	105142	Cheytac M200 Arena-Deluxe	7	42	95	0.35	100	200
945	105141	Cheytac M200 Arena-Normal	5	30	95	0.35	100	200
946	105057	Cheytac M200 BLOODY	7	42	95	0.35	100	200
947	105110	Cheytac M200 Brazil	6	36	95	0.35	100	200
948	105083	Cheytac M200 Brazuca	7	42	95	0.35	100	200
949	105097	Cheytac M200 Cangaceiro	7	42	95	0.35	100	200
950	105084	Cheytac M200 Champion	7	42	95	0.35	100	200
951	105099	Cheytac M200 EvilCupid	7	42	95	0.35	100	200
952	105147	Cheytac M200 Cupid	7	42	95	0.35	100	200
953	105137	Cheytac M200 DFN	7	42	95	0.35	100	200
954	105052	Cheytac GRS	7	42	95	0.35	100	200
955	105100	Cheytac M200 GRS2	7	42	95	0.35	100	200
956	105058	Cheytac GRS EV	7	42	95	0.35	100	200
957	105055	Cheytac GSL	7	42	95	0.35	100	200
958	105102	Cheytac M200 GSL2015	7	42	95	0.35	100	200
959	105091	Cheytac M200 G E-Sports	7	42	95	0.35	100	200
960	105121	Cheytac M200 Gold	7	42	95	0.35	100	200
961	105131	Cheytac M200 Halloween	7	42	95	0.35	100	200
962	105079	Cheytac M200 Inferno	7	42	95	0.35	100	200
963	105096	Cheytac M200 Latin4	7	42	95	0.35	100	200
964	105134	Cheytac M200 Latin5	7	42	95	0.35	100	200
965	105108	Cheytac M200 LionFlame	7	42	95	0.35	100	200
966	105126	Cheytac M200 Medical	7	42	95	0.35	100	200
967	105090	Cheytac M200 Merdeka	7	42	95	0.35	100	200
968	105140	Cheytac M200 Monkey	7	42	95	0.35	100	200
969	105135	Cheytac M200 Obsidian	7	42	95	0.35	100	200
970	105104	Cheytac M200 Ongame	7	42	95	0.35	100	200
971	105087	Cheytac M200 PBIC2014	7	42	95	0.35	100	200
972	105120	Cheytac M200 PBIC2015	7	42	95	0.35	100	200
973	105114	Cheytac M200 PBNC2015	7	42	95	0.35	100	200
974	105080	Cheytac M200 PBNC5	7	42	95	0.35	100	200
975	105103	Cheytac M200 PBNC6	7	42	95	0.35	100	200
976	105111	Cheytac M200 PBST2015	7	42	95	0.35	100	200
977	105115	Cheytac M200 PBTC2015	7	42	95	0.35	100	200
979	105105	Cheytac M200 Redemption	7	42	95	0.35	100	200
980	105148	Cheytac M200 Sakura	7	42	95	0.35	100	200
981	105124	Cheytac M200 Sheep	7	42	95	0.35	100	200
982	105144	Cheytac M200 Silence	7	42	95	0.35	100	200
983	105130	Cheytac M200 Steam	7	42	95	0.35	100	200
984	105071	Cheytac M200 1st-Garena	7	42	95	0.35	100	200
985	105063	Cheytac M200 Turkey	7	42	95	0.35	100	200
986	105122	Cheytac M200 VeraCruz	7	42	95	0.35	100	200
987	105143	Cheytac M200 VeraCruz2016	7	42	95	0.35	100	200
988	105086	Cheytac M200 WOE	7	42	95	0.35	100	200
989	105138	Cheytac M200 Xmas2015	7	42	95	0.35	100	200
990	105034	Dsr 1	5	30	84	0.35	100	180
991	105098	Dsr 1	7	42	84	0.35	100	180
992	105095	Dsr 1 Gold	8	48	84	0.35	100	180
994	105136	DSR 1 Spy-Deluxe	8	48	84	0.35	100	180
995	105002	HK-PSG1	5	40	81	0.6	100	180
996	105024	HK-PSG1 Gold	8	64	81	0.6	100	180
997	105059	HK-PSG1 Reload	5	40	84	0.6	100	180
998	105007	HK-PSG1 S	8	64	81	0.6	100	180
999	105016	HK-PSG1 S	7	56	81	0.6	100	180
1000	105038	HK-PSG1 S	8	64	81	0.6	100	180
1001	105009	HK-PSG1 Silver	7	56	81	0.6	100	180
1002	105042	HK-PSG1 Silver	7	56	81	0.6	100	180
1003	105005	L115A1	5	30	85	0.35	100	200
1004	105017	L115A1	7	42	85	0.35	100	200
1005	105065	L115A1 BR-Camo	8	48	85	0.35	100	200
1006	105125	L115A1 Basketball	10	48	85	0.35	100	200
1007	105026	L115A1 Black	5	30	85	0.35	100	200
1008	105056	L115A1 Black	5	30	85	0.35	100	200
1009	105089	L115A1 PC-Cafe	5	30	85	0.35	100	200
1010	105127	L115A1 Cobra	10	48	85	0.35	100	200
1011	105033	L115A1 ESports	5	30	85	0.35	100	200
1012	105041	L115A1	5	30	85	0.35	100	200
1013	105081	L115A1 GSL 2014	10	30	85	0.35	100	200
1014	105015	L115A1 G	10	48	85	0.35	100	200
1015	105109	L115A1 Harimau	10	48	85	0.35	100	200
1016	105064	L115A1 Latin3	10	30	85	0.35	100	200
1017	105088	L115A1 Latin3 Non-Logo	10	30	85	0.35	100	200
1018	105117	L115A1 Mech	8	48	85	0.35	100	200
1019	105101	L115A1 NEWBORN 2015	10	48	85	0.35	100	200
1020	105053	L115A1 PBNC	8	48	85	0.35	100	200
1021	105050	L115A1 PBTN	10	30	86	0.35	100	200
1022	105036	L115A1 SE	8	48	85	0.35	100	200
1023	105106	L115A1 Summer	10	48	85	0.35	100	200
1024	105092	L115A1 Toy	10	48	85	0.35	100	200
1025	105018	M4-SPR-LV1	20	60	36	0.2	76	160
1026	105044	M4-SPR-LV1	20	60	36	0.2	76	160
1027	105019	M4-SPR-LV2	20	60	36	0.2	76	160
1028	105045	M4-SPR-LV2	20	60	36	0.2	76	160
1029	105020	M4-SPR-LV3	20	60	36	0.2	76	160
1030	105046	M4-SPR-LV3	20	60	36	0.2	76	160
1031	105145	PGM-Hecate2	7	42	97	0.35	100	200
1032	105146	PGM-Hecate2 Gold	10	60	97	0.35	100	200
1033	105021	RangeMaster338	5	30	86	0.34	100	200
1035	105060	RangeMaster338	5	30	86	0.34	100	200
1036	105022	RangeMaster762	10	30	80	0.32	100	180
1037	105023	RangeMaster762Stby	10	30	77	0.3	100	180
1039	105061	RngMaster 762 Reload	10	30	82	0.32	100	180
1040	105003	SSG69	5	30	76	0.3	100	180
1041	105004	SSG69 Camo	8	48	76	0.3	100	180
1042	105025	SSG69	5	30	76	0.3	100	180
1043	105008	SSG69 Silver	7	42	76	0.3	100	180
1044	105027	SSG69 Silver	7	42	76	0.3	100	180
1045	105043	SSG69 Silver	7	42	76	0.3	100	180
1046	105001	SVD-Dragunov	10	30	78	0.6	100	160
1047	105028	SVD-Dragunov D	10	30	78	0.6	100	160
1048	105076	SVD-Dragunov Elite	15	45	85	0.5	100	160
1049	105014	SVD-Dragunov SE	15	45	78	0.6	100	160
1050	105039	SVD-Dragunov SE	15	45	78	0.6	100	160
1051	105012	SVD-Dragunov KingCobra Gold	15	45	78	0.6	100	160
1052	105049	SVD-Dragunov KingCobra Gold	20	60	78	0.6	100	160
1053	105011	SVD-Dragunov KingCobra Silver	15	45	78	0.6	100	160
1054	105047	SVD-Dragunov Red	13	36	80	0.6	100	160
1055	105107	SVD-Dragunov Rose	15	45	78	0.6	100	160
1056	105006	SVD-Dragunov SE	15	45	78	0.6	100	160
1057	105010	SVD-Dragunov Silver	13	39	78	0.6	100	160
1058	105040	SVD-Dragunov Silver	13	39	78	0.6	100	160
1059	105085	SVD-Dragunov WOE	15	45	78	0.6	100	160
1060	105035	SVU	10	40	76	0.47	100	120
1061	105077	SVU Elite	15	60	81	0.47	100	120
1062	105094	SVU Gold	15	60	76	0.47	100	120
1063	105116	SVU PBTC2015	15	60	76	0.47	100	120
1064	105054	SVU SE	15	60	76	0.47	100	120
1065	105123	Tactilite T2	5	30	97	0.33	100	200
1068	105029	VSK94	10	40	45	0.3	100	120
1069	105048	VSK94	10	40	45	0.3	100	120
1070	105078	VSK94 Elite	15	60	50	0.29	100	130
1071	105093	VSK94 Gold	15	60	45	0.3	100	120
1072	105072	Walther wa2000	10	30	80	0.6	100	160
1073	105074	Walther wa2000 Gold	15	45	80	0.6	100	160
1074	105031	M70	7	35	83	0.3	100	210
1075	105068	XM2010	5	30	82	0.35	100	200
1076	105119	XM2010 PBNC2015 US	7	42	82	0.35	100	200
1077	407002	C5	1	1	60	1	94	30
1078	407044	C5 CNY-2015	1	1	60	1	94	30
1079	407003	C5	1	1	60	1	94	30
1080	407006	C5	1	1	60	1	94	30
1081	407009	CANDYGRENADE	1	1	90	1	94	30
1082	407005	ChocolateGrenade	2	2	40	1	94	30
1083	407012	Decoy Bomb	1	1	25	1	100	30
1084	407010	Fanoos Grenade	1	1	90	1	94	30
1085	407016	Football Bomb	1	1	25	1	100	30
1086	407001	K-400	1	1	90	1	94	30
1087	407015	K-400 Easter	1	1	90	1	94	30
1088	407025	K-400 Goat	1	1	90	1	94	30
1089	407004	K-413	2	2	40	1	94	30
1090	407047	K-413 4Game	2	2	40	1	94	30
1091	407048	K-413 4Game-SE	2	2	40	1	94	30
1092	407045	K-413 Chocolate	2	2	40	1	94	30
1093	407024	K-413	2	2	40	1	94	30
1094	407007	K-413 Gold	2	2	40	1	94	30
1095	407020	K-413 PC Cafe	2	2	40	1	94	30
1096	407046	K-413 Redemption	2	2	40	1	94	30
1097	407017	K-413	2	2	40	1	94	30
1098	407019	K-413	2	2	40	1	94	30
1099	407014	K-479	1	1	35	1	94	30
1100	407008	Ketupat Grenade	1	1	90	1	94	30
1101	407013	M14 Mine	1	1	35	1	0	30
1102	407018	M14 Mine	1	1	35	1	0	30
1103	407023	M18 A1 Claymore	1	1	65	1	94	30
1104	407011	Maamoul Grenade	1	1	90	1	94	30
1106	407022	Bomb SepaktakrawBall	1	1	90	1	94	30
1107	407021	bomb Shuttlecock	2	2	40	1	94	30
1108	407049	Snowman Grenade	1	1	90	1	94	30
1109	528003	Chocolate Kit	1	1	40	1	94	30
1110	508002	FlashBang	1	1	0	1	100	30
1111	508004	FlashBang Plus	1	1	0	1	100	30
1112	528002	Halloween Medical Kit	1	1	40	1	94	30
1113	528001	Medical Kit	1	1	40	1	94	30
1114	528007	Medical Kit Easter	1	1	40	1	94	30
1115	528009	Medical Kit Kurma	1	1	50	1	94	30
1116	528004	Medical Kit Lotus	1	1	40	1	94	30
1117	528008	Medical Kit Lotus2	1	1	40	1	94	30
1118	528005	Medical Kit Opor-Ayam	1	1	40	1	94	30
1119	528012	Medical Kit PBNC2015	1	1	40	1	94	30
1120	528006	MedicalKit PBNC5	1	1	40	1	94	30
1121	528010	MedicalKit PBNC6	1	1	40	1	94	30
1122	528011	Medical Kit Pigeon	1	1	40	1	94	30
1123	508001	SmokeGrenade	1	1	0	1	94	30
1130	412003	BombTrigger	1	1	90	1	95	30
1131	412002	BombTrigger	1	1	90	1	95	30
1134	103279	AUG A3 Alien	45	225	26	0.07	85	100
1135	104297	P90 Ext Alien	75	300	24	0.07	85	65
1137	105173	Cheytac M200 Alien	7	42	95	0.35	100	200
1139	202091	MK23 Alien	24	72	19	0.3	58	40
1140	301149	Fang Blade Alien	0	0	88	0.55	56	2.2
1150	301147	Karambit	0	0	60	1	46	1.7
1151	407050	Water Bomb	2	2	40	1	94	30
1152	103254	Water Gun 2016	45	225	30	0.08	85	105
\.


--
-- TOC entry 6332 (class 0 OID 57966)
-- Dependencies: 319
-- Data for Name: system_map_matches; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_map_matches (seq, mode_id, mode_name, map_id, map_limit, tag, name) FROM stdin;
0	1	Death Match	1	16	0	Port Acaba
1	1	Death Match	2	16	0	Red Rock
2	1	Death Match	3	16	0	Old Library
3	1	Death Match	4	16	0	M. Station
4	1	Death Match	5	16	0	Midnight Zone
5	1	Death Match	6	16	0	Uptown
6	1	Death Match	7	16	0	Burning Hall
7	1	Death Match	9	8	0	Crack Down
8	1	Death Match	10	8	0	Saint Mansion
9	1	Death Match	11	16	0	Eastern Road
10	1	Death Match	12	16	0	Down Town
11	1	Death Match	18	16	0	Training Camp
12	1	Death Match	20	16	0	Desert Camp
13	1	Death Match	21	16	0	Kick Point
14	1	Death Match	22	16	0	Face Rock
15	1	Death Match	23	16	0	Supply Base
16	1	Death Match	26	16	0	Safari
17	1	Death Match	27	16	0	Dragon Alley
18	1	Death Match	28	16	0	Machu Pichu
19	1	Death Match	29	16	0	Two Towers
20	1	Death Match	32	16	0	Grand Bazzar
21	1	Death Match	33	16	0	Under 23
22	1	Death Match	34	16	0	Taipei City Mall
23	1	Death Match	35	16	0	Safari II
24	1	Death Match	36	16	0	Metro
25	1	Death Match	37	16	0	Rush Hour
26	1	Death Match	41	8	0	West Station
27	1	Death Match	42	16	0	House Museum
28	1	Death Match	65	16	0	Water Complex
29	1	Death Match	67	16	3	Pumpkin Hollow
30	1	Death Match	69	16	0	Battle Ship
45	2	Bomb Mission	12	16	0	Down Town
46	2	Bomb Mission	13	16	0	Luxville
47	2	Bomb Mission	14	16	0	Blow City
48	2	Bomb Mission	15	16	0	Storm Tube
49	2	Bomb Mission	19	16	0	Sentry Base
50	2	Bomb Mission	24	16	0	Sand Storm
51	2	Bomb Mission	25	16	0	Shopping Center
52	2	Bomb Mission	43	16	0	Out Post
53	2	Bomb Mission	44	16	0	Hospital
54	2	Bomb Mission	45	16	0	Down Town II
55	2	Bomb Mission	46	16	0	Cargo Ship
56	2	Bomb Mission	47	16	0	Air Port
57	2	Bomb Mission	48	16	0	Safe House
63	3	Destroy	17	16	0	Breakdown
64	3	Destroy	51	16	0	Helispot
66	4	Eliminate	1	16	0	Port Acaba
67	4	Eliminate	2	16	0	Red Rock
68	4	Eliminate	4	16	0	M. Station
69	4	Eliminate	9	8	0	Crack Down
70	4	Eliminate	10	8	0	Saint Mansion
71	4	Eliminate	18	16	0	Training Camp
72	4	Eliminate	20	16	0	Dissert Camp
73	4	Eliminate	28	16	0	Machu Pichu
74	4	Eliminate	34	16	0	Taipei City Mall
75	4	Eliminate	41	8	0	West Station
76	4	Eliminate	42	16	0	House Museum
77	4	Eliminate	65	16	0	Water Complex
78	5	Defense	52	16	0	Black Panther
81	7	Dino Escape	53	16	0	Port Akaba
82	7	Dino Escape	54	16	0	Red Rock
83	7	Dino Escape	55	16	0	M. Station
84	8	Head Hunter	1	16	0	Port Akaba
85	8	Head Hunter	2	16	0	Red Rock
86	8	Head Hunter	4	16	0	M. Station
87	8	Head Hunter	5	16	0	Midnight Zone
88	8	Head Hunter	7	16	0	Burning Hall
89	8	Head Hunter	9	8	0	Crack Down
90	8	Head Hunter	10	8	0	Saint Mansion
91	8	Head Hunter	23	16	0	Supply Base
92	8	Head Hunter	29	16	0	Two Towers
93	8	Head Hunter	67	16	0	Pumpkin Hollow
94	10	Tutorial	57	1	0	Tutorial
97	12	Cross Counter	1	16	0	Port Akaba
100	15	Chaos	1	16	0	Portacaba
101	15	Chaos	2	16	0	
102	15	Chaos	4	16	0	
103	15	Chaos	7	16	0	
104	15	Chaos	9	8	0	Crackdown
105	15	Chaos	10	8	0	Burning Hall
106	15	Chaos	20	16	0	Desert Camp
107	15	Chaos	23	16	0	Supply Base
108	15	Chaos	42	16	0	House Museum
109	15	Chaos	67	16	0	Pumpkin Hollow
110	16	Challenge (AI.C)	1	16	0	Port Acaba
111	16	Challenge (AI.C)	9	8	0	Crack Down
114	16	Challenge (AI.C)	7	16	1	BurningHall
115	16	Challenge (AI.C)	3	16	1	Library
116	17	Die Hard (AI.D)	1	16	0	Port Akaba
117	17	Die Hard (AI.D)	9	16	0	Crack Down
122	18	Zombie Survival (AI.M)	78	16	0	Sewerage
132	58	Step-Up	7	16	0	Burning Hall
133	1	Death Match	8	16	0	DSquad
134	1	Death Match	38	16	0	CargoPort
135	1	Death Match	56	16	0	DinoLab
136	1	Death Match	66	16	0	HotelCamouflage
137	1	Death Match	70	16	0	RampartTown
138	1	Death Match	71	16	0	Ballistic
139	1	Death Match	76	16	0	FalluCity
140	1	Death Match	77	16	0	Hindrance
141	1	Death Match	79	16	0	SlumArea
142	1	Death Match	80	16	0	New_Library
143	1	Death Match	83	16	0	FatalZone
144	1	Death Match	84	16	0	MarineWave
\.


--
-- TOC entry 6333 (class 0 OID 57980)
-- Dependencies: 320
-- Data for Name: system_map_rules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_map_rules (seq, mode_id, rule, stage_options, conditions, name) FROM stdin;
0	1	0	1	4	STBL_IDX_GAMEMODE_DEATHMATCH
1	2	128	1	8	STBL_IDX_GAMEMODE_BOMB
2	3	128	1	12	STBL_IDX_GAMEMODE_DESTROY
3	4	0	1	16	STBL_IDX_GAMEMODE_ANNIHILATION
4	5	128	1	20	STBL_IDX_GAMEMODE_DEFENSE
5	6	0	0	24	STBL_IDX_GAMEMODE_FREEFORALL
6	7	128	0	28	STBL_IDX_GAMEMODE_ESCAPE
7	8	32	0	4	STBL_IDX_GAMEMODE_HEADHUNTER
8	9	0	0	36	STBL_IDX_GAMEMODE_HEADKILLER
9	10	0	0	40	STBL_IDX_GAMEMODE_TUTORIAL
10	11	0	0	44	STBL_IDX_GAMEMODE_DOMINATION
11	12	0	0	48	STBL_IDX_GAMEMODE_CROSSCOUNT
13	14	0	0	56	STBL_IDX_GAMEMODE_RUNAWAY
14	15	80	0	4	STBL_IDX_GAMEMODE_CHAOS
15	16	0	2	4	STBL_IDX_GAMEMODE_DEATHMATCH_AIC
16	17	0	4	4	STBL_IDX_GAMEMODE_DEATHMATCH_AID
17	18	0	6	4	STBL_IDX_GAMEMODE_DEATHMATCH_AIM
18	19	0	96	4	STBL_IDX_GAMEMODE_DEATHMATCH_SR
19	20	0	128	4	STBL_IDX_GAMEMODE_DEATHMATCH_SG
20	21	0	224	4	STBL_IDX_GAMEMODE_DEATHMATCH_KCL
21	22	128	96	8	STBL_IDX_GAMEMODE_BOMB_SR
22	23	128	128	8	STBL_IDX_GAMEMODE_BOMB_SG
23	24	128	224	8	STBL_IDX_GAMEMODE_BOMB_KCL
24	25	128	96	12	STBL_IDX_GAMEMODE_DESTROY_SR
25	26	128	128	12	STBL_IDX_GAMEMODE_DESTROY_SG
26	27	128	224	12	STBL_IDX_GAMEMODE_DESTROY_KCL
27	28	0	96	20	STBL_IDX_GAMEMODE_DEFENSE_SR
28	29	0	128	20	STBL_IDX_GAMEMODE_DEFENSE_SG
29	30	0	224	20	STBL_IDX_GAMEMODE_DEFENSE_KCL
30	31	128	96	28	STBL_IDX_GAMEMODE_ESCAPE_SR
31	32	128	128	28	STBL_IDX_GAMEMODE_ESCAPE_SG
32	33	128	224	28	STBL_IDX_GAMEMODE_ESCAPE_KCL
33	34	0	96	48	STBL_IDX_GAMEMODE_CROSSCOUNT_SR
34	35	0	128	48	STBL_IDX_GAMEMODE_CROSSCOUNT_SG
35	36	0	224	48	STBL_IDX_GAMEMODE_CROSSCOUNT_KCL
39	40	224	0	8	STBL_IDX_GAMEMODE_BOMB_HHHO
41	42	128	0	48	STBL_IDX_GAMEMODE_CROSSCOUNT
42	43	128	1	16	STBL_IDX_GAMEMODE_ANNIHILATION
44	45	8	0	4	STBL_IDX_GAMEMODE_SPACE_DEATHMATCH
45	46	128	129	16	STBL_IDX_GAMEMODE_ANNIHILATION_SG
46	47	192	1	8	STBL_IDX_GAMEMODE_BOMB_HARDCORE
48	49	128	96	16	STBL_IDX_GAMEMODE_ANNIHILATION_SR
49	50	128	224	16	STBL_IDX_GAMEMODE_ANNIHILATION_KCL
53	54	12	0	24	STBL_IDX_GAMEMODE_FREEFORALL_SPACE
54	55	128	0	32	STR_HEADER_MODE_ACE
55	56	0	0	36	STBL_IDX_GAMEMODE_BOMB_ITEM
56	57	4	1	4	STBL_IDX_GAMEMODE_DEATHMATCH_ITEM
57	58	0	1	36	STR_HEADER_MODE_STEP_UP
58	59	4	0	44	STBL_BATTLE_ROYAL
59	60	4	0	64	STBL_IDX_GAMEMODE_SEIZE
60	133	0	0	4	STR_UI_SHOOTING_RANGE_ENTRANCE_BUTTON
61	667	128	2	8	AI_BOMB
62	668	128	2	28	AI_DINO
63	669	128	2	20	AI_DEFENCE
64	670	12	2	4	AI_SPACE
\.


--
-- TOC entry 6334 (class 0 OID 57993)
-- Dependencies: 321
-- Data for Name: system_mission_awards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_mission_awards (id, master_medal, exp, gold) FROM stdin;
1	0	0	2000
2	0	0	0
3	0	0	0
5	1	500	0
6	1	500	0
7	1	500	0
8	1	700	0
9	1	1000	0
10	1	2000	0
11	1	3000	0
12	1	4000	0
14	0	0	0
15	0	0	0
16	0	0	0
17	0	0	0
\.


--
-- TOC entry 6335 (class 0 OID 58003)
-- Dependencies: 322
-- Data for Name: system_mission_stores; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_mission_stores (id, item_id, enabled) FROM stdin;
1	2200001	t
2	2200002	t
3	2200003	t
5	2600005	t
6	2600006	t
7	2600007	t
8	2600008	t
9	2600009	t
10	2600010	t
11	2600011	t
12	2600012	t
13	2600013	f
14	2600014	t
15	2600015	t
16	2600016	t
17	2600017	t
\.


--
-- TOC entry 6336 (class 0 OID 58011)
-- Dependencies: 323
-- Data for Name: system_mission_stream_rewards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_mission_stream_rewards (mission_id, record_idx, price, point, medals, good_id_1, good_count_1, good_id_2, good_count_2, good_id_3, good_count_3, good_id_4, good_count_4, good_id_5, good_count_5) FROM stdin;
1	0	0	100	1	0	0	0	0	0	0	0	0	0	0
1	1	0	100	2	0	0	0	0	0	0	0	0	0	0
1	2	0	100	5	0	0	0	0	0	0	0	0	0	0
1	3	0	100	3	0	0	0	0	0	0	0	0	0	0
1	4	0	100	6	0	0	0	0	0	0	0	0	0	0
1	5	0	100	9	0	0	0	0	0	0	0	0	0	0
1	6	0	100	13	0	0	0	0	0	0	0	0	0	0
1	7	0	100	4	0	0	0	0	0	0	0	0	0	0
1	8	0	200	10	0	0	0	0	0	0	0	0	0	0
1	9	0	200	14	0	0	0	0	0	0	0	0	0	0
2	0	0	0	0	0	0	0	0	0	38400	0	0	0	0
2	1	0	0	0	0	0	0	0	0	38400	0	0	0	0
2	2	0	0	0	0	0	0	0	0	38400	0	0	0	0
2	3	0	0	0	0	0	0	0	0	38400	0	0	0	0
2	4	0	0	0	0	0	0	0	0	38400	0	0	0	0
2	5	0	0	0	0	0	0	0	0	38400	0	0	0	0
2	6	0	0	0	0	0	0	0	0	38400	0	0	0	0
2	7	0	0	0	0	0	0	0	0	38400	0	0	0	0
2	8	0	0	0	0	0	0	0	0	38400	0	0	0	0
2	9	0	0	0	0	0	0	0	0	0	0	0	0	0
2	10	0	0	0	0	0	0	0	0	0	0	0	0	0
3	0	0	0	0	0	0	0	0	0	38400	0	0	0	0
3	1	0	0	0	0	0	0	0	0	38400	0	0	0	0
3	2	0	0	0	0	0	0	0	0	38400	0	0	0	0
3	3	0	0	0	0	0	0	0	0	38400	0	0	0	0
3	4	0	0	0	0	0	0	0	0	38400	0	0	0	0
3	5	0	0	0	0	0	0	0	0	38400	0	0	0	0
3	6	0	0	0	0	0	0	0	0	38400	0	0	0	0
3	7	0	0	0	0	0	0	0	0	38400	0	0	0	0
3	8	0	0	0	0	0	0	0	0	38400	0	0	0	0
3	9	0	0	0	0	0	0	0	0	0	0	0	0	0
3	10	0	0	0	0	0	0	0	0	0	0	0	0	0
4	0	0	7500	108	0	0	0	0	0	0	0	0	0	0
4	1	0	7500	101	0	0	0	0	0	0	0	0	0	0
4	2	0	7500	102	0	0	0	0	0	0	0	0	0	0
4	3	0	7500	103	0	0	0	0	0	0	0	0	0	0
4	4	0	7500	104	0	0	0	0	0	0	0	0	0	0
4	5	0	7500	105	0	0	0	0	0	0	0	0	0	0
4	6	0	7500	106	0	0	0	0	0	0	0	0	0	0
4	7	0	7500	107	0	0	0	0	0	0	0	0	0	0
4	8	0	7500	51	0	0	0	0	0	0	0	0	0	0
4	9	0	7500	52	0	0	0	0	0	0	0	0	0	0
5	0	0	160	61	0	0	0	0	0	0	0	0	0	0
5	1	0	170	62	0	0	0	0	0	0	0	0	0	0
5	2	0	180	63	0	0	0	0	0	0	0	0	0	0
5	3	0	190	64	0	0	0	0	0	0	0	0	0	0
5	4	0	200	65	0	0	0	0	0	0	0	0	0	0
5	5	0	210	68	0	0	0	0	0	0	0	0	0	0
5	6	0	220	69	0	0	0	0	0	0	0	0	0	0
5	7	0	220	70	0	0	0	0	0	0	0	0	0	0
5	8	0	250	111	0	0	0	0	0	0	0	0	0	0
5	9	0	250	112	0	0	0	0	0	0	0	0	0	0
6	0	0	160	51	0	0	0	0	0	0	0	0	0	0
6	1	0	170	52	0	0	0	0	0	0	0	0	0	0
6	2	0	180	53	0	0	0	0	0	0	0	0	0	0
6	3	0	190	54	0	0	0	0	0	0	0	0	0	0
6	4	0	200	55	0	0	0	0	0	0	0	0	0	0
6	5	0	210	66	0	0	0	0	0	0	0	0	0	0
6	6	0	220	69	0	0	0	0	0	0	0	0	0	0
6	7	0	220	70	0	0	0	0	0	0	0	0	0	0
6	8	0	250	111	0	0	0	0	0	0	0	0	0	0
6	9	0	250	112	0	0	0	0	0	0	0	0	0	0
7	0	0	160	56	0	0	0	0	0	0	0	0	0	0
7	1	0	170	57	0	0	0	0	0	0	0	0	0	0
7	2	0	180	58	0	0	0	0	0	0	0	0	0	0
7	3	0	190	59	0	0	0	0	0	0	0	0	0	0
7	4	0	200	60	0	0	0	0	0	0	0	0	0	0
7	5	0	210	67	0	0	0	0	0	0	0	0	0	0
7	6	0	220	69	0	0	0	0	0	0	0	0	0	0
7	7	0	220	70	0	0	0	0	0	0	0	0	0	0
7	8	0	250	111	0	0	0	0	0	0	0	0	0	0
7	9	0	250	112	0	0	0	0	0	0	0	0	0	0
8	0	0	160	51	0	0	0	0	0	0	0	0	0	0
8	1	0	170	52	0	0	0	0	0	0	0	0	0	0
8	2	0	180	53	0	0	0	0	0	0	0	0	0	0
8	3	0	190	54	0	0	0	0	0	0	0	0	0	0
8	4	0	200	55	0	0	0	0	0	0	0	0	0	0
8	5	0	210	66	0	0	0	0	0	0	0	0	0	0
8	6	0	220	69	0	0	0	0	0	0	0	0	0	0
8	7	0	220	70	0	0	0	0	0	0	0	0	0	0
8	8	0	250	111	0	0	0	0	0	0	0	0	0	0
8	9	0	250	112	0	0	0	0	0	0	0	0	0	0
9	0	0	190	101	0	0	0	0	0	0	0	0	0	0
9	1	0	200	102	0	0	0	0	0	0	0	0	0	0
9	2	0	220	103	0	0	0	0	0	0	0	0	0	0
9	3	0	190	108	0	0	0	0	0	0	0	0	0	0
9	4	0	200	109	0	0	0	0	0	0	0	0	0	0
9	5	0	220	110	0	0	0	0	0	0	0	0	0	0
9	6	0	190	104	0	0	0	0	0	0	0	0	0	0
9	7	0	200	105	0	0	0	0	0	0	0	0	0	0
9	8	0	220	106	0	0	0	0	0	0	0	0	0	0
9	9	0	300	113	0	0	0	0	0	0	0	0	0	0
10	0	0	300	64	0	0	0	0	0	0	0	0	0	0
10	1	0	300	59	0	0	0	0	0	0	0	0	0	0
10	2	0	300	54	0	0	0	0	0	0	0	0	0	0
10	3	0	300	65	0	0	0	0	0	0	0	0	0	0
10	4	0	300	60	0	0	0	0	0	0	0	0	0	0
10	5	0	300	55	0	0	0	0	0	0	0	0	0	0
10	6	0	300	68	0	0	0	0	0	0	0	0	0	0
10	7	0	300	66	0	0	0	0	0	0	0	0	0	0
10	8	0	300	67	0	0	0	0	0	0	0	0	0	0
10	9	0	300	70	0	0	0	0	0	0	0	0	0	0
11	0	0	400	101	0	0	0	0	0	0	0	0	0	0
11	1	0	400	102	0	0	0	0	0	0	0	0	0	0
11	2	0	400	103	0	0	0	0	0	0	0	0	0	0
11	3	0	400	108	0	0	0	0	0	0	0	0	0	0
11	4	0	400	109	0	0	0	0	0	0	0	0	0	0
11	5	0	400	110	0	0	0	0	0	0	0	0	0	0
11	6	0	400	104	0	0	0	0	0	0	0	0	0	0
11	7	0	400	105	0	0	0	0	0	0	0	0	0	0
11	8	0	400	106	0	0	0	0	0	0	0	0	0	0
11	9	0	400	113	0	0	0	0	0	0	0	0	0	0
12	0	0	500	102	0	0	0	0	0	0	0	0	0	0
12	1	0	500	105	0	0	0	0	0	0	0	0	0	0
12	2	0	500	109	0	0	0	0	0	0	0	0	0	0
12	3	0	500	103	0	0	0	0	0	0	0	0	0	0
12	4	0	500	105	0	0	0	0	0	0	0	0	0	0
12	5	0	500	108	0	0	0	0	0	0	0	0	0	0
12	6	0	500	113	0	0	0	0	0	0	0	0	0	0
12	7	0	500	107	0	0	0	0	0	0	0	0	0	0
12	8	0	500	114	0	0	0	0	0	0	0	0	0	0
12	9	0	500	115	0	0	0	0	0	0	0	0	0	0
13	0	0	100	0	36000	0	0	0	0	0	0	0	0	0
13	1	0	100	0	36000	0	0	0	0	0	0	0	0	0
13	2	0	100	0	36000	0	0	0	0	0	0	0	0	0
13	3	0	100	0	36000	0	0	0	0	0	0	0	0	0
13	4	0	150	0	36000	0	0	0	0	0	0	0	0	0
13	5	0	150	0	36000	0	0	0	0	0	0	0	0	0
13	6	0	150	0	36000	0	0	0	0	0	0	0	0	0
13	7	0	200	0	36000	0	0	0	0	0	0	0	0	0
13	8	0	200	0	36000	0	0	0	0	0	0	0	0	0
13	9	0	300	0	518400	0	0	0	0	0	0	0	0	0
14	0	100	200	0	0	0	0	0	0	0	0	0	0	0
14	1	100	200	0	0	0	0	0	0	0	0	0	0	0
14	2	100	200	0	0	0	0	0	0	0	0	0	0	0
14	3	100	200	0	0	0	0	0	0	0	0	0	0	0
14	4	100	200	0	0	0	0	0	0	0	0	0	0	0
14	5	100	200	0	0	0	0	0	0	0	0	0	0	0
14	6	100	200	0	0	0	0	0	0	0	0	0	0	0
14	7	100	200	0	0	0	0	0	0	0	0	0	0	0
14	8	100	200	0	0	0	0	0	0	0	0	0	0	0
14	9	100	200	0	0	0	0	0	0	0	0	0	0	0
15	0	100	200	0	0	0	0	0	0	0	0	0	0	0
15	1	100	200	0	0	0	0	0	0	0	0	0	0	0
15	2	100	200	0	0	0	0	0	0	0	0	0	0	0
15	3	100	200	0	0	0	0	0	0	0	0	0	0	0
15	4	100	200	0	0	0	0	0	0	0	0	0	0	0
15	5	100	200	0	0	0	0	0	0	0	0	0	0	0
15	6	100	200	0	0	0	0	0	0	0	0	0	0	0
15	7	100	200	0	0	0	0	0	0	0	0	0	0	0
15	8	100	200	0	0	0	0	0	0	0	0	0	0	0
15	9	100	200	0	0	0	0	0	0	0	0	0	0	0
16	0	150	300	0	0	0	0	0	0	0	0	0	0	0
16	1	150	300	0	0	0	0	0	0	0	0	0	0	0
16	2	150	300	0	0	0	0	0	0	0	0	0	0	0
16	3	150	300	0	0	0	0	0	0	0	0	0	0	0
16	4	150	300	0	0	0	0	0	0	0	0	0	0	0
16	5	150	300	0	0	0	0	0	0	0	0	0	0	0
16	6	150	300	0	0	0	0	0	0	0	0	0	0	0
16	7	150	300	0	0	0	0	0	0	0	0	0	0	0
16	8	150	300	0	0	0	0	0	0	0	0	0	0	0
16	9	150	300	0	0	0	0	0	0	0	0	0	0	0
1	10	0	0	0	202022	100	0	0	0	0	0	0	0	0
4	10	0	10000	119	202022	100	0	0	0	0	0	0	0	0
5	10	0	500	119	202022	100	0	0	0	0	0	0	0	0
6	10	0	500	119	202022	100	0	0	0	0	0	0	0	0
7	10	0	500	119	202022	100	0	0	0	0	0	0	0	0
8	10	0	500	119	202022	100	0	0	0	0	0	0	0	0
9	10	0	700	119	202022	100	0	0	0	0	0	0	0	0
10	10	0	2000	119	202022	100	0	0	0	0	0	0	0	0
11	10	0	3000	119	202022	100	0	0	0	0	0	0	0	0
12	10	0	4000	119	202022	100	0	0	0	0	0	0	0	0
13	10	0	500	0	202022	100	0	0	0	0	0	0	0	0
14	10	0	0	0	202022	100	0	0	0	0	0	0	0	0
15	10	0	0	0	202022	100	0	0	0	0	0	0	0	0
16	10	0	0	0	202022	100	0	0	0	0	0	0	0	0
\.


--
-- TOC entry 6337 (class 0 OID 58042)
-- Dependencies: 324
-- Data for Name: system_mission_stream_tasks; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_mission_stream_tasks (mission_id, card_idx, task_idx, req_type, task_type, limit_count, weapon_series, flag6, map_id, extra1, extra2, extra3) FROM stdin;
1	0	0	2	11	1	0	0	0	0	0	0
1	0	1	2	16	1	0	0	0	0	0	0
1	0	2	2	15	1	0	0	0	0	0	0
1	0	3	2	27	1	0	0	0	0	0	0
1	1	0	3	15	2	0	0	0	0	0	0
1	1	1	2	27	2	0	0	0	0	0	0
1	1	2	2	15	1	4	0	0	0	0	0
1	1	3	2	15	1	5	0	0	0	0	0
1	2	0	2	15	2	0	0	0	0	0	0
1	2	1	2	28	1	0	0	0	0	0	0
1	2	2	2	15	1	3	0	0	0	0	0
1	2	3	2	15	1	4	0	0	0	0	0
1	3	0	2	15	1	5	0	0	0	0	0
1	3	1	2	27	1	0	0	0	0	0	0
1	3	2	2	15	1	4	0	0	0	0	0
1	3	3	2	15	2	0	0	0	0	0	0
1	4	0	2	15	2	0	0	0	0	0	0
1	4	1	2	27	1	0	0	0	0	0	0
1	4	2	2	15	1	3	0	0	0	0	0
1	4	3	2	12	1	0	0	0	0	0	0
1	5	0	2	40	1	3	0	0	0	0	0
1	5	1	2	15	2	0	0	0	0	0	0
1	5	2	3	28	1	0	0	0	0	0	0
1	5	3	2	15	3	5	0	0	0	0	0
1	6	0	2	40	1	4	0	0	0	0	0
1	6	1	2	15	2	4	0	0	0	0	0
1	6	2	2	27	1	0	0	0	0	0	0
1	6	3	2	28	1	3	0	0	0	0	0
1	7	0	2	27	1	0	0	0	0	0	0
1	7	1	2	15	2	3	0	0	0	0	0
1	7	2	2	15	1	4	0	0	0	0	0
1	7	3	2	28	1	0	0	0	0	0	0
1	8	0	2	15	3	5	0	0	0	0	0
1	8	1	2	15	1	2	0	0	0	0	0
1	8	2	2	27	1	0	0	0	0	0	0
1	8	3	2	13	1	0	0	0	0	0	0
1	9	0	2	28	1	0	0	0	0	0	0
1	9	1	3	27	2	0	0	0	0	0	0
1	9	2	2	15	2	5	0	0	0	0	0
1	9	3	2	15	1	3	0	0	0	0	0
2	0	0	2	54	1	0	0	0	0	0	0
2	0	1	2	12	1	0	0	0	0	0	0
2	0	2	2	40	1	3	0	0	0	0	0
2	0	3	2	55	2	0	0	0	0	0	0
2	1	0	2	54	1	0	0	0	0	0	0
2	1	1	2	12	1	0	0	0	0	0	0
2	1	2	2	40	1	4	0	0	0	0	0
2	1	3	2	15	3	0	0	0	0	0	0
2	2	0	2	54	1	0	0	0	0	0	0
2	2	1	2	40	2	5	0	0	0	0	0
2	2	2	2	13	1	0	0	0	0	0	0
2	2	3	2	55	4	0	0	0	0	0	0
2	3	0	2	54	2	0	0	0	0	0	0
2	3	1	2	40	2	5	0	0	0	0	0
2	3	2	2	40	3	3	0	0	0	0	0
2	3	3	2	55	5	0	0	0	0	0	0
2	4	0	2	13	1	0	0	0	0	0	0
2	4	1	2	40	1	4	0	0	0	0	0
2	4	2	2	54	1	0	0	0	0	0	0
2	4	3	2	55	5	0	0	0	0	0	0
2	5	0	2	13	1	0	0	0	0	0	0
2	5	1	2	40	1	5	0	0	0	0	0
2	5	2	2	40	3	3	0	0	0	0	0
2	5	3	2	40	2	4	0	0	0	0	0
2	6	0	2	40	2	3	0	0	0	0	0
2	6	1	2	54	2	0	0	0	0	0	0
2	6	2	2	15	5	0	0	0	0	0	0
2	6	3	2	55	6	0	0	0	0	0	0
2	7	0	2	40	3	5	0	0	0	0	0
2	7	1	2	40	3	4	0	0	0	0	0
2	7	2	2	54	3	0	0	0	0	0	0
2	7	3	2	40	3	3	0	0	0	0	0
2	8	0	2	28	1	0	0	0	0	0	0
2	8	1	2	40	2	4	0	0	0	0	0
2	8	2	2	55	4	0	0	0	0	0	0
2	8	3	2	55	5	0	0	0	0	0	0
2	9	0	2	54	3	0	0	0	0	0	0
2	9	1	2	40	2	3	0	0	0	0	0
2	9	2	2	28	1	0	0	0	0	0	0
2	9	3	0	0	150	0	0	0	0	0	0
3	0	0	2	15	1	0	0	0	0	0	0
3	0	1	2	49	1	0	0	0	0	0	0
3	0	2	2	50	1	0	0	0	0	0	0
3	0	3	2	15	1	0	0	0	0	0	0
3	1	0	2	50	1	0	0	0	0	0	0
3	1	1	2	15	1	4	0	0	0	0	0
3	1	2	2	15	1	5	0	0	0	0	0
3	1	3	2	15	1	0	0	0	0	0	0
3	2	0	2	50	1	0	0	0	0	0	0
3	2	1	2	15	1	3	0	0	0	0	0
3	2	2	2	15	1	4	0	0	0	0	0
3	2	3	2	15	1	5	0	0	0	0	0
3	3	0	2	49	1	0	0	0	0	0	0
3	3	1	2	12	1	0	0	0	0	0	0
3	3	2	2	15	1	0	0	0	0	0	0
3	3	3	2	15	2	0	0	0	0	0	0
3	4	0	2	49	1	0	0	0	0	0	0
3	4	1	2	15	1	4	0	0	0	0	0
3	4	2	2	13	1	0	0	0	0	0	0
3	4	3	2	15	2	3	0	0	0	0	0
3	5	0	2	49	1	5	0	0	0	0	0
3	5	1	2	50	2	0	0	0	0	0	0
3	5	2	2	15	3	5	0	0	0	0	0
3	5	3	2	15	1	4	0	0	0	0	0
3	6	0	2	49	2	4	0	0	0	0	0
3	6	1	2	50	1	0	0	0	0	0	0
3	6	2	2	15	3	3	0	0	0	0	0
3	6	3	2	49	1	0	0	0	0	0	0
3	7	0	2	15	2	3	0	0	0	0	0
3	7	1	2	15	1	4	0	0	0	0	0
3	7	2	2	51	1	0	0	0	0	0	0
3	7	3	2	49	2	3	0	0	0	0	0
3	8	0	2	15	1	2	0	0	0	0	0
3	8	1	2	15	1	5	0	0	0	0	0
3	8	2	2	13	1	0	0	0	0	0	0
3	8	3	2	51	1	0	0	0	0	0	0
3	9	0	2	49	2	0	0	0	0	0	0
3	9	1	2	15	2	5	0	0	0	0	0
3	9	2	2	15	3	3	0	0	0	0	0
3	9	3	0	0	150	0	0	0	0	0	0
4	0	0	2	15	1	3	0	0	0	0	0
4	0	1	2	40	1	3	0	0	0	0	0
4	0	2	2	27	1	0	0	0	0	0	0
4	0	3	2	13	1	0	0	0	0	0	0
4	1	0	2	15	3	4	0	0	0	0	0
4	1	1	2	40	2	4	0	0	0	0	0
4	1	2	2	27	1	0	0	0	0	0	0
4	1	3	2	28	1	0	0	0	0	0	0
4	2	0	2	15	3	5	0	0	0	0	0
4	2	1	2	15	2	0	0	0	0	0	0
4	2	2	2	27	2	0	0	0	0	0	0
4	2	3	2	28	1	0	0	0	0	0	0
4	3	0	2	15	4	3	0	0	0	0	0
4	3	1	2	40	1	4	0	0	0	0	0
4	3	2	2	28	1	0	0	0	0	0	0
4	3	3	2	27	1	0	0	0	0	0	0
4	4	0	2	15	1	4	0	0	0	0	0
4	4	1	2	15	4	0	0	0	0	0	0
4	4	2	2	27	1	0	0	0	0	0	0
4	4	3	2	13	1	0	0	0	0	0	0
4	5	0	2	15	2	4	0	0	0	0	0
4	5	1	2	15	4	0	0	0	0	0	0
4	5	2	2	28	1	0	0	0	0	0	0
4	5	3	2	40	1	5	0	0	0	0	0
4	6	0	2	28	1	3	0	0	0	0	0
4	6	1	2	40	1	5	0	0	0	0	0
4	6	2	2	27	1	0	0	0	0	0	0
4	6	3	2	15	4	0	0	0	0	0	0
4	7	0	2	15	4	4	0	0	0	0	0
4	7	1	2	40	1	5	0	0	0	0	0
4	7	2	2	27	1	0	0	0	0	0	0
4	7	3	2	15	1	7	0	0	0	0	0
4	8	0	2	15	1	5	0	0	0	0	0
4	8	1	2	40	1	4	0	0	0	0	0
4	8	2	2	28	1	3	0	0	0	0	0
4	8	3	2	40	2	3	0	0	0	0	0
4	9	0	2	15	3	4	0	0	0	0	0
4	9	1	2	40	1	4	0	0	0	0	0
4	9	2	2	40	2	5	0	0	0	0	0
4	9	3	2	13	1	0	0	0	0	0	0
5	0	0	2	15	1	3	0	0	0	0	0
5	0	1	2	40	1	3	0	0	0	0	0
5	0	2	2	27	1	0	0	0	0	0	0
5	0	3	2	13	1	0	0	0	0	0	0
5	1	0	2	15	3	3	0	0	0	0	0
5	1	1	2	40	2	3	0	0	0	0	0
5	1	2	2	27	1	0	0	0	0	0	0
5	1	3	2	28	1	0	0	0	0	0	0
5	2	0	2	15	3	3	0	0	0	0	0
5	2	1	2	15	2	0	0	0	0	0	0
5	2	2	2	27	2	0	0	0	0	0	0
5	2	3	2	28	1	0	0	0	0	0	0
5	3	0	2	15	4	3	0	0	0	0	0
5	3	1	2	40	1	4	0	0	0	0	0
5	3	2	2	28	1	0	0	0	0	0	0
5	3	3	2	27	1	0	0	0	0	0	0
5	4	0	2	15	1	3	0	0	0	0	0
5	4	1	2	15	4	0	0	0	0	0	0
5	4	2	2	27	1	0	0	0	0	0	0
5	4	3	2	13	1	0	0	0	0	0	0
5	5	0	2	15	2	3	0	0	0	0	0
5	5	1	2	15	4	0	0	0	0	0	0
5	5	2	2	28	1	0	0	0	0	0	0
5	5	3	2	40	1	5	0	0	0	0	0
5	6	0	2	28	1	3	0	0	0	0	0
5	6	1	2	40	1	5	0	0	0	0	0
5	6	2	2	27	1	0	0	0	0	0	0
5	6	3	2	15	4	0	0	0	0	0	0
5	7	0	2	15	4	3	0	0	0	0	0
5	7	1	2	40	1	5	0	0	0	0	0
5	7	2	2	27	1	0	0	0	0	0	0
5	7	3	2	15	1	1	0	0	0	0	0
5	8	0	2	15	1	3	0	0	0	0	0
5	8	1	2	40	1	4	0	0	0	0	0
5	8	2	2	28	1	3	0	0	0	0	0
5	8	3	2	40	2	3	0	0	0	0	0
5	9	0	2	15	3	3	0	0	0	0	0
5	9	1	2	40	1	4	0	0	0	0	0
5	9	2	2	40	2	5	0	0	0	0	0
5	9	3	3	15	4	0	0	0	0	0	0
6	0	0	2	15	1	5	0	0	0	0	0
6	0	1	2	40	1	5	0	0	0	0	0
6	0	2	2	27	1	0	0	0	0	0	0
6	0	3	2	13	1	0	0	0	0	0	0
6	1	0	2	15	3	5	0	0	0	0	0
6	1	1	2	40	1	5	0	0	0	0	0
6	1	2	2	27	1	0	0	0	0	0	0
6	1	3	2	28	1	0	0	0	0	0	0
6	2	0	2	15	3	5	0	0	0	0	0
6	2	1	2	15	2	0	0	0	0	0	0
6	2	2	2	28	1	0	0	0	0	0	0
6	2	3	2	27	2	0	0	0	0	0	0
6	3	0	2	15	3	5	0	0	0	0	0
6	3	1	2	40	1	4	0	0	0	0	0
6	3	2	2	28	1	0	0	0	0	0	0
6	3	3	2	27	1	0	0	0	0	0	0
6	4	0	2	15	3	5	0	0	0	0	0
6	4	1	2	40	1	3	0	0	0	0	0
6	4	2	2	15	3	0	0	0	0	0	0
6	4	3	2	27	1	0	0	0	0	0	0
6	5	0	2	15	3	5	0	0	0	0	0
6	5	1	2	40	2	5	0	0	0	0	0
6	5	2	2	28	1	0	0	0	0	0	0
6	5	3	2	40	1	4	0	0	0	0	0
6	6	0	2	15	2	5	0	0	0	0	0
6	6	1	2	40	2	5	0	0	0	0	0
6	6	2	2	15	4	0	0	0	0	0	0
6	6	3	2	15	1	2	0	0	0	0	0
6	7	0	2	15	2	5	0	0	0	0	0
6	7	1	2	40	1	5	0	0	0	0	0
6	7	2	2	15	4	0	0	0	0	0	0
6	7	3	2	28	1	0	0	0	0	0	0
6	8	0	2	15	2	5	0	0	0	0	0
6	8	1	2	40	2	3	0	0	0	0	0
6	8	2	2	15	4	0	0	0	0	0	0
6	8	3	2	28	1	5	0	0	0	0	0
6	9	0	2	15	3	5	0	0	0	0	0
6	9	1	2	40	2	3	0	0	0	0	0
6	9	2	2	15	4	0	0	0	0	0	0
6	9	3	3	40	1	4	0	0	0	0	0
7	0	0	2	15	1	4	0	0	0	0	0
7	0	1	2	40	1	4	0	0	0	0	0
7	0	2	2	27	1	0	0	0	0	0	0
7	0	3	2	13	1	0	0	0	0	0	0
7	1	0	2	15	2	4	0	0	0	0	0
7	1	1	2	40	2	3	0	0	0	0	0
7	1	2	2	27	1	0	0	0	0	0	0
7	1	3	2	28	1	0	0	0	0	0	0
7	2	0	2	15	3	4	0	0	0	0	0
7	2	1	2	15	2	0	0	0	0	0	0
7	2	2	2	27	2	0	0	0	0	0	0
7	2	3	2	28	1	0	0	0	0	0	0
7	3	0	2	28	1	4	0	0	0	0	0
7	3	1	2	40	1	5	0	0	0	0	0
7	3	2	2	27	1	0	0	0	0	0	0
7	3	3	2	15	1	7	0	0	0	0	0
7	4	0	2	15	3	4	0	0	0	0	0
7	4	1	2	27	1	0	0	0	0	0	0
7	4	2	2	13	1	0	0	0	0	0	0
7	4	3	2	40	1	3	0	0	0	0	0
7	5	0	2	15	3	4	0	0	0	0	0
7	5	1	2	28	1	0	0	0	0	0	0
7	5	2	2	40	1	3	0	0	0	0	0
7	5	3	2	15	2	7	0	0	0	0	0
7	6	0	2	15	2	4	0	0	0	0	0
7	6	1	2	40	2	3	0	0	0	0	0
7	6	2	2	15	2	0	0	0	0	0	0
7	6	3	2	27	1	4	0	0	0	0	0
7	7	0	2	15	4	0	0	0	0	0	0
7	7	1	2	40	2	3	0	0	0	0	0
7	7	2	2	28	1	0	0	0	0	0	0
7	7	3	2	15	1	7	0	0	0	0	0
7	8	0	2	15	2	4	0	0	0	0	0
7	8	1	2	40	1	3	0	0	0	0	0
7	8	2	2	27	1	0	0	0	0	0	0
7	8	3	2	40	1	4	0	0	0	0	0
7	9	0	2	15	3	4	0	0	0	0	0
7	9	1	2	40	2	3	0	0	0	0	0
7	9	2	2	40	1	5	0	0	0	0	0
7	9	3	3	15	4	0	0	0	0	0	0
8	0	0	2	15	1	5	0	0	0	0	0
8	0	1	2	40	1	5	0	0	0	0	0
8	0	2	2	27	1	0	0	0	0	0	0
8	0	3	2	13	1	0	0	0	0	0	0
8	1	0	2	15	3	5	0	0	0	0	0
8	1	1	2	40	1	5	0	0	0	0	0
8	1	2	2	27	1	0	0	0	0	0	0
8	1	3	2	28	1	0	0	0	0	0	0
8	2	0	2	15	3	5	0	0	0	0	0
8	2	1	2	15	2	0	0	0	0	0	0
8	2	2	2	28	1	0	0	0	0	0	0
8	2	3	2	27	2	0	0	0	0	0	0
8	3	0	2	15	3	5	0	0	0	0	0
8	3	1	2	40	1	4	0	0	0	0	0
8	3	2	2	28	1	0	0	0	0	0	0
8	3	3	2	27	1	0	0	0	0	0	0
8	4	0	2	15	3	5	0	0	0	0	0
8	4	1	2	40	1	3	0	0	0	0	0
8	4	2	2	15	3	0	0	0	0	0	0
8	4	3	2	27	1	0	0	0	0	0	0
8	5	0	2	15	3	5	0	0	0	0	0
8	5	1	2	40	2	5	0	0	0	0	0
8	5	2	2	28	1	0	0	0	0	0	0
8	5	3	2	40	1	4	0	0	0	0	0
8	6	0	2	15	2	5	0	0	0	0	0
8	6	1	2	40	2	5	0	0	0	0	0
8	6	2	2	15	4	0	0	0	0	0	0
8	6	3	2	15	1	2	0	0	0	0	0
8	7	0	2	15	2	5	0	0	0	0	0
8	7	1	2	40	1	5	0	0	0	0	0
8	7	2	2	15	4	0	0	0	0	0	0
8	7	3	2	28	1	0	0	0	0	0	0
8	8	0	2	15	2	5	0	0	0	0	0
8	8	1	2	40	2	3	0	0	0	0	0
8	8	2	2	15	4	0	0	0	0	0	0
8	8	3	2	28	1	5	0	0	0	0	0
8	9	0	2	15	3	5	0	0	0	0	0
8	9	1	2	40	2	3	0	0	0	0	0
8	9	2	2	15	4	0	0	0	0	0	0
8	9	3	3	40	1	4	0	0	0	0	0
9	0	0	2	15	3	7	0	0	0	0	0
9	0	1	2	40	1	3	0	0	0	0	0
9	0	2	2	27	1	0	0	0	0	0	0
9	0	3	2	15	5	0	0	0	0	0	0
9	1	0	2	30	1	0	0	0	0	0	0
9	1	1	2	40	2	3	0	0	0	0	0
9	1	2	2	15	1	7	0	0	0	0	0
9	1	3	2	27	2	0	0	0	0	0	0
9	2	0	2	30	1	0	0	0	0	0	0
9	2	1	2	15	2	0	0	0	0	0	0
9	2	2	2	27	2	0	0	0	0	0	0
9	2	3	2	40	1	5	0	0	0	0	0
9	3	0	2	27	3	0	0	0	0	0	0
9	3	1	2	40	1	4	0	0	0	0	0
9	3	2	2	15	3	0	0	0	0	0	0
9	3	3	2	28	1	0	0	0	0	0	0
9	4	0	2	15	4	0	0	0	0	0	0
9	4	1	2	27	1	0	0	0	0	0	0
9	4	2	2	15	1	7	0	0	0	0	0
9	4	3	2	15	2	3	0	0	0	0	0
9	5	0	2	15	3	7	0	0	0	0	0
9	5	1	2	15	4	0	0	0	0	0	0
9	5	2	2	28	1	0	0	0	0	0	0
9	5	3	2	40	2	3	0	0	0	0	0
9	6	0	2	28	2	0	0	0	0	0	0
9	6	1	2	40	1	5	0	0	0	0	0
9	6	2	2	15	4	0	0	0	0	0	0
9	6	3	2	27	1	0	0	0	0	0	0
9	7	0	2	15	4	0	0	0	0	0	0
9	7	1	2	40	1	5	0	0	0	0	0
9	7	2	2	27	1	0	0	0	0	0	0
9	7	3	2	15	2	7	0	0	0	0	0
9	8	0	2	15	4	0	0	0	0	0	0
9	8	1	2	40	1	4	0	0	0	0	0
9	8	2	2	28	2	0	0	0	0	0	0
9	8	3	2	15	2	4	0	0	0	0	0
9	9	0	2	30	3	0	0	0	0	0	0
9	9	1	2	40	2	5	0	0	0	0	0
9	9	2	2	40	1	4	0	0	0	0	0
9	9	3	3	15	4	0	0	0	0	0	0
10	0	0	2	27	2	4	0	0	0	0	0
10	0	1	2	15	8	0	0	0	0	0	0
10	0	2	2	28	2	0	0	0	0	0	0
10	0	3	2	40	2	4	0	0	0	0	0
10	1	0	2	15	4	3	0	0	0	0	0
10	1	1	2	15	8	0	0	0	0	0	0
10	1	2	2	30	1	0	0	0	0	0	0
10	1	3	2	13	1	0	0	0	0	0	0
10	2	0	2	15	4	5	0	0	0	0	0
10	2	1	2	28	1	0	0	0	0	0	0
10	2	2	2	15	1	7	0	0	0	0	0
10	2	3	2	27	1	0	0	0	0	0	0
10	3	0	2	15	3	3	0	0	0	0	0
10	3	1	2	28	1	3	0	0	0	0	0
10	3	2	2	15	8	0	0	0	0	0	0
10	3	3	2	15	1	7	0	0	0	0	0
10	4	0	2	15	7	3	0	0	0	0	0
10	4	1	2	27	1	3	0	0	0	0	0
10	4	2	2	40	2	4	0	0	0	0	0
10	4	3	2	28	1	0	0	0	0	0	0
10	5	0	2	15	5	4	0	0	0	0	0
10	5	1	2	40	3	5	0	0	0	0	0
10	5	2	2	44	1	0	0	0	0	0	0
10	5	3	2	15	9	0	0	0	0	0	0
10	6	0	2	15	7	5	0	0	0	0	0
10	6	1	2	27	2	0	0	0	0	0	0
10	6	2	2	28	2	0	0	0	0	0	0
10	6	3	2	40	1	5	0	0	0	0	0
10	7	0	2	15	5	0	0	0	0	0	0
10	7	1	2	15	2	3	0	0	0	0	0
10	7	2	2	40	1	3	0	0	0	0	0
10	7	3	2	27	2	0	0	0	0	0	0
10	8	0	2	40	5	3	0	0	0	0	0
10	8	1	2	13	1	0	0	0	0	0	0
10	8	2	2	30	1	0	0	0	0	0	0
10	8	3	2	15	1	4	0	0	0	0	0
10	9	0	2	27	3	0	0	0	0	0	0
10	9	1	2	15	1	5	0	0	0	0	0
10	9	2	2	15	2	1	0	0	0	0	0
10	9	3	2	15	6	0	0	0	0	0	0
11	0	0	2	40	3	5	0	0	0	0	0
11	0	1	2	15	2	5	0	0	0	0	0
11	0	2	2	28	1	0	0	0	0	0	0
11	0	3	2	15	12	0	0	0	0	0	0
11	1	0	2	27	3	4	0	0	0	0	0
11	1	1	2	28	2	0	0	0	0	0	0
11	1	2	2	15	4	4	0	0	0	0	0
11	1	3	2	40	4	3	0	0	0	0	0
11	2	0	2	40	5	3	0	0	0	0	0
11	2	1	2	15	1	2	0	0	0	0	0
11	2	2	2	15	5	3	0	0	0	0	0
11	2	3	2	27	2	0	0	0	0	0	0
11	3	0	2	44	1	0	0	0	0	0	0
11	3	1	2	30	1	0	0	0	0	0	0
11	3	2	2	28	1	0	0	0	0	0	0
11	3	3	2	15	7	0	0	0	0	0	0
11	4	0	2	15	3	5	0	0	0	0	0
11	4	1	2	15	11	0	0	0	0	0	0
11	4	2	2	40	2	5	0	0	0	0	0
11	4	3	2	28	1	0	0	0	0	0	0
11	5	0	2	27	2	4	0	0	0	0	0
11	5	1	2	15	10	0	0	0	0	0	0
11	5	2	2	28	1	0	0	0	0	0	0
11	5	3	2	30	1	0	0	0	0	0	0
11	6	0	2	41	1	4	0	0	0	0	0
11	6	1	2	27	1	3	0	0	0	0	0
11	6	2	2	44	1	0	0	0	0	0	0
11	6	3	2	15	5	3	0	0	0	0	0
11	7	0	2	15	10	0	0	0	0	0	0
11	7	1	2	40	3	4	0	0	0	0	0
11	7	2	2	15	1	3	0	0	0	0	0
11	7	3	2	28	1	0	0	0	0	0	0
11	8	0	2	27	5	0	0	0	0	0	0
11	8	1	2	40	3	3	0	0	0	0	0
11	8	2	2	27	1	4	0	0	0	0	0
11	8	3	2	15	3	0	0	0	0	0	0
11	9	0	2	40	3	5	0	0	0	0	0
11	9	1	2	27	2	4	0	0	0	0	0
11	9	2	2	15	1	3	0	0	0	0	0
11	9	3	2	15	3	0	0	0	0	0	0
12	0	0	2	30	1	0	0	0	0	0	0
12	0	1	2	27	1	5	0	0	0	0	0
12	0	2	2	15	13	0	0	0	0	0	0
12	0	3	2	40	4	3	0	0	0	0	0
12	1	0	2	15	1	1	0	0	0	0	0
12	1	1	2	28	2	0	0	0	0	0	0
12	1	2	2	15	4	3	0	0	0	0	0
12	1	3	2	15	7	0	0	0	0	0	0
12	2	0	2	15	3	4	0	0	0	0	0
12	2	1	2	47	1	0	0	0	0	0	0
12	2	2	2	27	3	0	0	0	0	0	0
12	2	3	2	40	2	5	0	0	0	0	0
12	3	0	2	15	12	0	0	0	0	0	0
12	3	1	2	28	1	5	0	0	0	0	0
12	3	2	2	27	1	0	0	0	0	0	0
12	3	3	2	44	1	0	0	0	0	0	0
12	4	0	2	28	1	3	0	0	0	0	0
12	4	1	2	15	14	0	0	0	0	0	0
12	4	2	2	44	1	0	0	0	0	0	0
12	4	3	2	40	2	4	0	0	0	0	0
12	5	0	2	40	1	5	0	0	0	0	0
12	5	1	2	15	3	5	0	0	0	0	0
12	5	2	2	28	1	0	0	0	0	0	0
12	5	3	2	15	3	3	0	0	0	0	0
12	6	0	2	15	15	0	0	0	0	0	0
12	6	1	2	30	1	0	0	0	0	0	0
12	6	2	2	27	2	0	0	0	0	0	0
12	6	3	2	15	1	1	0	0	0	0	0
12	7	0	2	27	1	0	0	0	0	0	0
12	7	1	2	15	4	0	0	0	0	0	0
12	7	2	2	28	2	5	0	0	0	0	0
12	7	3	2	40	2	3	0	0	0	0	0
12	8	0	2	28	3	0	0	0	0	0	0
12	8	1	2	15	1	5	0	0	0	0	0
12	8	2	3	15	3	0	0	0	0	0	0
12	8	3	2	40	3	4	0	0	0	0	0
12	9	0	2	15	3	4	0	0	0	0	0
12	9	1	3	15	4	0	0	0	0	0	0
12	9	2	2	15	3	7	0	0	0	0	0
12	9	3	2	27	2	0	0	0	0	0	0
13	0	0	2	2	1	0	0	0	0	0	0
13	0	1	2	15	5	0	0	0	0	0	0
13	0	2	2	27	3	0	0	0	0	0	0
13	0	3	2	13	1	0	0	0	0	0	0
13	1	0	2	1	1	0	0	0	0	0	0
13	1	1	2	15	10	0	0	0	0	0	0
13	1	2	2	28	2	0	0	0	0	0	0
13	1	3	2	11	1	0	0	0	0	0	0
13	2	0	2	15	7	0	0	0	0	0	0
13	2	1	2	27	5	0	0	0	0	0	0
13	2	2	2	2	2	0	0	0	0	0	0
13	2	3	2	13	2	0	0	0	0	0	0
13	3	0	2	15	15	0	0	0	0	0	0
13	3	1	2	30	3	0	0	0	0	0	0
13	3	2	2	27	7	0	0	0	0	0	0
13	3	3	2	14	1	0	0	0	0	0	0
13	4	0	2	15	20	0	0	0	0	0	0
13	4	1	2	2	3	0	0	0	0	0	0
13	4	2	2	1	3	0	0	0	0	0	0
13	4	3	2	28	5	0	0	0	0	0	0
13	5	0	2	27	10	0	0	0	0	0	0
13	5	1	2	15	25	0	0	0	0	0	0
13	5	2	2	13	3	0	0	0	0	0	0
13	5	3	2	2	5	0	0	0	0	0	0
13	6	0	2	15	30	0	0	0	0	0	0
13	6	1	2	30	5	0	0	0	0	0	0
13	6	2	2	27	10	0	0	0	0	0	0
13	6	3	2	1	5	0	0	0	0	0	0
13	7	0	2	15	35	0	0	0	0	0	0
13	7	1	2	28	7	0	0	0	0	0	0
13	7	2	2	2	7	0	0	0	0	0	0
13	7	3	2	13	5	0	0	0	0	0	0
13	8	0	2	27	15	0	0	0	0	0	0
13	8	1	2	15	40	0	0	0	0	0	0
13	8	2	2	30	7	0	0	0	0	0	0
13	8	3	2	2	10	0	0	0	0	0	0
13	9	0	2	15	50	0	0	0	0	0	0
13	9	1	2	27	20	0	0	0	0	0	0
13	9	2	2	28	10	0	0	0	0	0	0
13	9	3	2	13	10	0	0	0	0	0	0
14	0	0	2	55	6	0	0	0	0	0	0
14	0	1	2	54	3	0	0	0	0	0	0
14	0	2	2	40	4	5	0	0	0	0	0
14	0	3	2	13	2	0	0	0	0	0	0
14	1	0	2	54	3	0	0	0	0	0	0
14	1	1	2	55	4	0	0	0	0	0	0
14	1	2	2	13	1	0	0	0	0	0	0
14	1	3	2	40	5	3	0	0	0	0	0
14	2	0	2	28	2	0	0	0	0	0	0
14	2	1	2	55	7	0	0	0	0	0	0
14	2	2	2	40	4	4	0	0	0	0	0
14	2	3	2	40	5	3	0	0	0	0	0
14	3	0	2	55	6	0	0	0	0	0	0
14	3	1	2	54	4	0	0	0	0	0	0
14	3	2	2	40	4	5	0	0	0	0	0
14	3	3	2	40	5	3	0	0	0	0	0
14	4	0	2	40	5	3	0	0	0	0	0
14	4	1	2	13	1	0	0	0	0	0	0
14	4	2	2	55	6	0	0	0	0	0	0
14	4	3	2	40	4	4	0	0	0	0	0
14	5	0	2	54	3	0	0	0	0	0	0
14	5	1	2	28	2	0	0	0	0	0	0
14	5	2	2	40	5	3	0	0	0	0	0
14	5	3	2	55	8	0	0	0	0	0	0
14	6	0	2	55	6	0	0	0	0	0	0
14	6	1	2	40	4	4	0	0	0	0	0
14	6	2	2	54	3	0	0	0	0	0	0
14	6	3	2	40	3	5	0	0	0	0	0
14	7	0	2	40	6	3	0	0	0	0	0
14	7	1	2	54	3	0	0	0	0	0	0
14	7	2	2	28	1	0	0	0	0	0	0
14	7	3	2	55	8	0	0	0	0	0	0
14	8	0	2	30	1	0	0	0	0	0	0
14	8	1	2	40	7	3	0	0	0	0	0
14	8	2	2	55	8	0	0	0	0	0	0
14	8	3	2	54	4	0	0	0	0	0	0
14	9	0	2	54	5	0	0	0	0	0	0
14	9	1	2	40	5	5	0	0	0	0	0
14	9	2	2	28	2	0	0	0	0	0	0
14	9	3	2	13	2	0	0	0	0	0	0
15	0	0	2	15	5	0	0	0	0	0	0
15	0	1	2	49	2	0	0	0	0	0	0
15	0	2	2	51	1	0	0	0	0	0	0
15	0	3	2	13	1	0	0	0	0	0	0
15	1	0	2	15	4	4	0	0	0	0	0
15	1	1	2	28	1	0	0	0	0	0	0
15	1	2	2	50	1	0	0	0	0	0	0
15	1	3	2	15	4	5	0	0	0	0	0
15	2	0	2	15	4	0	0	0	0	0	0
15	2	1	2	49	2	0	0	0	0	0	0
15	2	2	2	28	1	0	0	0	0	0	0
15	2	3	2	15	6	3	0	0	0	0	0
15	3	0	2	15	4	4	0	0	0	0	0
15	3	1	2	15	1	7	0	0	0	0	0
15	3	2	2	51	2	0	0	0	0	0	0
15	3	3	2	15	6	0	0	0	0	0	0
15	4	0	2	15	5	0	0	0	0	0	0
15	4	1	2	15	3	3	0	0	0	0	0
15	4	2	2	50	2	0	0	0	0	0	0
15	4	3	2	49	3	0	0	0	0	0	0
15	5	0	2	50	2	0	0	0	0	0	0
15	5	1	2	28	2	0	0	0	0	0	0
15	5	2	2	49	3	4	0	0	0	0	0
15	5	3	2	52	1	0	0	0	0	0	0
15	6	0	2	15	4	5	0	0	0	0	0
15	6	1	2	51	2	0	0	0	0	0	0
15	6	2	2	15	6	3	0	0	0	0	0
15	6	3	2	13	1	0	0	0	0	0	0
15	7	0	2	49	3	0	0	0	0	0	0
15	7	1	2	15	6	0	0	0	0	0	0
15	7	2	2	15	4	6	0	0	0	0	0
15	7	3	2	50	3	0	0	0	0	0	0
15	8	0	2	15	6	0	0	0	0	0	0
15	8	1	2	28	2	0	0	0	0	0	0
15	8	2	2	52	1	0	0	0	0	0	0
15	8	3	2	49	4	0	0	0	0	0	0
15	9	0	2	15	7	0	0	0	0	0	0
15	9	1	2	51	2	0	0	0	0	0	0
15	9	2	2	15	2	7	0	0	0	0	0
15	9	3	2	15	6	5	0	0	0	0	0
16	0	0	2	28	1	0	0	0	0	0	0
16	0	1	1	13	1	0	0	0	0	0	0
16	0	2	2	15	2	4	0	0	0	0	0
16	0	3	2	15	4	0	0	0	0	0	0
16	1	0	2	15	6	0	0	0	0	0	0
16	1	1	2	15	4	3	0	0	0	0	0
16	1	2	2	51	2	0	0	0	0	0	0
16	1	3	2	49	3	0	0	0	0	0	0
16	2	0	2	28	1	5	0	0	0	0	0
16	2	1	1	50	4	0	0	0	0	0	0
16	2	2	2	49	3	3	0	0	0	0	0
16	2	3	2	15	7	0	0	0	0	0	0
16	3	0	2	15	6	0	0	0	0	0	0
16	3	1	2	28	1	0	0	0	0	0	0
16	3	2	2	15	4	5	0	0	0	0	0
16	3	3	2	49	2	0	0	0	0	0	0
16	4	0	2	15	6	4	0	0	0	0	0
16	4	1	2	49	2	5	0	0	0	0	0
16	4	2	1	53	1	0	0	0	0	0	0
16	4	3	2	44	1	0	0	0	0	0	0
16	5	0	2	49	3	4	0	0	0	0	0
16	5	1	2	15	4	6	0	0	0	0	0
16	5	2	2	50	2	0	0	0	0	0	0
16	5	3	2	15	6	0	0	0	0	0	0
16	6	0	3	15	1	7	0	0	0	0	0
16	6	1	2	15	6	4	0	0	0	0	0
16	6	2	3	30	1	0	0	0	0	0	0
16	6	3	2	49	3	3	0	0	0	0	0
16	7	0	2	15	1	1	0	0	0	0	0
16	7	1	2	49	3	5	0	0	0	0	0
16	7	2	1	51	1	0	0	0	0	0	0
16	7	3	2	15	4	0	0	0	0	0	0
16	8	0	2	15	7	3	0	0	0	0	0
16	8	1	2	28	1	0	0	0	0	0	0
16	8	2	2	49	3	4	0	0	0	0	0
16	8	3	2	15	10	0	0	0	0	0	0
16	9	0	2	15	10	0	0	0	0	0	0
16	9	1	2	28	1	0	0	0	0	0	0
16	9	2	1	52	1	0	0	0	0	0	0
16	9	3	2	49	4	3	0	0	0	0	0
\.


--
-- TOC entry 6338 (class 0 OID 58066)
-- Dependencies: 325
-- Data for Name: system_mission_streams; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_mission_streams (mission_id, name, description, enabled) FROM stdin;
1	Tutorial Mission Card	Common Mission	t
2	Dino Tutorial Mission Card	Dino Tutorial Mission	t
3	Human Tutorial Mission Card	Human Tutorial Mission	t
4	Double Lift Mission Card	Double Lift Mission	t
5	Assault Mission Card	Assault Mission	t
6	Support Mission Card	Support Mission	t
7	Infiltration Mission Card	Infiltration Mission	t
8	Special Mission Card	Special Mission	t
9	Defcon Mission Card	Defcon Mission	t
10	Comission Mission Card	Comission Mission	t
11	Company Mission Card	Company Mission	t
12	Field Mission Card	Field Mission	t
13	Event Mission Card	Event Action Quest	t
14	Dino Basic Mission Card	Dino Basic Mission	t
15	Human Basic Mission Card	Human Basic Mission	t
16	Reinforced Mission Card	Reinforced Mission	t
\.


--
-- TOC entry 6339 (class 0 OID 58075)
-- Dependencies: 326
-- Data for Name: system_pc_cafe_rewards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_pc_cafe_rewards (cafe_type, seq, item_id, name) FROM stdin;
Silver	0	103218	SCAR-L FC PBNC 2015 US
Silver	1	104214	OA-93 PBNC 2015 US
Silver	2	106057	SPAS-15 MSC PBNC 2015 US
Silver	3	105119	XM-2010 PBNC 2015 US
Silver	4	1600180	Skill Time Boos X2
Silver	5	1600173	Bonus Control Item
Silver	6	1600174	Bonus Accuracy Item
Silver	7	1600175	Bonus Penetration Item
Silver	8	1600176	Bonus Damage Item
Silver	9	1600177	Bonus Defense Item
Silver	10	1600178	Bonus Reduction Item
Gold	5	301098	Hair Dryer
Gold	6	323010	Zombie Tooth Knuckle
Gold	7	2700013	PBTN Beret
Gold	9	528005	Medical Kit Opor Ayam
\.


--
-- TOC entry 6340 (class 0 OID 58083)
-- Dependencies: 327
-- Data for Name: system_pc_cafes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_pc_cafes (cafe_type, exp_up, point_up) FROM stdin;
Silver	250	1000
Gold	500	5000
\.


--
-- TOC entry 6341 (class 0 OID 58091)
-- Dependencies: 328
-- Data for Name: system_permissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_permissions (key, name, description) FROM stdin;
1	observer_enabled	Enable observer check box in rooms
2	helpcommand	Allow to use :help %page% command
3	hostcommand	Allow to use room master commands
4	testcommand	Allow to use vip commands for speed-up dev phase
5	moderatorcommand	Allow to use all the commands for moderator
6	gamemastercommand	Allow to use all the commands for gamemaster
7	developercommand	Allow to use all the commands for developer
\.


--
-- TOC entry 6342 (class 0 OID 58098)
-- Dependencies: 329
-- Data for Name: system_player_rank_rewards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_player_rank_rewards (rank_id, ordinal, good_id) FROM stdin;
0	0	103193
0	1	202017
0	2	301149
1	1	214004
1	2	301011
2	0	105087
2	2	301066
3	0	106017
3	1	202022
3	2	301012
4	0	103121
4	1	301147
5	0	104075
5	1	301024
6	0	105015
6	1	301021
7	0	106018
7	1	301041
8	0	103114
8	1	301017
9	0	104136
9	1	301017
10	0	105017
11	1	301047
12	0	202052
13	1	601037
17	0	202026
21	0	301017
22	0	301017
23	0	301017
23	1	800216
24	0	301004
25	0	301049
26	0	301009
27	0	301018
28	0	103063
28	1	301009
29	1	301012
30	1	301066
31	0	301057
32	0	104011
32	1	301011
33	0	2000500
34	0	2000500
35	0	2000500
36	0	2000500
37	0	2000500
38	0	2000500
39	0	2000500
40	0	2000500
41	0	2000500
42	0	2000500
43	0	2000500
44	0	2000500
46	0	2001000
46	1	800216
47	0	2001000
47	1	800216
48	0	2001000
48	1	800216
49	0	2001000
49	1	800216
50	0	2001000
50	1	800216
51	0	2001000
51	1	800216
1	0	104005
2	1	202022
12	2	602019
15	1	601015
15	2	602039
17	1	601022
17	2	602023
18	0	202067
18	1	601001
18	2	602019
19	0	202067
20	0	202067
20	1	601068
20	2	602067
30	0	105121
45	0	601001
45	1	602019
\.


--
-- TOC entry 6343 (class 0 OID 58104)
-- Dependencies: 330
-- Data for Name: system_player_ranks; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_player_ranks (id, title, on_next_level, on_gold_up, on_all_exp) FROM stdin;
0		2000	0	0
1		3000	1000	2000
2		4000	2000	5000
3		5000	4000	9000
4		7000	6000	14000
5		9000	8000	21000
6		11000	8000	30000
7		13500	8000	41000
8		16000	10000	54500
9		18500	10000	70500
10		21000	10000	89000
11		24000	10000	110000
12		27000	12000	134000
13		30000	12000	161000
14		33000	12000	191000
15		36000	12000	224000
16		41000	12000	260000
17		46000	14000	301000
18		51000	14000	347000
19		56000	14000	398000
20		62000	14000	454000
21		68000	16000	516000
22		74000	16000	584000
23		80000	16000	658000
24		86000	16000	738000
25		93000	16000	824000
26		100000	18000	917000
27		107000	18000	1017000
28		114000	18000	1124000
29		121000	18000	1238000
30		151000	18000	1359000
31		181000	20000	1510000
32		211000	20000	1691000
33		241000	20000	1902000
34		271000	20000	2143000
35		311000	20000	2414000
36		351000	22000	2725000
37		391000	22000	3076000
38		413000	22000	3467000
39		471000	22000	3898000
40		521000	22000	4369000
41		571000	24000	4890000
42		621000	24000	5461000
43		671000	24000	6082000
44		721000	24000	6753000
45		781000	24000	7474000
46		851000	28000	8255000
47		931000	32000	9106000
48		1021000	36000	10037000
49		1121000	40000	11058000
50		100000000	60000	12179000
51		100000000	60000	12179000
52		120000000	70000	14529000
53		130000000	75000	15979000
54		140000000	80000	17629000
55		150000000	85000	19479000
56		160000000	90000	21529000
\.


--
-- TOC entry 6344 (class 0 OID 58118)
-- Dependencies: 331
-- Data for Name: system_random_box_rewards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_random_box_rewards (box_id, seq, idx, good_id, percent, is_special) FROM stdin;
\.


--
-- TOC entry 6345 (class 0 OID 58128)
-- Dependencies: 332
-- Data for Name: system_random_boxes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_random_boxes (box_id, items_count, description) FROM stdin;
1800120	9	\N
1800121	10	\N
1800131	14	\N
1800708	31	\N
1800914	16	\N
1801809	40	\N
\.


--
-- TOC entry 6346 (class 0 OID 58136)
-- Dependencies: 333
-- Data for Name: system_redeem_code_rewards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_redeem_code_rewards (token, type, ordinal, good_id) FROM stdin;
\.


--
-- TOC entry 6347 (class 0 OID 58145)
-- Dependencies: 334
-- Data for Name: system_redeem_codes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_redeem_codes (token, type, ticket_count, player_ration, gold_reward, cash_reward, tags_reward) FROM stdin;
HAZE50KCASHDOIS	VOUCHER	150	1	0	50000	300
HAZE3PHA73GA8SH	VOUCHER	100	1	3000	3000	10
HAZE9X8A2B4C6D8	VOUCHER	100	1	3000	3000	10
HAZE5Y7C3D9E1F5	VOUCHER	100	1	3000	3000	10
HAZE2Z4X6V8B9N3	VOUCHER	100	1	3000	3000	10
HAZE8Q1W3E5R7T9	VOUCHER	100	1	3000	3000	10
HAZE3P7L9K2J4H6	VOUCHER	100	1	3000	3000	10
HAZE6M8N1B2V3C4	VOUCHER	100	1	3000	3000	10
HAZE4Z7X2C9V8B3	VOUCHER	100	1	3000	3000	10
HAZE1Q5W9E3R7T2	VOUCHER	100	1	3000	3000	10
HAZE7P3L6K9J2H4	VOUCHER	100	1	3000	3000	10
HAZE9M2N4B6V8C1	VOUCHER	100	1	3000	3000	10
HAZEPBIC20192837	COUPON	100	3	0	0	0
HAZERIVALYXJAUDSH	COUPON	100	3	0	0	0
HAZEREDSTARGAHSD	COUPON	100	3	0	0	0
HAZEPROMOCOMENT	COUPON	30	1	0	0	0
\.


--
-- TOC entry 6348 (class 0 OID 58162)
-- Dependencies: 335
-- Data for Name: system_rules_room; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_rules_room (item_id, item_name, latam, torneo, ic, ligacuchillera, evento1, evento2, evento3) FROM stdin;
103015	AK SOPMOD	f	f	f	f	t	t	f
103075	AUG A3 EV	f	f	f	f	t	f	f
103077	F2000 Sl. EV	f	f	f	f	t	t	f
103197	AUG A3 4game	f	f	f	f	t	f	f
103021	M4A1 Sl.	f	f	f	f	t	t	f
103020	SG 550 Wh.	f	f	f	f	t	t	f
103038	G36C Ext. D	f	f	f	f	t	t	f
103143	FG 42	f	f	f	f	t	t	f
103044	M4 SR-16 Lv3	f	f	f	f	t	t	f
103079	M4A1 Ext. EV	f	f	f	f	t	t	f
103103	M4A1 D-Hunter	f	f	f	f	t	t	f
103105	FAMAS G2 Commando Galaxy	f	f	f	f	t	t	f
103096	SCAR-L F.C	f	f	f	f	t	t	f
103121	M4A1 PBIC2013	f	f	f	f	t	t	f
103175	SCAR-L Carbine D	f	f	f	f	t	t	f
103146	G36C Elite	f	f	f	f	t	t	f
103181	AUG A3 Sheep	f	f	f	f	t	f	f
103113	Famas G2 GRS EV	f	f	f	f	t	t	f
103071	AUG A3 IC	f	f	f	f	t	f	f
103052	FAMAS G2 M203	f	f	f	f	t	t	f
103072	AK-47 OLD SPEC	f	f	f	f	t	t	f
103115	AN-94	f	f	f	f	t	t	f
103198	AUG A3 4game Special	f	f	f	f	t	f	f
103120	AUG A3 PBIC2013	f	f	f	f	t	f	f
103111	AUG A3 BR Camo	f	f	f	f	t	f	f
103045	M4 SR-16 F.C	f	f	f	f	t	t	f
103170	SCAR-L Carbine G.	f	f	f	f	t	t	f
103069	SCAR-H CQC	f	f	f	f	t	t	f
103080	M4A1 S. EV	f	f	f	f	t	t	f
103042	M4 SR-16 Lv1	f	f	f	f	t	t	f
103228	AUG A3 Camo Soldier	f	f	f	f	t	f	f
103145	FG 42 G.	f	f	f	f	t	t	f
103101	AK SOPMOD PBNC	f	f	f	f	t	t	f
103037	AUG A3 G	f	f	f	f	t	f	f
103097	AUG A3 GRS	f	f	f	f	t	f	f
103149	AUG A3 Star	f	f	f	f	t	f	f
103161	AUG A3 NonLogo LATIN3	f	f	f	f	t	f	f
103224	AUG A3 Basketball	f	f	f	f	t	f	f
103167	AN-94 G.	f	f	f	f	t	t	f
103165	AUG A3 Toy	f	f	f	f	t	f	f
103250	AUG A3 Cupid	f	f	f	f	t	f	f
103180	AUG A3 CNY 2015	f	f	f	f	t	f	f
103117	SG-550 Reload	f	f	f	f	t	t	f
103114	M4A1 Elite	f	f	f	f	t	t	f
103112	AUG A3 Turkey	f	f	f	f	t	f	f
103122	AK-47 PBIC2013	f	f	f	f	t	t	f
103081	M4A1 Sl. EV	f	f	f	f	t	t	f
103051	FAMAS G2 Sniper	f	f	f	f	t	t	f
103054	AK-47 G. D	f	f	f	f	t	t	f
103055	M4A1 Wh. D	f	f	f	f	t	t	f
103147	AUG A3 Inferno	f	f	f	f	t	f	f
103109	AUG A3 TW1st	f	f	f	f	t	f	f
103130	AUG A3 Gold Bloody	f	f	f	f	t	f	f
103159	AUG A3 PBIC2014	f	f	f	f	t	f	f
103060	M4A1	f	f	f	f	t	t	f
103094	SCAR-L Carbine	f	f	f	f	t	t	f
103058	AK47 F.C	f	f	f	f	t	t	f
103095	SCAR-L Recon	f	f	f	f	t	t	f
103171	AUG A3 Latin4	f	f	f	f	t	f	f
103152	AK SOPMOD BR Camo 2014	f	f	f	f	t	t	f
103153	SC-2010	f	f	f	f	t	t	f
103018	SG 550 Mb.	f	f	f	f	t	t	f
103043	M4 SR-16 Lv2	f	f	f	f	t	t	f
103104	AUG A3 Galaxy	f	f	f	f	t	f	f
103039	AK SOPMOD D	f	f	f	f	t	t	f
103048	AUG A3 Black	f	f	f	f	t	f	f
103010	M4A1 S.	f	f	f	f	t	t	f
103050	FAMAS G2 Commando	f	f	f	f	t	t	f
103046	F2013 Sl.(Period)	f	f	f	f	t	t	f
103093	AUG A3 Blaze	f	f	f	f	t	f	f
103090	FAMAS G2/M	f	f	f	f	t	t	f
103049	FAMAS G2	f	f	f	f	t	t	f
103092	AK SOPMOD R	f	f	f	f	t	t	f
103068	AK-47 F.C Flame	f	f	f	f	t	t	f
103158	AUG A3 W.O.E	f	f	f	f	t	f	f
103126	AK SOPMOD CG (Period)	f	f	f	f	t	t	f
103084	M4 SR-16 Lv3 EV	f	f	f	f	t	t	f
103033	AK SOPMOD + 20%	f	f	f	f	t	t	f
103102	HK-417	t	t	t	f	t	t	f
103155	AUG A3 Graffiti	f	f	f	f	t	f	f
103017	AK-47 Sl.	f	f	f	f	t	t	f
103086	AK-47 Goddess	f	f	f	f	t	t	f
103027	G36C EV.	f	f	f	f	t	t	f
103087	Famas G2 Sl	f	f	f	f	t	t	f
103034	G36C Sl. +20%	f	f	f	f	t	t	f
103064	FAMAS G2 Commando G	f	f	f	f	t	t	f
103144	AUG A3 R	f	f	f	f	t	f	f
103074	AK SOPMOD EV	f	f	f	f	t	t	f
103098	M4A1 GRS	f	f	f	f	t	t	f
103279	AUG A3 Alien	f	f	f	f	t	f	f
103100	Famas G2 GRS	f	f	f	f	t	t	f
103099	AK SOPMOD GRS	f	f	f	f	t	t	f
103128	AUG A3 Azerbaijan	f	f	f	f	t	f	f
103013	G36C Ext.	f	f	f	f	t	t	f
103022	M4A1 Wh.	f	f	f	f	t	t	f
103217	AUG A3 Dark Days	f	f	f	f	t	f	f
103073	SG 550 S EV	f	f	f	f	t	t	f
103078	AK-47 Ext. EV	f	f	f	f	t	t	f
103019	SG 550 Sl.	f	f	f	f	t	t	f
103024	M4A1 G.+	f	f	f	f	t	t	f
103026	SG 550 Mb.+10%	f	f	f	f	t	t	f
103083	M4 SR-16 Lv2 EV	f	f	f	f	t	t	f
103040	AUG A3 D	f	f	f	f	t	f	f
103240	AUG A3 DFN	f	f	f	f	t	f	f
103142	AUG A3 1st Anniversary	f	f	f	f	t	f	f
103225	AK SOPMOD Medical	f	f	f	f	t	t	f
103160	AUG A3 Dimension	f	f	f	f	t	f	f
103200	AUG A3 Bolivia	f	f	f	f	t	f	f
103001	SG 550 Ext.	f	f	f	f	t	t	f
103107	AUG A3 Black	f	f	f	f	t	f	f
103202	AUG A3 Columbia	f	f	f	f	t	f	f
103005	F2000 Ext.	f	f	f	f	t	t	f
103252	AK SOPMOD Sakura	f	f	f	f	t	t	f
103173	AUG A3 Cangaceiro	f	f	f	f	t	f	f
103214	AUG A3 Devotion	f	f	f	f	t	f	f
103063	AUG A3 E-Sport	f	f	f	f	t	f	f
103065	AUG A3 Blue	f	f	f	f	t	f	f
103204	AUG A3 Argentina	f	f	f	f	t	f	f
103227	AUG A3 Cobra	f	f	f	f	t	f	f
103009	AK-47 G.	f	f	f	f	t	t	f
103029	G36C Sl.	f	f	f	f	t	t	f
103207	AUG A3 Snake	f	f	f	f	t	f	f
103231	AUG A3 Steam	f	f	f	f	t	f	f
103187	AUG A3 PBNC6	f	f	f	f	t	f	f
103222	AUG A3 VeraCruz	f	f	f	f	t	f	f
103208	M4A1 GRS EV	f	f	f	f	t	t	f
103192	AUG A3 Rose	f	f	f	f	t	f	f
103239	M14 EBR G.	f	f	f	f	t	t	f
103226	SC-2010 Medical	f	f	f	f	t	t	f
103251	AUG A3 Sakura	f	f	f	f	t	f	f
103241	AUG A3 X-Mas 2015	f	f	f	f	t	f	f
103184	AUG A3 Newborn 2015	f	f	f	f	t	f	f
103211	AUG A3 Jordan	f	f	f	f	t	f	f
103213	AUG A3 UAE	f	f	f	f	t	f	f
103203	AUG A3 Venezuela	f	f	f	f	t	f	f
103206	AUG A3 Peru	f	f	f	f	t	f	f
103236	K2C	f	f	f	f	t	t	f
103191	SC-2010 Rose	f	f	f	f	t	t	f
103221	AK Sopmod G	f	f	f	f	t	t	f
103209	Vz.52 BlackPearl	f	f	f	f	t	t	f
103186	AUG A3 Super Star	f	f	f	f	t	f	f
103249	AUG A3 Silence	f	f	f	f	t	f	f
103237	K2C G.	f	f	f	f	t	t	f
103194	AUG A3 Independence	f	f	f	f	t	f	f
103188	AUG A3 Ongame	f	f	f	f	t	f	f
103193	AUG A3 LionFlame	f	f	f	f	t	f	f
103242	SC-2010 X-Mas 2015	f	f	f	f	t	t	f
103199	AUG A3 Mexico	f	f	f	f	t	f	f
103219	AUG A3 PBIC 2015	f	f	f	f	t	f	f
103189	AUG A3 Redemption	f	f	f	f	t	f	f
103254	Watergun 2016	t	t	t	f	t	t	f
103223	M14 EBR	f	f	f	f	t	t	f
103196	AUG A3 PBST	f	f	f	f	t	f	f
103218	SCAR-L F.C PBNC2015	f	f	f	f	t	t	f
103238	AUG A3 Spy Deluxe	f	f	f	f	t	f	f
103229	G36C Camo Soldier	f	f	f	f	t	t	f
103216	AUG A3 Mech	f	f	f	f	t	f	f
103182	TAR-21 Sheep	f	f	f	f	t	t	f
103183	AUG A3 GRS2	f	f	f	f	t	f	f
103234	AUG A3 LATIN5	f	f	f	f	t	f	f
103235	AUG A3 Obsidian	f	f	f	f	t	f	f
104013	Kriss S.V	f	f	t	f	t	t	f
104005	Kriss S.V Cupid	f	f	t	f	t	t	f
104001	MP5K Ext.	t	t	t	f	t	t	f
104002	Spectre Ext.	t	t	t	f	t	t	f
104008	UMP45 Ext.	t	t	t	f	t	t	f
104022	MP7 Sl.	t	t	t	f	t	t	f
104014	MP5K Sl.	t	t	t	f	t	t	f
104004	MP7 Ext.	t	t	t	f	t	t	f
104203	OA-93 PBST	f	f	t	f	t	t	f
104031	Kriss S.V D	f	f	t	f	t	t	f
104161	MP9 Ext G.	t	t	t	f	t	t	f
104130	Kriss S.V GSL2014	f	f	t	f	t	t	f
104024	MP5K G D	t	t	t	f	t	t	f
104063	MP5K G. EV	t	t	t	f	t	t	f
104007	MP5K G.	t	t	t	f	t	t	f
104056	MP7	t	t	t	f	t	t	f
104050	Kriss S.V E-Sport	f	f	t	f	t	t	f
104115	Kriss S.V Sakura	f	f	t	f	t	t	f
104153	Kriss S V Red Dawn	f	f	t	f	t	t	f
104185	Kriss S.V Ongame	f	f	t	f	t	t	f
104151	Kriss S.V PC Cafe	f	f	t	f	t	t	f
104183	KrissSuperV PBNC6	t	t	t	f	t	t	f
104041	MP5K Sl. D	t	t	t	f	t	t	f
104214	OA-93 Prime	f	f	t	f	t	t	f
104059	MP7 SE2	t	t	t	f	t	t	f
104071	M4 CQB-R Lv2 EV	t	t	t	f	t	t	f
104209	Kriss S.V Mech	f	f	t	f	t	t	f
104170	Kriss S.V Couple Breaker	f	f	t	f	t	t	f
104039	Kriss S.V Black	f	f	t	f	t	t	f
104108	Kriss S V Silence	f	f	t	f	t	t	f
104107	MP9 Ext	t	t	t	f	t	t	f
104188	Kriss S.V Redemption	f	f	t	f	t	t	f
104142	Kriss S.V Champion	f	f	t	f	t	t	f
104139	Kriss S.V Brazuca	f	f	t	f	t	t	f
104223	Kriss S.V Basketball	f	f	t	f	t	t	f
104221	Kriss S.V Sheep	f	f	t	f	t	t	f
104157	Kriss S.V Toy	f	f	t	f	t	t	f
104196	Kriss S.V Tiger	f	f	t	f	t	t	f
104216	Kriss S.V PBIC 2015	f	f	t	f	t	t	f
104090	Kriss S.V Black	f	f	t	f	t	t	f
104159	OA-93 D	f	f	t	f	t	t	f
104136	OA-93 G.	f	f	t	f	t	t	f
104198	OA-93 Independence	f	f	t	f	t	t	f
104134	OA-93	f	f	t	f	t	t	f
104201	Kriss S.V Flame	f	f	t	f	t	t	f
104205	Kriss S.V Devotion	f	f	t	f	t	t	f
104172	Kriss S.V CNY 2015	f	f	t	f	t	t	f
104155	Kriss S.V G E-Sport	f	f	t	f	t	t	f
104193	EVO 3	t	t	t	f	t	t	f
104065	Kriss S.V EV	f	f	t	f	t	t	f
104144	Kriss S.V W.O.E	f	f	t	f	t	t	f
104045	MP7 Ext. D	t	t	t	f	t	t	f
104081	MP7 GRS	t	t	t	f	t	t	f
104047	Kriss S.V Batik D	f	f	t	f	t	t	f
104083	Kriss S.V GRS	f	f	t	f	t	t	f
104087	Kriss S.V Galaxy	f	f	t	f	t	t	f
104035	M4 CQB-R Lv2	t	t	t	f	t	t	f
104070	M4 CQB-R Lv1 EV	t	t	t	f	t	t	f
104026	Kriss S.V G.	f	f	t	f	t	t	f
104052	Kriss S.V Batik	f	f	t	f	t	t	f
104079	Kriss S.V PBTN	f	f	t	f	t	t	f
104066	MP7 Ext. EV	t	t	t	f	t	t	f
104054	KrissSuperV Vector	t	t	t	f	t	t	f
104072	M4 CQB-R Lv3 EV	t	t	t	f	t	t	f
104105	MP7 GRS	t	t	t	f	t	t	f
104067	MP5K Sl. EV	t	t	t	f	t	t	f
104034	M4 CQB-R Lv1	t	t	t	f	t	t	f
104126	Kriss S.V Inferno	f	f	t	f	t	t	f
104180	OA-93 Super Star	f	f	t	f	t	t	f
104175	Kriss S.V GRS2	f	f	t	f	t	t	f
104149	Kriss S.V Midnight	f	f	t	f	t	t	f
104207	Kriss S.V PBTC2015	f	f	t	f	t	t	f
104211	Kriss S.V Mech	f	f	t	f	t	t	f
104021	K-1 Sl.	f	f	f	f	f	f	f
104191	Kriss S.V Summer	f	f	t	f	t	t	f
104163	P90 Ext Latin4	f	f	f	f	t	t	f
104162	PP-19 Bizon G.	t	t	t	f	t	t	f
104190	P90 Ext Redemption	f	f	f	f	t	t	f
104227	P90 Ext Basketball	f	f	f	f	t	t	f
104230	P90 Ext Medical	f	f	f	f	t	t	f
104174	P90 M.C. Sheep	f	f	f	f	t	t	f
104219	P90 M.C. G.	f	f	f	f	t	t	f
104025	Spectre W D.	t	t	t	f	t	t	f
104029	P90 Ext. D	f	f	f	f	t	t	f
104218	P90 Ext PBIC 2015	f	f	f	f	t	t	f
104085	P90 Newborn	f	f	f	f	t	t	f
104103	Kriss S V PBIC2013	f	f	t	f	t	t	f
104148	P90 M.C NonLogo LATIN3	f	f	f	f	t	t	f
104177	P90 Newborn 2015	f	f	f	f	t	t	f
104098	Spectre Reload	t	t	t	f	t	t	f
104020	Spectre Sl.	t	t	t	f	t	t	f
104225	OA-93 Basketball	f	f	t	f	t	t	f
104057	Spectre	t	t	t	f	t	t	f
104231	MP9 D	t	t	t	f	t	t	f
104092	UMP45 Black	t	t	t	f	t	t	f
104129	P90 Ext Desert	f	f	f	f	t	t	f
104078	P90 PBTN	f	f	f	f	t	t	f
104200	P90 M.C. Brazil	f	f	f	f	t	t	f
104128	P90 Inferno	f	f	f	f	t	t	f
104096	AKS74U Reload	t	t	t	f	t	t	f
104210	P90 Ext Mech	f	f	f	f	t	t	f
104146	P90 Ext PBIC2014	f	f	f	f	t	t	f
104089	P90 Galaxy	f	f	f	f	t	t	f
104086	P90 M.C PBNC	f	f	f	f	t	t	f
104125	P90 Newborn	f	f	f	f	t	t	f
104182	P90 Ext. Super Star	f	f	f	f	t	t	f
104077	P90 W (PBSC)	f	f	f	f	t	t	f
104113	P90 M.C. LATIN3	f	f	f	f	t	t	f
104032	P90 M.C. D	f	f	f	f	t	t	f
104064	P90 M.C. S. EV	f	f	f	f	t	t	f
104082	P90 M.C. GRS	f	f	f	f	t	t	f
104042	Spectre Sl. D	t	t	t	f	t	t	f
104017	P90 Ext. Cupid	f	f	f	f	t	t	f
104027	P90 M.C. S	f	f	f	f	t	t	f
104074	Spectre Sl. EV	t	t	t	f	t	t	f
104075	P90 G	f	f	f	f	t	t	f
104106	PP-19 Bizon	t	t	t	f	t	t	f
104114	P90 BR Camo	f	f	f	f	t	t	f
104112	P90 MC Bloody	f	f	f	f	t	t	f
104253	Kriss S.V CNY 2016	f	f	t	f	t	t	f
104251	OA-93 X-Mas 2015 	f	f	t	f	t	t	f
104141	P90 Ext 5th Anniversary	f	f	f	f	t	t	f
104009	Spectre W.	t	t	t	f	t	t	f
104247	OA-93 DFN	f	f	t	f	t	t	f
104242	Kriss S.V Obsidian	f	f	t	f	t	t	f
104232	OA-93 Cobra	f	f	t	f	t	t	f
104245	Kriss S.V DFN	f	f	t	f	t	t	f
104010	P90 M.C.	f	f	f	f	t	t	f
104235	Kriss S.V Steam	f	f	t	f	t	t	f
104249	Kriss S.V X-Mas 2015	f	f	t	f	t	t	f
104239	P90 Ext Halloween	f	f	f	f	t	t	f
104016	Spectre Wh.	t	t	t	f	t	t	f
104011	P90 Ext.	f	f	f	f	t	t	f
104297	P90 Ext. Alien	f	f	f	f	t	t	f
104234	P90 M.C Camo Soldier	f	f	f	f	t	t	f
104244	P90 M.C Spy Deluxe	f	f	f	f	t	t	f
105001	Dragunov	t	t	t	f	t	t	f
105105	Cheytac M200 Redemption	f	f	f	f	t	t	f
105078	VSK94 Elite	t	t	t	f	t	t	f
105118	Cheytac M200 Dark Days	f	f	f	f	t	t	f
214017	Scorpion Vz.61	t	t	t	f	t	t	f
202054	GL-06 CNY 2015	t	t	t	f	t	t	f
105064	L115A1 LATIN3	t	t	t	f	t	t	f
105116	SVU PBTC2015	t	t	t	f	t	t	f
105103	Cheytac M200 PBNC6	f	f	f	f	t	t	f
105089	L115A1 PC Café	t	t	t	f	t	t	f
105144	Cheytac M200 Silence	f	f	f	f	t	t	f
105123	Tactilite T2	f	f	f	f	t	t	f
105088	L115A1 NonLogo LATIN3	t	t	t	f	t	t	f
105141	Cheytac M200 Arena Normal	f	f	f	f	t	t	f
105095	DSR-1 G.	t	t	t	f	t	t	f
105127	L115A1 Cobra	t	t	t	f	t	t	f
105060	Rangemaster .338 Reload	t	t	t	f	t	t	f
105056	L115A1 Black	t	t	t	f	t	t	f
105065	L115A1 BR Camo	t	t	t	f	t	t	f
105107	Dragunov Rose	t	t	t	f	t	t	f
105100	Cheytac M200 GRS2	f	f	f	f	t	t	f
105112	Cheytac M200 4game	f	f	f	f	t	t	f
105134	Cheytac M200 LATIN5	f	f	f	f	t	t	f
105094	SVU G.	t	t	t	f	t	t	f
105140	Cheytac M200 CNY 2016	f	f	f	f	t	t	f
105109	L115A1 Tiger	t	t	t	f	t	t	f
105126	Cheytac M200 Medical	f	f	f	f	t	t	f
105108	Cheytac M200 LionFlame	f	f	f	f	t	t	f
105117	L115A1 Mech	t	t	t	f	t	t	f
105120	Cheytac M200 PBIC 2015	f	f	f	f	t	t	f
105080	Cheytac M200 Desert	f	f	f	f	t	t	f
105110	Cheytac M200 Brazil	f	f	f	f	t	t	f
105137	Cheytac M200 DFN	f	f	f	f	t	t	f
105130	Cheytac M200 Steam	f	f	f	f	t	t	f
105091	Cheytac M200 G E-Sport	f	f	f	f	t	t	f
105142	Cheytac M200 Arena Deluxe	f	f	f	f	t	t	f
105005	L115A1	t	t	t	f	t	t	f
105017	L115A1 D	t	t	t	f	t	t	f
105016	PSG1 S. D.	t	t	t	f	t	t	f
105033	L115A1 E-Sport	t	t	t	f	t	t	f
105085	Dragunov W.O.E	t	t	t	f	t	t	f
105053	L115A1 PBNC	t	t	t	f	t	t	f
105018	M4 SPR Lv1	t	t	t	f	t	t	f
105044	M4 SPR Lv1 EV	t	t	t	f	t	t	f
105111	Cheytac M200 PBST	f	f	f	f	t	t	f
105015	L115A1 G.	t	t	t	f	t	t	f
105090	Cheytac M200 Merdeka	f	f	f	f	t	t	f
105039	Dragunov G. EV	t	t	t	f	t	t	f
105104	Cheytac M200 Ongame	f	f	f	f	t	t	f
105099	Cheytac M200  Couple Breaker	f	f	f	f	t	t	f
105138	Cheytac M200 X-Mas 2015 	f	f	f	f	t	t	f
105004	SSG-69 S.	t	t	t	f	t	t	f
105010	Dragunov Sl.	t	t	t	f	t	t	f
105063	Cheytac M200 Turkey	f	f	f	f	t	t	f
105076	Dragunov Elite	t	t	t	f	t	t	f
105031	Winchester M70	t	t	t	f	t	t	f
105135	Cheytac M200 Obsidian	f	f	f	f	t	t	f
105022	Rangemaster 7.62	t	t	t	f	t	t	f
105038	PSG1 S. EV	t	t	t	f	t	t	f
105045	M4 SPR Lv2 EV	t	t	t	f	t	t	f
105019	M4 SPR Lv2	t	t	t	f	t	t	f
105122	Cheytac M200 VeraCruz	f	f	f	f	t	t	f
105092	L115A1 Toy	t	t	t	f	t	t	f
105057	Cheytac M200 Bloody	f	f	f	f	t	t	f
105055	Cheytac M200 Galaxy	f	f	f	f	t	t	f
105093	VSK94 G.	t	t	t	f	t	t	f
105042	PSG1 Sl. EV	t	t	t	f	t	t	f
105115	Cheytac M200 PBTC2015	f	f	f	f	t	t	f
105096	Cheytac M200 Latin4	f	f	f	f	t	t	f
105023	Rangemaster 7.62 STBY	t	t	t	f	t	t	f
105050	L115A1 PBTN	t	t	t	f	t	t	f
105024	PSG1 G	t	t	t	f	t	t	f
105052	Cheytac M200 GRS	f	f	f	f	t	t	f
105026	L115A1 Black	t	t	t	f	t	t	f
105036	L115A1 SE	t	t	t	f	t	t	f
105003	SSG-69	t	t	t	f	t	t	f
105002	PSG1	t	t	t	f	t	t	f
105007	PSG1 S.	t	t	t	f	t	t	f
105084	Cheytac M200 Champion	f	f	f	f	t	t	f
105029	VSK94	t	t	t	f	t	t	f
105011	Dragunov CS.	t	t	t	f	t	t	f
105020	M4 SPR Lv3	t	t	t	f	t	t	f
105043	SSG-69 Sl. EV	t	t	t	f	t	t	f
105014	Dragunov G D.	t	t	t	f	t	t	f
105047	Dragunov Flame	t	t	t	f	t	t	f
105071	Cheytac M200 1st Anniversary	f	f	f	f	t	t	f
105027	SSG-69 Sl. D	t	t	t	f	t	t	f
105028	Dragunov D	t	t	t	f	t	t	f
105008	SSG-69 Sl.	t	t	t	f	t	t	f
105009	PSG1 Sl.	t	t	t	f	t	t	f
105012	Dragunov CG.	t	t	t	f	t	t	f
105032	M82A1	t	t	t	f	t	t	f
105048	VSK94 (Count)	t	t	t	f	t	t	f
105041	L115A1 EV	t	t	t	f	t	t	f
105098	DSR-1 D	t	t	t	f	t	t	f
105121	Cheytac M200 G.	f	f	f	f	t	t	f
105058	Cheytac M200 GRS EV	f	f	f	f	t	t	f
105143	Cheytac M200 VeraCruz 2016	f	f	f	f	t	t	f
105034	DSR-1	t	t	t	f	t	t	f
105054	SVU S	t	t	t	f	t	t	f
105086	Cheytac M200 W.O.E	f	f	f	f	t	t	f
105097	Cheytac M200 Cangaceiro	f	f	f	f	t	t	f
105035	SVU	t	t	t	f	t	t	f
105148	Cheytac M200 Sakura	f	f	f	f	t	t	f
105147	Cheytac M200 Cupid	f	f	f	f	t	t	f
105146	PGM Hecate2 Gold	t	t	t	f	t	t	f
105173	Cheytac M200 Alien	f	f	f	f	t	t	f
528004	Lotus medical kit	t	t	t	t	t	t	f
105145	PGM Hecate2	t	t	t	f	t	t	f
528001	Medical Kit	t	t	t	t	t	t	f
105068	XM2010	t	t	t	f	t	t	f
105119	XM-2010 Prime	t	t	t	f	t	t	f
106002	C.J.Kang Shotgun	t	t	t	f	t	t	f
106004	870MCS W.	t	t	t	f	t	t	f
106008	870MCS Sl.	t	t	t	f	t	t	f
106014	870MCS Sl.	t	t	t	f	t	t	f
106023	870MCS W. EV	t	t	t	f	t	t	f
106029	SPAS-15 PBSC2013	t	t	t	f	t	t	f
106009	SPAS-15 Sl. +	t	t	t	f	t	t	f
106030	M1887 Bloody	t	t	t	f	t	t	f
106063	M1887 Arena Normal	t	t	t	f	t	t	f
106017	M1887 D	t	t	t	f	t	t	f
106011	870MCS W D	t	t	t	f	t	t	f
106037	M1887 Brazuca	t	t	t	f	t	t	f
106064	M1887 Arena Deluxe	t	t	t	f	t	t	f
106021	M1887 SL	t	t	t	f	t	t	f
106047	Cerberus Shotgun	t	t	t	f	t	t	f
106065	M1887 Cupid	t	t	t	f	t	t	f
106035	M1887 Desert	t	t	t	f	t	t	f
106038	M1887 PBIC2014	t	t	t	f	t	t	f
106034	M1887 R	t	t	t	f	t	t	f
106016	SPAS-15 Sl. D	t	t	t	f	t	t	f
106019	Jackhammer	t	t	t	f	t	t	f
106010	M1887 W.	t	t	t	f	t	t	f
106018	SPAS-15 MSC	t	t	t	f	t	t	f
106027	M1887 PBNC	t	t	t	f	t	t	f
106036	Kel-Tec KSG 15 GSL2014	t	t	t	f	t	t	f
106012	SPAS-15 D	t	t	t	f	t	t	f
106020	Kel-Tec KSG	t	t	t	f	t	t	f
106003	SPAS-15	t	t	t	f	t	t	f
106005	M1887	t	t	t	f	t	t	f
106006	SPAS-15 Sl.	t	t	t	f	t	t	f
106049	M1887 Super Star	t	t	t	f	t	t	f
106062	M1887 Obsidian	t	t	t	f	t	t	f
106056	M1887 Mech	t	t	t	f	t	t	f
106050	SPAS-15 PBNC6	t	t	t	f	t	t	f
106061	M1887 Steam	t	t	t	f	t	t	f
106057	SPAS-15 MSC Prime	t	t	t	f	t	t	f
106048	UTS-15 G.	t	t	t	f	t	t	f
106046	UTS-15 D	t	t	t	f	t	t	f
106051	Water Gun	t	t	t	f	t	t	f
106054	SPAS-15 Devotion	t	t	t	f	t	t	f
106059	M1887 G.	t	t	t	f	t	t	f
106039	UTS-15	t	t	t	f	t	t	f
106040	SPAS-15 PBSC	t	t	t	f	t	t	f
118004	Dual Uzi	t	t	t	f	t	t	f
118013	Dual Mini Uzi G	t	t	t	f	t	t	f
118006	Dual Micro Uzi	t	t	t	f	t	t	f
118009	Dual Micro Uzi Silencer	t	t	t	f	t	t	f
118005	Dual Mini Uzi	t	t	t	f	t	t	f
106044	Remington ETA G.	t	t	t	f	t	t	f
106041	M1887 LionHeart	t	t	t	f	t	t	f
110009	MK.46	t	t	t	f	t	t	f
110001	MK.46 Ext.	t	t	t	f	t	t	f
110002	MK.46 Sl.	t	t	t	f	t	t	f
110013	Ultimax 100 Madness	t	t	t	f	t	t	f
110006	RPD	t	t	t	f	t	t	f
110007	RPD Sl	t	t	t	f	t	t	f
202007	C. Python	f	f	f	f	t	t	f
110008	RPD EV	t	t	t	f	t	t	f
110010	L86 LSW XMAS	t	t	t	f	t	t	f
110011	Ultimax 100	t	t	t	f	t	t	f
110012	Ultimax 100 G.	t	t	t	f	t	t	f
110003	RPD	t	t	t	f	t	t	f
110004	L86 LSW	t	t	t	f	t	t	f
202005	D-Eagle S.	f	f	f	f	t	t	f
202012	C. Python D	f	f	f	f	t	t	f
202010	C. Python G.+	f	f	f	f	t	t	f
202018	C. Python G D	f	f	f	f	t	t	f
202022	Colt 45	f	f	f	f	t	t	f
202040	C.Python Desert	f	f	f	f	t	t	f
202049	C.Python Brazuca	f	f	f	f	t	t	f
202020	C. Python(Period)	f	f	f	f	t	t	f
202067	C.Python Devotion	f	f	f	f	t	t	f
202082	C.Python Sakura	f	f	f	f	t	t	f
202060	C. Python Brazil	f	f	f	f	t	t	f
202052	C. Python Toy	f	f	f	f	t	t	f
202058	C. Python Summer	f	f	f	f	t	t	f
202057	D-Eagle Ongame	f	f	f	f	t	t	f
202056	C. Python PBNC6	f	f	f	f	t	t	f
202076	C.Python LATIN5	f	f	f	f	t	t	f
202017	C. Python G	f	f	f	f	t	t	f
202061	Glock 18 PBST	f	f	f	f	t	t	f
202036	Desert Eagle Reload	f	f	f	f	t	t	f
202016	R.B 454 SS8M+S	f	f	f	f	t	t	f
202069	Kriss Vector SDP Dark Days	f	f	t	f	t	t	f
202071	Glock 18 G.	f	f	f	f	t	t	f
202027	MK.23 Sl.	f	f	f	f	t	t	f
202073	R.B 454 SS8M+S Cobra	f	f	f	f	t	t	f
202064	Desert Eagle Snake	f	f	f	f	t	t	f
202030	Desert Eagle EV	f	f	f	f	t	t	f
202028	M79	f	f	f	f	t	t	t
202015	R.B 454 SS8M	f	f	f	f	t	t	f
202035	MK.23 Reload	f	f	f	f	t	t	f
202034	R.B 454 SS8M+S PBSC2013	f	f	f	f	t	t	f
202014	R.B 454 SS5M	f	f	f	f	t	t	f
202026	HK 69	t	t	t	f	t	t	t
202047	Glock 18 BR Camo 2014	f	f	f	f	t	t	f
202013	R.B 454 SS2M	f	f	f	f	t	t	f
202019	MK.23 Ext. D	f	f	f	f	t	t	f
202021	Glock 18 D	f	f	f	f	t	t	f
202024	Kriss Vector SDP	f	f	t	f	t	t	f
202091	MK.23 Alien	f	f	f	f	t	t	f
202039	Glock 18 Azerbaijan	f	f	f	f	t	t	f
202002	MK.23 Ext.	f	f	f	f	t	t	f
202011	Glock 18	f	f	f	f	t	t	f
214005	Dual Handgun D	f	f	f	f	t	t	f
202037	Glock 18 Turkey	f	f	f	f	t	t	f
214008	Dual Handgun EV	f	f	f	f	t	t	f
214010	Dual D-Eagle G (Period)	f	f	f	f	t	t	f
214015	Dual D-Eagle BR Camo 2014	f	f	f	f	t	t	f
214016	Dual D-Eagle G E-Sport	f	f	f	f	t	t	f
202003	K-5	f	f	f	f	f	f	f
214007	Hk45 Dual	f	f	f	f	t	t	f
214012	HK45 Pumpkin Dual	f	f	f	f	t	t	f
214001	Dual Handgun	f	f	f	f	t	t	f
214011	Dual D-Eagle GRS	f	f	f	f	t	t	f
202029	GL-06	t	t	t	f	t	t	t
301103	Bamboo Spear	f	f	f	t	t	f	f
301101	Fang Blade Devotion	f	f	f	f	t	f	f
301051	Fang Blade GSL2014	f	f	f	f	t	f	f
301149	Fang Blade Alien	f	f	f	f	t	f	f
301096	Combat Machete 4game Special	f	f	f	f	t	f	f
301114	Ballistitc Knife Spy Deluxe	f	f	f	t	t	f	f
301066	Death Scythe	f	f	f	t	t	f	f
301106	Combat Machete VeraCruz	f	f	f	f	t	f	f
301064	Badminton Racket	f	f	f	t	t	f	f
214018	Scorpion Vz.61 G.	t	t	t	f	t	t	f
213002	P99&HAK Sl.	f	f	f	f	t	t	f
213004	P99&HAK Sl. D	f	f	f	f	t	t	f
213003	P99&HAK D	f	f	f	f	t	t	f
213001	P99&HAK	f	f	f	f	t	t	f
301018	Ballistic Knife	f	f	f	t	t	f	f
301024	Candy Cane	f	f	f	t	t	f	f
301041	Arabian Sword	f	f	f	f	t	f	f
301093	Combat Machete Brazil	f	f	f	f	t	f	f
301052	Fang Blade Brazuca	f	f	f	f	t	f	f
301073	Chinese Cleaver CNY 2015	f	f	f	t	t	f	f
301043	Combat Machete G	f	f	f	f	t	f	f
301119	Combat Machete DEFINITE	f	f	f	f	t	f	f
301122	Butterfly Knife	f	f	f	t	t	f	f
301049	Arabian Sword2	f	f	f	t	t	f	f
301084	Combat Machete Rose	f	f	f	f	t	f	f
301082	Arabian Sword Midnight	f	f	f	t	t	f	f
301047	Keris XMAS	f	f	f	t	t	f	f
301023	Keris SE	f	f	f	t	t	f	f
301069	Ice Fork	f	f	f	t	t	f	f
301080	Royal Spetsnaz	f	f	f	t	t	f	f
301108	FangBlade Cobra	f	f	f	f	t	f	f
301147	Karambit	f	f	f	t	t	f	f
301127	FangBlade Sakura	f	f	f	f	t	f	f
301120	Monkey Hammer	f	f	f	t	t	f	f
301065	Keris G E-Sport	f	f	f	t	t	f	f
301123	FangBlade Arena Normal	f	f	f	f	t	f	f
301050	FangBlade Desert	f	f	f	f	t	f	f
301025	Field Shovel	f	f	f	t	t	f	f
301007	Mini Axe	f	f	f	t	t	f	f
301067	Fang Blade Latin4	f	f	f	f	t	f	f
301113	FangBlade LATIN5	f	f	f	f	t	f	f
301077	Fang Blade Newborn 2015	f	f	f	f	t	f	f
301071	Sheep hammer	f	f	f	t	t	f	f
301046	Kukrii Turkey	f	f	f	f	t	f	f
301079	Fang Blade Ongame	f	f	f	f	t	f	f
301094	Fang Blade PBST	f	f	f	f	t	f	f
301098	Hair Dryer	f	f	f	t	t	f	f
301124	FangBlade Special Arena	f	f	f	f	t	f	f
315010	BoneKnife Camo Soldier	f	f	f	t	t	f	f
315009	BoneKnife Devotion	f	f	f	t	t	f	f
315005	BoneKnife GRS	f	f	f	t	t	f	f
301004	Amok Kukri	f	f	f	f	t	f	f
301009	M-7 G.	f	f	f	f	t	f	f
301012	Mini Axe D	f	f	f	t	t	f	f
301021	Keris	f	f	f	t	t	f	f
315008	Kunai	f	f	f	t	t	f	f
323009	GarenaKnuckle	f	f	f	t	t	f	f
508002	FlashBang	t	t	t	t	t	t	f
407004	K-413 Dual	f	f	f	t	t	f	f
407002	C-5	f	f	f	t	t	f	f
407005	ChocolateGrenade	t	t	t	t	t	t	f
407008	Ketupat Grenade	t	t	t	t	t	t	f
528007	Easter kit	t	t	t	t	t	t	f
407007	K-413 G	f	f	f	t	t	f	f
528003	Chocolate Kit	t	t	t	t	t	t	f
528012	Medical Kit PBNC2015	t	t	t	t	t	t	f
407014	K-479	f	f	f	t	t	f	f
528009	Date palm medical kit	t	t	t	t	t	t	f
528005	OYAM MEDICAL KIT	t	t	t	t	t	t	f
407006	C-5 EV	f	f	f	t	t	f	f
407009	Lollipop Grenade	t	t	t	t	t	t	f
407018	M-14 Mine D	t	t	t	t	t	t	f
407010	Lantern Bomb	t	t	t	t	t	t	f
407003	C-5 D	f	f	f	t	t	f	f
323001	Bare Fists	f	f	f	t	t	f	f
407013	M-14 Mine	t	t	t	t	t	t	f
407012	Decoy Bomb	t	t	t	t	t	t	f
407015	Easter Day Egg	t	t	t	t	t	t	f
407024	K-413 Dual	f	f	f	t	t	f	f
407044	C-5 CNY 2015	f	f	f	t	t	f	f
528010	Medical Kit PBNC6	t	t	t	t	t	t	f
601007	D-fox	f	f	f	f	t	f	f
528008	Medical Kit Lotus 2014	t	t	t	t	t	t	f
407023	M18A1 Claymore	t	t	t	t	t	t	f
601015	Viper Red Point Boost	t	t	t	f	t	t	f
601016	Reinforced Red Bulls	t	t	t	f	t	t	f
601018	Reinforced Tarantula	t	t	t	f	t	t	f
601020	Reinforced D-fox	t	t	t	f	t	t	f
601028	Reinforced Viper Red Combo	t	t	t	f	t	t	f
508001	Smoke	f	f	f	f	f	f	f
601003	Tarantula	f	f	f	f	t	f	f
407050	Water Bomb	t	t	t	t	t	t	t
528011	Pigeon Medical Kit	t	t	t	t	t	t	f
601001	Red bulls	f	f	f	f	f	f	f
323004	Silver Knuckles	f	f	f	t	t	f	f
323007	Ballock Knuckle	f	f	f	t	t	f	f
407016	Soccerball Grenade	t	t	t	t	t	t	t
407045	PB Chocolate	t	t	t	t	t	t	f
407049	Snowman Grenade	t	t	t	t	t	t	t
601068	Viper Red Kopasus	t	t	t	f	t	t	f
602004	Keen Eyes	f	f	f	f	t	f	f
602008	Leopard	f	f	f	f	t	f	f
602009	Hide	f	f	f	f	t	f	f
602011	Chou	f	f	f	f	t	f	f
602019	Reinforced Keen Eyes	t	t	t	f	t	t	f
602021	Reinforced Leopard	t	t	t	f	t	t	f
602023	Reinforced Hide	t	t	t	f	t	t	f
602027	Reinforced Combo Leopard	t	t	t	f	t	t	f
602029	Reinforced Hide Combo	t	t	t	f	t	t	f
602034	Hide kopassus	t	t	t	f	t	t	f
602036	Worldcup Hide	t	t	t	f	t	t	f
602039	Hide Recon	t	t	t	f	t	t	f
602063	Keeneyes Madness	t	t	t	f	t	t	f
602064	Hide Madness	t	t	t	f	t	t	f
602067	Hide Strike	t	t	t	f	t	t	f
800022	Black Mask  	t	t	t	f	t	t	f
800027	Jester Bw Mask  	t	t	t	f	t	t	f
800132	Kazahstan Mask  	t	t	t	f	t	t	f
800139	Latin Bahamas  	t	t	t	f	t	t	f
800191	Trojan Mask  	t	t	t	f	t	t	f
800380	Phantom Mask  	t	t	t	f	t	t	f
800019	Death Mask  	t	t	t	f	t	t	f
800032	Pumpkin Mask  	t	t	t	f	t	t	f
800033	Red Cross Mask  	t	t	t	f	t	t	f
800113	Pierrot Mask  	t	t	t	f	t	t	f
800130	Ukraine Mask  	t	t	t	f	t	t	f
800131	Belorus Mask  	t	t	t	f	t	t	f
800140	Latin Bolivia  	t	t	t	f	t	t	f
800141	Latin Cayman  	t	t	t	f	t	t	f
800143	Latin Colombia  	t	t	t	f	t	t	f
800145	Latin Honduras  	t	t	t	f	t	t	f
800146	Latin Jamaica  	t	t	t	f	t	t	f
800147	Latin Mexico  	t	t	t	f	t	t	f
800148	Latin Nicaragua  	t	t	t	f	t	t	f
800149	Latin Panama  	t	t	t	f	t	t	f
800150	Latin Paraguay  	t	t	t	f	t	t	f
800152	Latin Ecuador  	t	t	t	f	t	t	f
800153	Latin FR Guyana  	t	t	t	f	t	t	f
800155	Latin Guyana  	t	t	t	f	t	t	f
800156	Latin Haiti  	t	t	t	f	t	t	f
800157	Latin Peru  	t	t	t	f	t	t	f
800161	Latin Uruguay  	t	t	t	f	t	t	f
800162	Latin Venezuela  	t	t	t	f	t	t	f
800163	Latin Argentina  	t	t	t	f	t	t	f
800169	PBTN Mask  	t	t	t	f	t	t	f
800198	IC'12 Mask  	t	t	t	f	t	t	f
800207	PBSC Mask  	t	t	t	f	t	t	f
800216	PBIC2013 MASK  	t	t	t	f	t	t	f
800257	Midnight Mask  	t	t	t	f	t	t	f
800261	PBIC 2014 Mask  	t	t	t	f	t	t	f
800296	Zombie Mask  	t	t	t	f	t	t	f
800302	Cobra Mask  	t	t	t	f	t	t	f
800304	Spy Mask  	t	t	t	f	t	t	f
800308	Spy Deluxe Mask  	t	t	t	f	t	t	f
800309	DFN Mask  	t	t	t	f	t	t	f
800314	Serpent Mask  	t	t	t	f	t	t	f
800319	Skull Mask  	t	t	t	f	t	t	f
800338	Phantom Mask  	t	t	t	f	t	t	f
800026	Flame Mask  	t	t	t	f	t	t	f
800030	Jason Mask  	t	t	t	f	t	t	f
602062	Acidpol Madness	t	t	t	f	t	t	f
800165	Canada Mask  	t	t	t	f	t	t	f
800283	4Game Mask  	t	t	t	f	t	t	f
103025	AK-47 Sl.+	f	f	f	f	t	t	f
103059	AK-47	f	f	f	f	t	t	f
103119	AK-47 Elite	f	f	f	f	t	t	f
103178	AUG A3 Couple Breaker	f	f	f	f	t	f	f
202072	C. Python VeraCruz	f	f	f	f	t	t	f
103106	AUG A3 ITALIA	f	f	f	f	t	f	f
104076	AKS74U (Count)	t	t	t	f	t	t	f
103110	AUG A3 TW1st 	f	f	f	f	t	f	f
105079	Cheytac M200 Inferno	f	f	f	f	t	t	f
105083	Cheytac M200 Brazuca	f	f	f	f	t	t	f
106001	870MCS	t	t	t	f	t	t	f
103245	AUG A3 Arena Deluxe	f	f	f	f	t	f	f
602002	Acid Pol	f	f	f	f	f	f	f
213008	C. Python & Cutlass BlackPearl	f	f	f	f	t	t	f
106015	870MCS D	t	t	t	f	t	t	f
315011	Dual Knife VeraCruz 2016	f	f	f	t	t	f	f
407011	Ma’amoul Grenade	t	t	t	t	t	t	f
103003	M4A1 Ext.	f	f	f	f	t	t	f
800158	Latin Puertorico  	t	t	t	f	t	t	f
2700008	Beret_General	t	t	f	f	t	f	f
106043	Remington ETA	t	t	t	f	t	t	f
106052	M1887 Summer	t	t	t	f	t	t	f
407020	K-413 Dual PC Cafe	f	f	f	t	t	f	f
601026	Reinforced Combo D-fox	t	t	t	f	t	t	f
528002	Halloween Medical Kit	t	t	t	t	t	t	f
528006	Desert Medical Kit	t	t	t	t	t	t	f
202063	Glock 18 4game Special	f	f	f	f	t	t	f
105006	Dragunov G.	t	t	t	f	t	t	f
105101	L115A1 Newborn 2015	t	t	t	f	t	t	f
104237	Kriss S.V Halloween	f	f	t	f	t	t	f
105021	Rangemaster .338	t	t	t	f	t	t	f
118007	Dual Uzi Silencer	t	t	t	f	t	t	f
202081	R.B 454 SS8M+S VeraCruz 2016	f	f	f	f	t	t	f
104037	MP7 Sl.(Period)	t	t	t	f	t	t	f
407046	K413 Redemption	f	f	f	t	t	f	f
104213	Kriss S.V Dark Days	f	f	t	f	t	t	f
104110	Kriss S.V Turkey	f	f	t	f	t	t	f
103168	HK-417 G.	f	f	f	f	t	t	f
213007	P99&HAK Reload	f	f	f	f	t	t	f
105124	Cheytac M200 Sheep	f	f	f	f	t	t	f
104060	PBIC 2012 Kriss S.V	f	f	f	f	t	t	f
104138	P90 Brazuca	f	f	f	f	t	t	f
301057	Fang Blade Inferno	f	f	f	f	t	f	f
104095	P90 M.C. GRS EV	f	f	f	f	t	t	f
104100	MP5K Reload	t	t	t	f	t	t	f
103062	FAMAS G2 Commando E-Sport	f	f	f	f	t	t	f
103166	SC-2010 D	f	f	f	f	t	t	f
104058	UMP45 Black	t	t	t	f	t	t	f
103030	SG 550 Mb. +20%	f	f	f	f	t	t	f
800311	Arena Normal Mask  	t	t	t	f	t	t	f
103002	AK-47 Ext.	f	f	f	f	t	t	f
103057	Vz. 52	t	t	t	f	t	t	f
103066	SG550	f	f	f	f	t	t	f
103150	TAR-21 Mid-night	f	f	f	f	t	t	f
105074	Walther Wa-2000 Gold	t	t	t	f	t	t	f
103118	SS2-V4 Para Sniper Reload	f	f	f	f	t	t	f
103162	TAR-21 NonLogo Mid-night	f	f	f	f	t	t	f
103169	TAR-21 G.	f	f	f	f	t	t	f
103174	XM8	f	f	f	f	t	t	f
103177	XM8 GOLD	f	f	f	f	t	t	f
103123	TAR-21	f	f	f	f	t	t	f
103151	Tar-21 BR Camo 2014	f	f	f	f	t	t	f
104097	UMP45 Reload	t	t	t	f	t	t	f
104046	UMP45 Ext. D	t	t	t	f	t	t	f
104033	AKS74U Ext.	t	t	t	f	t	t	f
103108	AUG A3 GRS EV	f	f	f	f	t	f	f
601005	Viper Red	f	f	f	f	t	f	f
105077	SVU Elite	t	t	t	f	t	t	f
301026	Amok Kukri EV	f	f	f	f	t	f	f
103053	SS2-V4  Para Sniper	f	f	f	f	t	t	f
601022	Reinforced Viper Red	t	t	t	f	t	t	f
301001	M-7	f	f	f	f	f	f	f
301014	Combat Machete	f	f	f	f	t	f	f
601037	Worldcup Tarantula	t	t	t	f	t	t	f
800020	Frail Skull Mask  	t	t	t	f	t	t	f
800138	Frail Skull Mask  	t	t	t	f	t	t	f
800151	Latin Dominican  	t	t	t	f	t	t	f
800164	Raptr Mask  	t	t	t	f	t	t	f
301059	Combat Machete PBSC	f	f	f	f	t	f	f
301095	Combat Machete 4game	f	f	f	f	t	f	f
602017	Reinforced Acid Pol	t	t	t	f	t	t	f
602065	Leopard Madness	t	t	t	f	t	t	f
301017	Fang Blade	f	f	f	f	t	f	f
104003	K-1 Ext.	f	f	f	f	f	f	f
104036	M4 CQB-R Lv3	t	t	t	f	t	t	f
103032	F2000 Sl.	f	f	f	f	t	t	f
103244	AUG A3 Arena Normal	f	f	f	f	t	f	f
104069	P90 Ext. EV	f	f	f	f	t	t	f
103041	AK SOPMOD CG	f	f	f	f	t	t	f
103056	SG 550 Sl. D	f	f	f	f	t	t	f
103067	G36C	f	f	f	f	t	t	f
103082	M4 SR-16 Lv1 EV	f	f	f	f	t	t	f
103124	AK-47 G. (Period)	f	f	f	f	t	t	f
103127	M4A1 S. (Period)	f	f	f	f	t	t	f
103154	SC-2010 G.	f	f	f	f	t	t	f
103232	AUG A3 Halloween	f	f	f	f	t	f	f
103176	SCAR-L Recon D	f	f	f	f	t	t	f
103185	SC 2010 Newborn 2015	f	f	f	f	t	t	f
103210	AUG A3 Egypt	f	f	f	f	t	f	f
103129	AUG A3 Bloody	f	f	f	f	t	f	f
103148	AUG A3 Desert	f	f	f	f	t	f	f
103243	AUG A3 Monkey	f	f	f	f	t	f	f
103131	AUG A3 LATIN3	f	f	f	f	t	f	f
103163	AUG A3 PC Café	f	f	f	f	t	f	f
103201	AUG A3 Ecuador	f	f	f	f	t	f	f
103164	AUG A3 G E-Sport	f	f	f	f	t	f	f
103190	AUG A3 Summer	f	f	f	f	t	f	f
103215	AUG A3 PBTC2015	f	f	f	f	t	f	f
103212	AUG A3 Saudi	f	f	f	f	t	f	f
103248	AUG A3 VeraCruz 2016	f	f	f	f	t	f	f
103036	AUG A3	f	f	f	f	t	f	f
104015	MP5K Wh.	t	t	t	f	t	t	f
103031	G36C Sl. +20%	f	f	f	f	t	t	f
104038	MP7 S.	t	t	t	f	t	t	f
104093	Kriss S.V GRS EV	f	f	t	f	t	t	f
104147	P90 PBSC	f	f	f	f	t	t	f
104164	MP9 Ext X-MAS	t	t	t	f	t	t	f
104165	OA-93 X-MAS	f	f	t	f	t	t	f
104167	PP-19 Bizon X-MAS	t	t	t	f	t	t	f
104168	Kriss S.V X-MAS	f	f	t	f	t	t	f
104178	Kriss S.V Newborn 2015	f	f	t	f	t	t	f
104187	P90 Ext Ongame	f	f	f	f	t	t	f
104194	EVO 3 G.	t	t	t	f	t	t	f
104195	P90 M.C. Rose	f	f	f	f	t	t	f
104212	Kriss S.V Dark Days	f	f	t	f	t	t	f
104228	OA-93 Medical	f	f	t	f	t	t	f
103004	K-2	f	f	f	f	f	f	f
103023	M4A1 G.	f	f	f	f	t	t	f
2700013	PBTN Beret	t	t	t	f	t	t	f
105040	Dragunov Sl. EV	t	t	t	f	t	t	f
105046	M4 SPR Lv3 EV	t	t	t	f	t	t	f
105049	Dragunov CG. (Period)	t	t	t	f	t	t	f
105059	PSG1 Reload	t	t	t	f	t	t	f
105072	Walther Wa-2000	t	t	t	f	t	t	f
105087	Cheytac M200 PBIC2014	f	f	f	f	t	t	f
105102	Cheytac M200 Super Star	f	f	f	f	t	t	f
105106	L115A1 Summer	t	t	t	f	t	t	f
105113	Cheytac M200 4game Special	f	f	f	f	t	t	f
105114	Cheytac M200 Devotion	f	f	f	f	t	t	f
105125	L115A1 Basketball	t	t	t	f	t	t	f
105131	Cheytac M200 Halloween	f	f	f	f	t	t	f
105136	DSR-1 Spy Deluxe	t	t	t	f	t	t	f
106024	SPAS-15 Sl. EV	t	t	t	f	t	t	f
106026	M1887 W GRS	t	t	t	f	t	t	f
106032	SPAS-15 Elite	t	t	t	f	t	t	f
106033	M1887 1st Anniversary	t	t	t	f	t	t	f
106042	Zombie Slayer	t	t	t	f	t	t	f
106053	M1887 Devotion	t	t	t	f	t	t	f
106055	M1887 PBTC2015	t	t	t	f	t	t	f
106058	M1887 PBIC 2015	t	t	t	f	t	t	f
106060	M1887 Medical	t	t	t	f	t	t	f
800021	Frail-Skull Gold Mask  	t	t	t	f	t	t	f
116002	RPG7	t	t	t	f	t	t	f
118008	Dual Mini Uzi Silencer	t	t	t	f	t	t	f
202001	Desert Eagle	f	f	f	f	t	t	f
202033	Glock 18 PBNC	f	f	f	f	t	t	f
202050	R.B 454 SS8M PBSC	f	f	f	f	t	t	f
202059	C. Python Rose	f	f	f	f	t	t	f
202062	Glock 18 4Game	f	f	f	f	t	t	f
202068	R.B 454 SS9M Scope Mech	f	f	f	f	t	t	f
202070	R.B 454 SS8M+S PBIC 2015	f	f	f	f	t	t	f
202077	MK.23 Spy Deluxe	f	f	f	f	t	t	f
202079	C.Python Arena Normal	f	f	f	f	t	t	f
213006	P99&HAK D (GW)	f	f	f	f	t	t	f
214004	Dual D-Eagle G	f	f	f	f	t	t	f
301058	Chinese Kitchen Knife	f	f	f	t	t	f	f
301070	Combat Machete Cangaceiro	f	f	f	f	t	f	f
301104	Keris PBIC 2015	f	f	f	t	t	f	f
323005	Pumpkin Knuckle	f	f	f	t	t	f	f
323002	Black Knuckles	f	f	f	t	t	f	f
323006	Spiked Knuckle	f	f	f	t	t	f	f
508004	Flash Bang Plus	t	t	t	t	t	t	f
601038	Viper Red Shadow	t	t	t	f	t	t	f
323003	Brass Knuckles	f	f	f	t	t	f	f
323010	Zombie Tooth Knuckle	f	f	f	t	t	f	f
407047	K-413 4game	f	f	f	t	t	f	f
602035	Leopard Special Team	t	t	t	f	t	t	f
104241	P90 MC LATIN5	f	f	f	f	t	t	f
103125	AK47 F.C (Period)	f	f	f	f	t	t	f
104062	Spectre W. EV	t	t	t	f	t	t	f
103076	AK-47 Sl.+ EV	f	f	f	f	t	t	f
104255	P90 M.C VeraCruz 2016	f	f	f	f	t	t	f
105081	L115A1 GSL2014	t	t	t	f	t	t	f
106028	M1887 W GRS EV	t	t	t	f	t	t	f
202031	Colt 45 (Count)	f	f	f	f	t	t	f
202080	C.Python Special Arena	f	f	f	f	t	t	f
103011	K-201 Ext.	f	f	f	f	f	f	f
301011	Amok Kukri D	f	f	f	f	t	f	f
800144	Latin Costarica  	t	t	t	f	t	t	f
800154	Latin Guatemala  	t	t	t	f	t	t	f
104006	K-1	f	f	f	f	f	f	f
104101	Kriss S V 4th Anniversary	f	f	t	f	t	t	f
800262	Unicorn Mask  	t	t	t	f	t	t	f
800159	Latin Suriname  	t	t	t	f	t	t	f
315002	Dual Knife D	f	f	f	t	t	f	f
315001	Dual Knife	f	f	f	t	t	f	f
104220	P90 M.C VeraCruz	f	f	f	f	t	t	f
800142	Latin Chile  	t	t	t	f	t	t	f
103195	AUG A3 Brazil	f	f	f	f	t	f	f
106022	SPAS-15 EV	t	t	t	f	t	t	f
110005	MK.46 Ext. EV	t	t	t	f	t	t	f
104132	Kriss S.V Mid-night	f	f	t	f	t	t	f
315003	Dual Boneknife	f	f	f	t	t	f	f
202074	Kriss Vector SDP Camo Soldier	f	f	t	f	t	t	f
407001	K-400	f	f	f	f	f	f	f
315004	Dual Knife EV	f	f	f	t	t	f	f
103091	FAMAS G2 Commando PBTN	f	f	f	f	t	t	f
103116	F2000 Reload	f	f	f	f	t	t	f
\.


--
-- TOC entry 6349 (class 0 OID 58181)
-- Dependencies: 336
-- Data for Name: system_servers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_servers (id, state, host, port, type, is_mobile, max_players, channel_players, gateway, name, category) FROM stdin;
1	t	127.0.0.1	39191	Public	f	2000	180			
3	t	127.0.0.1	39193	Clan	f	2000	180			
0	t	127.0.0.1	39190	All	f	2000	180			
2	t	127.0.0.1	39192	Public	f	2000	180			
\.


--
-- TOC entry 6350 (class 0 OID 58205)
-- Dependencies: 337
-- Data for Name: system_shop; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_shop (item_id, item_name, item_consume, "Item_count_list", price_cash_list, price_gold_list, title_requi, shop_tag, item_visible, discount_percent, count_limited, start_date, end_date, sale_type, variant_code_list) FROM stdin;
1800131	FaceBook Box	1	1	950	0	0	0	f	0	0	0	0	2	
1800708	PBIC 2015 Gacha	1	1	900	0	0	0	f	0	0	0	0	2	
1801145	Tag Bomb	1	1	5000	0	0	0	f	0	0	0	0	2	
2000005	Point Up 500	1	1	5	0	0	0	f	0	0	0	0	2	
2000007	Point Up 700	1	1	7	0	0	0	f	0	0	0	0	2	
2000010	Point Up 1,000	1	1	10	0	0	0	f	0	0	0	0	2	
2000015	Point Up 1,500	1	1	15	0	0	0	f	0	0	0	0	2	
2000020	Point Up 2,000	1	1	20	0	0	0	f	0	0	0	0	2	
2000030	Point Up 3,000	1	1	30	0	0	0	f	0	0	0	0	2	
2000050	Point Up 5,000	1	1	50	0	0	0	f	0	0	0	0	2	
2000060	Point Up 6,000	1	1	60	0	0	0	f	0	0	0	0	2	
2000070	Point Up 7,000	1	1	70	0	0	0	f	0	0	0	0	2	
2000080	Point Up 8,000	1	1	80	0	0	0	f	0	0	0	0	2	
2000090	Point Up 9,000	1	1	90	0	0	0	f	0	0	0	0	2	
2000100	Point Up 10,000	1	1	100	0	0	0	f	0	0	0	0	2	
2000110	Point Up 11,000	1	1	110	0	0	0	f	0	0	0	0	2	
2000160	Point Up 16,000	1	1	160	0	0	0	f	0	0	0	0	2	
2000180	Point Up 18,000	1	1	180	0	0	0	f	0	0	0	0	2	
2000200	Point Up 20,000	1	1	200	0	0	0	f	0	0	0	0	2	
2000220	Point Up 22,000	1	1	220	0	0	0	f	0	0	0	0	2	
2000240	Point Up 24,000	1	1	240	0	0	0	f	0	0	0	0	2	
2000280	Point Up 28,000	1	1	280	0	0	0	f	0	0	0	0	2	
2000300	Point Up 30,000	1	1	300	0	0	0	f	0	0	0	0	2	
2000320	Point Up 32,000	1	1	320	0	0	0	f	0	0	0	0	2	
2000360	Point Up 36,000	1	1	360	0	0	0	f	0	0	0	0	2	
2000400	Point Up 40,000	1	1	400	0	0	0	f	0	0	0	0	2	
2000500	Point Up 50,000	1	1	500	0	0	0	f	0	0	0	0	2	
2000600	Point Up 60,000	1	1	600	0	0	0	f	0	0	0	0	2	
2001000	Point Up 100,000	1	1	1000	0	0	0	f	0	0	0	0	2	
2002000	Point Up 200,000	1	1	2000	0	0	0	f	0	0	0	0	2	
2005000	Point Up 500,000	1	1	5000	0	0	0	f	0	0	0	0	2	
2010000	Point Up 1,000,000	1	1	10000	0	0	0	f	0	0	0	0	2	
3000187		2	2592000	1500	0	0	0	f	0	0	0	0	2	12
3000188		2	2592000	1500	0	0	0	f	0	0	0	0	2	12
106039	UTS-15	1	100	0	35000	0	0	t	0	0	0	0	2	01
2000120	Point Up 12,000	1	1	120	0	0	0	f	0	0	0	0	2	
3000189		2	2592000	2000	0	0	0	f	0	0	0	0	2	12
2000130	Point Up 13,000	1	1	130	0	0	0	f	0	0	0	0	2	
2000140	Point Up 14,000	1	1	140	0	0	0	f	0	0	0	0	2	
2000150	Point Up 15,000	1	1	150	0	0	0	f	0	0	0	0	2	
800169	PBTN Mask  	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3500027	NameCard Job Knight PER  	2	259200,604800,2592000	93,189,675	0,0,0	0	1	t	0	0	0	0	2	
3500028	NameCard Job Knight Star PER  	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	
3500029	NameCard Job Knight Star1 PER  	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	
3500030	NameCard Job Knight Star2 PER  	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	
3500031	NameCard Job Knight Star3 PER  	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	
3500032	NameCard Job Knight Star4 PER  	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	
3500033	NameCard Job Knight Star5 PER  	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	
1800049	Reset Score	1	1	3000	0	0	0	t	0	0	0	0	2	51
1800085	PB Inspector	1	100	500	0	0	0	t	0	0	0	0	2	
3200055	 PB Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3700001	 Season EXP UP BUG	1	1	0	0	0	0	f	0	0	0	0	2	
3700005	 Season Exp UP BUG	1	1	100	0	0	0	f	0	0	0	0	2	
3500089	NameCard Deadly Hydra PER  	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	
3500090	NameCard Deadly Hydra Master PER  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	
3000190		2	2592000	2000	0	0	0	f	0	0	0	0	2	12
3500099	NameCard_CartoonTarantula_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009002	C4_ShuttleX	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009004	Dummy_Lv1	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009005	Dummy_Lv2	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009006	Dummy_Lv3	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009016	CrownWatermelon	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009007	Dummy_Lv4	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009003	Dummy_Transparent	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
3000191		2	2592000	2000	0	0	0	f	0	0	0	0	2	12
3000192		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
5009009	SentryGun_Lv1	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
118023	KrissSuperV_Dual_GRS_EV	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
5009010	SentryGun_Lv2	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009011	SentryGun_Lv3	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009012	SentryGun_Lv4	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009008	SentryGun_Transparent	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009015	SkillShop	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009013	SupplyAmmo	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
5009014	SupplyHP	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	
3000193		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
105061	Rangemaster 762. Reload	1	100	0	34000	0	0	f	0	0	0	0	2	
3000194		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3500071	NameCard_A3_PBL_Winner_Deluxe_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500051	NameCard_A3_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500086	NameCard_ACE_Master_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500085	NameCard_ACE_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500094	NameCard_AeroStrikeCorps_Master_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500093	NameCard_AeroStrikeCorps_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500079	NameCard_AoeXe_Deluxe_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500057	NameCard_Aquarius_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500060	NameCard_Aries_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500091	NameCard_Astel_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	2	t	0	0	0	0	2	
3500082	NameCard_Bronze_Medal_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500063	NameCard_Cancer_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500056	NameCard_Capricorn_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500084	NameCard_CombatDiver_Master_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500083	NameCard_CombatDiver_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500052	NameCard_DarkHorse_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500053	NameCard_FiveChainz_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500054	NameCard_FlyToMoon_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500062	NameCard_Gemini_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500080	NameCard_Gold_Medal_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500077	NameCard_Halloween2024_Master_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500078	NameCard_Halloween2024_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500068	NameCard_Hawaii_Summer2023_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500088	NameCard_Hwarang_Master_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500087	NameCard_Hwarang_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500022	NameCard_Job_Archer_Star1_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500023	NameCard_Job_Archer_Star2_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500024	NameCard_Job_Archer_Star3_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500025	NameCard_Job_Archer_Star4_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500026	NameCard_Job_Archer_Star5_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500064	NameCard_Leo_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500066	NameCard_Libra_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3000195		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3500034	NameCard_Military_Tactical_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500035	NameCard_Military_Tactical_Star_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500036	NameCard_Military_Tactical_Star1_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500037	NameCard_Military_Tactical_Star2_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500038	NameCard_Military_Tactical_Star3_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500039	NameCard_Military_Tactical_Star4_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500040	NameCard_Military_Tactical_Star5_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
118048	KrissSuperV_Dual_GRS2	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3500070	NameCard_Night_Vision_Master_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500069	NameCard_Night_Vision_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500073	NameCard_Ninja_Master_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500072	NameCard_Ninja_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500049	NameCard_PBIC2024_Neon_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500050	NameCard_PBIC2024_Neon_Star_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500098	NameCard_PBIC2026_Master_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500097	NameCard_PBIC2026_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500059	NameCard_Pisces_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500058	NameCard_Sagittarius_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500041	NameCard_Samurai_Girl_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500042	NameCard_Samurai_Girl_Star_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500043	NameCard_Samurai_Girl_Star1_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500044	NameCard_Samurai_Girl_Star2_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500045	NameCard_Samurai_Girl_Star3_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500046	NameCard_Samurai_Girl_Star4_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500047	NameCard_Samurai_Girl_Star5_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500067	NameCard_Scorpio_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500081	NameCard_Silver_Medal_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500076	NameCard_Sniper_Master_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500075	NameCard_Sniper_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500096	NameCard_Snowfall_Sovereign_Master_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500095	NameCard_Snowfall_Sovereign_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3101030		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3500074	NameCard_Takjil_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500061	NameCard_Taurus_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500065	NameCard_Virgo_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500048	NameCard_WhoCares_Deluxe_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3500055	NameCard_Wiwake_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	t	0	0	0	0	2	
3200207	Trabzon	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500092	NameCard_Astel_Master_PER	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	2	t	0	0	0	0	2	
3000060	PBJOC2020 Keychain	2	259200,604800,2592000	93,189,675	0,0,0	0	1	t	0	0	0	0	2	06,08,12
3000065	Pejuang Indonesia flag	2	259200,604800,2592000	200,300,1000	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000066	Pejuang Key Chain	2	259200,604800,2592000	200,300,1000	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000067	Pejuang soldier	2	259200,604800,2592000	200,300,1000	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000068	KESGAB Key Chain	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000069	Ketaput Key Chain	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000070	Goat Key Chain	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000074	Skull Doll Key Chain	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
800132	Kazahstan Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
2800004	BattleBox DragonSniper	1	1	85	0	0	0	f	0	0	0	0	2	01
2800014	BattleBox PinguinGun	1	1	85	0	0	0	f	0	0	0	0	2	01
2800017	BattleBox BlackTortoise	1	1	85	0	0	0	f	0	0	0	0	2	01
800308	Spy Deluxe Mask  	1	100	0	30000	0	0	f	0	0	0	0	2	01
2800002	BattleBox SF Shotgun	1	1	85	0	0	0	f	0	0	0	0	2	01
2800001	Dragon BattleBox1	1	1	85	0	0	0	f	0	0	0	0	2	01
2800012	BattleBox AzureDragon	1	1	85	0	0	0	f	0	0	0	0	2	01
2800015	BattleBox PinkDragon	1	1	85	0	0	0	f	0	0	0	0	2	01
103195	AUG A3 Brazil	2	86400,604800,2592000	400,1200,4000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
800143	Latin Colombia  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000001	Fighter Propeller	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000002	Fighter wing	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000003	Fighter plane model	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000004	Warship Stern	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000005	Warship Anchor	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000006	Warship Model	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
602036	Worldcup Hide	2	86400,259200,604800,2592000	380,650,1300,2850	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104003	K-1 Ext.	2	86400	0	1	0	0	t	0	0	0	0	2	04
3000010	Motorcycle Handle	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000011	Motorcycle Exhaust	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000012	Motorcycle Model	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000016	Forge Keychain	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000017	Ghost Doll	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000018	Sports car model	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000019	Sports car tire	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000020	Sports car emblem	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000021	Royal Key Chain	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000022	Rusty AI Robot	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000023	Welding Robot	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000024	3D Hologram	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000025	Reaper	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000026	Skeletal model badge	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000027	A chain lantern ring	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000031	Black cat	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000032	Cat Doll Badge	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000033	Cat Doll Tail	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000034	Cereal and Milk	2	86400,604800,2592000	95,270,850	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000035	Crispy cheese balls	2	86400,604800,2592000	95,270,850	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000036	Cheese ball case ring	2	86400,604800,2592000	95,270,850	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000037	Signature.PB Trophy	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000038	Signature.PB Keychain	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000039	Signature.PB Logo	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000040	Garuda	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000041	Garuda Key Chain	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000042	Garuda Head	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000043	Cute tropical fish	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000044	Fish key chain	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000045	Blowfish dolls	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000046	Spider WEB	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000047	Spider Key chain	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3000048	Spider	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3602000	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602001	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602002	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602003	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602004	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602005	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602006	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602007	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602008	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602009	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602010	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602011	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602012	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602013	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602014	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602015	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602016	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602017	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602018	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602019	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602020	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602021	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602022	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602023	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602024	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602025	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602026	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602027	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602028	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602029	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602030	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602031	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602032	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602033	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602034	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602035	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602036	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602037	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602038	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602039	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602040	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602041	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602042	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602043	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602044	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602045	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602046	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602047	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602048	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602049	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602050	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602051	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602052	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602053	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602054	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602055	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602056	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602057	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602058	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602059	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602060	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602061	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602062	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602063	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602064	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602065	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602066	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602067	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602068	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602069	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602070	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602071	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602072	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602073	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602074	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602075	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602076	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602077	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602078	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602079	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602080	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602081	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602082	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602083	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602084	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602085	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602086	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602087	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602088	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602089	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602090	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602091	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3400168	 Azure Dragon NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000028	Elephant key chain	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000029	A sitting elephant	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3600088	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3000030	Elephant face	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103004	K-2	2	259200	0	76	0	0	f	0	0	0	0	2	01
103010	M4A1 S.	2	7200,86400,604800,2592000	0,250,750,2500	1,0,0,0	0	0	f	0	0	0	0	2	02,04,08,12
103011	K-201 Ext.	2	259200	0	76	0	0	f	0	0	0	0	2	01
103023	M4A1 G.	2	86400,172800,604800,2592000	270,0,810,2700	0,1,0,0	0	0	f	0	0	0	0	2	04,05,08,12
103024	M4A1 G.+	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3700010	 Season Exp UP 100	1	1	1500	0	0	2	t	0	0	0	0	2	51
3700050	 Season Exp UP 500	1	1,2	5000,9000	0,0	0	2	t	0	0	0	0	2	51,64
3700100	 Season Exp UP 1000	1	1	9000	0	0	2	t	0	0	0	0	2	51
103005	F2000 Ext.	1	100,500	0,0	11250,52500	0	0	t	0	0	0	0	2	61,63
3000049	Ocean Sport Soccer Ball	2	259200,604800,2592000	130,379,867	0,0,0	0	1	t	0	0	0	0	2	06,08,12
3000050	Ocean Sport Badminton Key chain	2	259200,604800,2592000	130,379,867	0,0,0	0	1	t	0	0	0	0	2	06,08,12
3000051	Ocean Sport Boxing Glove	2	259200,604800,2592000	130,379,867	0,0,0	0	1	t	0	0	0	0	2	06,08,12
103040	AUG A3 D	2	86400,259200,604800,2592000	300,0,900,3000	0,4500,0,0	0	0	f	0	0	0	0	2	04,06,08,12
103042	M4 SR-16 Lv1	2	7200,86400,604800,2592000	0,250,750,2500	1,0,0,0	0	0	f	0	0	0	0	2	02,04,08,12
103043	M4 SR-16 Lv2	2	86400,259200,604800,2592000	300,0,900,3000	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
103044	M4 SR-16 Lv3	2	86400,604800,2592000	400,1200,4000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
103045	M4 SR-16 F.C	2	86400,604800,2592000	420,1260,4200	0,0,0	0	0	f	0	0	0	0	2	04,08,12
103051	FAMAS G2 Sniper	2	86400,604800,2592000	390,1170,3900	0,0,0	0	0	f	0	0	0	0	2	04,08,12
103059	AK-47	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103060	M4A1	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103065	AUG A3 Blue	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103068	AK-47 F.C Flame	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103069	SCAR-H CQC	2	7200,86400,604800,2592000	0,270,810,2700	1,0,0,0	0	0	f	0	0	0	0	2	02,04,08,12
103075	AUG A3 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103080	M4A1 S. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103082	M4 SR-16 Lv1 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103083	M4 SR-16 Lv2 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103084	M4 SR-16 Lv3 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103091	FAMAS G2 Commando PBTN	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103063	AUG A3 E-Sport	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
103097	AUG A3 GRS	2	172800	0	1	0	0	f	0	0	0	0	2	05
103064	FAMAS G2 Commando G	2	86400,259200,604800,2592000	400,0,1200,4000	0,3500,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103036	AUG A3	1	25,30,100,500	0,0,0,0	1,1,17250,80500	0	0	t	0	0	0	0	2	56,57,61,63
103102	HK-417	2	86400,172800,604800,2592000	400,0,1200,4000	0,1,0,0	0	0	f	0	0	0	0	2	04,05,08,12
103103	M4A1 D-Hunter	2	86400,604800,2592000	400,1200,4000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
103127	M4A1 S. (Period)	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103145	FG 42 G.	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103187	AUG A3 PBNC6	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103190	AUG A3 Summer	2	86400,604800,2592000,5184000	400,1200,4000,7200	0,0,0,0	0	0	f	0	0	0	0	2	04,08,12,26
103193	AUG A3 LionFlame	2	86400,604800,2592000	380,1080,3400	0,0,0	0	0	f	0	0	0	0	2	04,08,12
103194	AUG A3 Independence	2	86400,604800,2592000	380,1080,3400	0,0,0	0	0	f	0	0	0	0	2	04,08,12
103196	AUG A3 PBST	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103197	AUG A3 4game	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103198	AUG A3 4game Special	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103207	AUG A3 Snake	2	86400,604800,2592000	360,1080,3600	0,0,0	0	0	f	0	0	0	0	2	04,08,12
103210	AUG A3 Egypt	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103211	AUG A3 Jordan	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103212	AUG A3 Saudi	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103213	AUG A3 UAE	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103214	AUG A3 Devotion	2	86400,2592000,5184000	0,4000,7200	1,0,0	0	0	f	0	0	0	0	2	04,12,26
103215	AUG A3 PBTC2015	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103216	AUG A3 Mech	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
103217	AUG A3 Dark Days	2	86400	0	1	0	0	f	0	0	0	0	2	04
103219	AUG A3 PBIC 2015	2	259200,604800,2592000	800,1200,4000	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103222	AUG A3 VeraCruz	2	86400,604800,2592000	360,1080,3600	0,0,0	0	0	f	0	0	0	0	2	04,08,12
103224	AUG A3 Basketball	2	259200	0	76	0	0	f	0	0	0	0	2	01
103226	SC-2010 Medical	2	86400,604800,2592000,5184000	380,1020,3000,7200	0,0,0,0	0	0	f	0	0	0	0	2	04,08,12,26
103228	AUG A3 Camo Soldier	2	2592000	0	1	0	0	f	0	0	0	0	2	12
103231	AUG A3 Steam	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103232	AUG A3 Halloween	2	86400,604800,2592000	380,1080,3400	0,0,0	0	0	f	0	0	0	0	2	04,08,12
103238	AUG A3 Spy Deluxe	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103118	SS2-V4 Para Sniper Reload	1	100,500	0,0	15500,74250	0	0	f	0	0	0	0	2	61,63
103240	AUG A3 DFN	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
103241	AUG A3 X-Mas 2015	2	86400,259200,604800,2592000	360,800,1200,4000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
103242	SC-2010 X-Mas 2015	2	86400,259200,604800,2592000	360,800,1200,4000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
103243	AUG A3 Monkey	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
103244	AUG A3 Arena Normal	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103245	AUG A3 Arena Deluxe	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103248	AUG A3 VeraCruz 2016	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
104075	P90 G	2	86400,259200,604800,2592000	350,700,1050,3500	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
103251	AUG A3 Sakura	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
103227	AUG A3 Cobra	2	86400,604800,2592000,5184000	400,1200,4000,7200	0,0,0,0	0	0	f	0	0	0	0	2	04,08,12,26
103191	SC-2010 Rose	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
103279	AUG A3 Alien	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
103202	AUG A3 Columbia	2	259200,604800,2592000	93,189,675	0,0,0	0	2	t	0	0	0	0	2	06,08,12
103203	AUG A3 Venezuela	2	259200,604800,2592000	93,189,675	0,0,0	0	2	t	0	0	0	0	2	06,08,12
103204	AUG A3 Argentina	2	259200,604800,2592000	93,189,675	0,0,0	0	2	t	0	0	0	0	2	06,08,12
103206	AUG A3 Peru	2	259200,604800,2592000	93,189,675	0,0,0	0	2	t	0	0	0	0	2	06,08,12
103249	AUG A3 Silence	2	86400,604800,2592000	380,1080,3400	0,0,0	0	2	t	0	0	0	0	2	04,08,12
104006	K-1	2	259200	0	76	0	0	f	0	0	0	0	2	01
104020	Spectre Sl.	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
104034	M4 CQB-R Lv1	2	86400,604800,2592000	250,750,2500	0,0,0	0	0	f	0	0	0	0	2	04,08,12
104035	M4 CQB-R Lv2	2	86400,259200,604800,2592000	280,0,840,2800	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
104036	M4 CQB-R Lv3	2	86400,604800,2592000	350,1050,3500	0,0,0	0	0	f	0	0	0	0	2	04,08,12
104042	Spectre Sl. D	2	86400,604800,2592000	150,450,1500	0,0,0	0	0	f	0	0	0	0	2	04,08,12
104066	MP7 Ext. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104070	M4 CQB-R Lv1 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104071	M4 CQB-R Lv2 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104072	M4 CQB-R Lv3 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104074	Spectre Sl. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104077	P90 W (PBSC)	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104081	MP7 GRS	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104083	Kriss S.V GRS	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104026	Kriss S.V G.	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
104047	Kriss S.V Batik D	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104052	Kriss S.V Batik	1	100	0	200000	0	0	f	0	0	0	0	2	01
104183	KrissSuperV PBNC6	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104045	MP7 Ext. D	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104194	EVO 3 G.	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104201	Kriss S.V Flame	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104195	P90 M.C. Rose	2	259200,604800,1296000,2592000	700,1050,2340,3500	0,0,0,0	0	0	f	0	0	0	0	2	06,08,11,12
104228	OA-93 Medical	2	259200,2592000,5184000	0,4000,7200	1,0,0	0	0	f	0	0	0	0	2	06,12,26
104251	OA-93 X-Mas 2015 	2	86400,259200,604800,2592000	360,800,1200,4000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
104232	OA-93 Cobra	2	86400,259200,604800,2592000	400,0,1200,4000	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
110003	RPD	2	86400,604800,2592000	260,780,2600	0,0,0	0	0	f	0	0	0	0	2	04,08,12
105003	SSG-69	2	259200	0	76	0	0	f	0	0	0	0	2	01
105016	PSG1 S. D.	2	86400,604800,2592000	350,1050,3500	0,0,0	0	0	f	0	0	0	0	2	04,08,12
105018	M4 SPR Lv1	2	7200,86400,604800,2592000	0,250,750,2500	1,0,0,0	0	0	f	0	0	0	0	2	02,04,08,12
105019	M4 SPR Lv2	2	86400,604800,2592000	300,900,3000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
105020	M4 SPR Lv3	2	86400,604800,2592000	380,1140,3800	0,0,0	0	0	f	0	0	0	0	2	04,08,12
105021	Rangemaster .338	2	86400,259200,604800,2592000	545,0,1635,5450	0,4000,0,0	0	0	f	0	0	0	0	2	04,06,08,12
105022	Rangemaster 7.62	2	7200,86400,604800,2592000	0,530,1590,5300	1,0,0,0	0	0	f	0	0	0	0	2	02,04,08,12
105023	Rangemaster 7.62 STBY	2	86400,604800,2592000	530,1590,5300	0,0,0	0	0	f	0	0	0	0	2	04,08,12
3102030		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
105007	PSG1 S.	1	100,500	0,0	18750,87500	0	0	f	0	0	0	0	2	61,63
105035	SVU	2	7200,86400,604800,2592000	0,300,900,3000	1,0,0,0	0	0	f	0	0	0	0	2	02,04,08,12
105038	PSG1 S. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
105044	M4 SPR Lv1 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
105045	M4 SPR Lv2 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
105046	M4 SPR Lv3 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
105047	Dragunov Flame	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
105052	Cheytac M200 GRS	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
105055	Cheytac M200 Galaxy	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
105058	Cheytac M200 GRS EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
105074	Walther Wa-2000 Gold	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
105089	L115A1 PC Café	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
105032	M82A1	2	86400	0	1	0	0	t	0	0	0	0	2	04
105004	SSG-69 S.	2	86400,604800,2592000	250,750,2500	0,0,0	0	0	t	0	0	0	0	2	04,08,12
105116	SVU PBTC2015	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
105123	Tactilite T2	2	86400,604800,2592000	0,0,0	1,1,1	0	0	f	0	0	0	0	2	04,08,12
3103010		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3104008		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
106002	C.J.Kang Shotgun	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
106011	870MCS W D	2	86400,259200,604800,2592000	200,0,600,2000	0,4000,0,0	0	0	f	0	0	0	0	2	04,06,08,12
106019	Jackhammer	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
106023	870MCS W. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
106026	M1887 W GRS	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
106028	M1887 W GRS EV	2	259200	0	76	0	0	f	0	0	0	0	2	01
106042	Zombie Slayer	2	259200,604800,2592000	980,1470,4900	0,0,0	0	0	f	0	0	0	0	2	06,08,12
106050	SPAS-15 PBNC6	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
106004	870MCS W.	1	100,500	0,0	7500,35000	0	0	f	0	0	0	0	2	61,63
110004	L86 LSW	2	7200,86400,604800,2592000	0,280,840,2800	1,0,0,0	0	0	f	0	0	0	0	2	02,04,08,12
110005	MK.46 Ext. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
110006	RPD	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
110007	RPD Sl	2	7200,86400,604800,2592000	0,280,840,2800	1,0,0,0	0	0	f	0	0	0	0	2	02,04,08,12
110008	RPD EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
110009	MK.46	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
110010	L86 LSW XMAS	2	86400,259200,604800,2592000	0,0,0,0	1,1,1,1	0	0	f	0	0	0	0	2	04,06,08,12
3106010		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118004	Dual Uzi	2	7200,86400,604800,2592000	0,250,750,2500	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
118005	Dual Mini Uzi	2	86400,604800,2592000	225,675,2250	0,0,0	0	0	t	0	0	0	0	2	04,08,12
118006	Dual Micro Uzi	2	86400,604800,2592000	200,600,2000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
110001	MK.46 Ext.	1	100,500	0,0	11250,52500	0	0	f	0	0	0	0	2	61,63
3107001		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
202011	Glock 18	2	86400,259200,604800,2592000	300,0,1000,3500	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
202021	Glock 18 D	2	86400,259200,604800,2592000	0,0,0,0	1,1,1,1	0	0	f	0	0	0	0	2	04,06,08,12
202028	M79	2	86400,259200,604800,2592000	230,0,690,2300	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
202033	Glock 18 PBNC	2	259200,604800,2592000	57,126,375	0,0,0	0	0	f	0	0	0	0	2	06,08,12
202034	R.B 454 SS8M+S PBSC2013	2	259200,604800,2592000	57,126,375	0,0,0	0	0	f	0	0	0	0	2	06,08,12
202050	R.B 454 SS8M PBSC	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
202056	C. Python PBNC6	2	259200,604800,2592000	57,126,375	0,0,0	0	0	f	0	0	0	0	2	06,08,12
202061	Glock 18 PBST	2	259200,604800,2592000	57,126,375	0,0,0	0	0	f	0	0	0	0	2	06,08,12
202062	Glock 18 4Game	2	259200,604800,2592000	57,126,375	0,0,0	0	0	f	0	0	0	0	2	06,08,12
202063	Glock 18 4game Special	2	259200,604800,2592000	57,126,375	0,0,0	0	0	f	0	0	0	0	2	06,08,12
202003	K-5	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
202026	HK 69	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
202071	Glock 18 G.	2	86400,259200,604800,2592000	320,0,1050,3700	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
3108001		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
214001	Dual Handgun	1	100,500	0,0	6000,28000	0	0	t	0	0	0	0	2	61,63
214015	Dual D-Eagle BR Camo 2014	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
213002	P99&HAK Sl.	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
213003	P99&HAK D	2	86400,172800,604800,2592000	150,0,450,1500	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
213004	P99&HAK Sl. D	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
213006	P99&HAK D (GW)	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
214004	Dual D-Eagle G	2	86400,259200,604800,2592000	230,0,690,2300	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
214017	Scorpion Vz.61	2	86400,259200,604800,2592000	250,0,750,2500	0,2500,0,0	0	0	t	0	0	0	0	2	04,06,08,12
214018	Scorpion Vz.61 G.	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301047	Keris XMAS	2	86400,259200,604800,2592000	230,600,900,3000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
3109001		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3110001		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
323001	Bare Fists	2	259200,604800,2592000	57,126,375	0,0,0	0	0	f	0	0	0	0	2	06,08,12
323002	Black Knuckles	2	86400,259200,604800,2592000	120,0,360,1200	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
323003	Brass Knuckles	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
323004	Silver Knuckles	2	86400,604800,2592000	130,390,1300	0,0,0	0	0	f	0	0	0	0	2	04,08,12
323005	Pumpkin Knuckle	2	86400	0	1	0	0	f	0	0	0	0	2	04
323006	Spiked Knuckle	2	259200	0	57	0	0	f	0	0	0	0	2	01
323007	Ballock Knuckle	2	86400	0	1	0	0	f	0	0	0	0	2	04
323010	Zombie Tooth Knuckle	2	86400,259200	0,0	1,1500	0	0	t	0	0	0	0	2	04,06
3110002		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
508001	Smoke	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
528005	OYAM MEDICAL KIT	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
528010	Medical Kit PBNC6	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
601001	Red bulls	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
601015	Viper Red Point Boost	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
601016	Reinforced Red Bulls	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
601018	Reinforced Tarantula	2	86400,259200	0,0	1,1	0	0	t	0	0	0	0	2	04,06
601038	Viper Red Shadow	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
601068	Viper Red Kopasus	2	86400,604800,2592000	380,1900,5700	0,0,0	0	0	t	0	0	0	0	2	04,08,12
528004	Lotus medical kit	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
601007	D-fox	2	86400	0	1	0	0	t	0	0	0	0	2	04
601005	Viper Red	2	86400,259200,604800,2592000	0,600,1500,4500	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
601020	Reinforced D-fox	2	86400,259200,604800,2592000	350,0,1750,5250	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
601022	Reinforced Viper Red	2	86400,259200,604800,2592000	380,0,1900,5700	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
601026	Reinforced Combo D-fox	2	86400,604800,2592000	400,2000,6000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
601028	Reinforced Viper Red Combo	2	86400,604800,2592000	420,2500,6300	0,0,0	0	0	t	0	0	0	0	2	04,08,12
3400347	NameCard Easter2025  	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3110003		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
602008	Leopard	2	86400	0	1	0	0	t	0	0	0	0	2	04
602009	Hide	2	86400	0	1	0	0	t	0	0	0	0	2	04
602011	Chou	2	86400,259200,604800,2592000	300,0,1500,4500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
3200398	SPRAY Easter2025  	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200396	SPRAY Hilal  	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	06,08,12
800021	Frail-Skull Gold Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3110004		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
800026	Flame Mask  	2	86400,259200,604800,2592000	250,0,1000,3500	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
800027	Jester Bw Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
800130	Ukraine Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
800138	Frail Skull Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
800164	Raptr Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
800032	Pumpkin Mask  	2	259200	0	1	0	0	t	0	0	0	0	2	06
800191	Trojan Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
800207	PBSC Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
800216	PBIC2013 MASK  	2	2592000,5184000	3000,5400	0,0	0	0	f	0	0	0	0	2	12,26
800262	Unicorn Mask  	2	86400,259200,604800,2592000	250,0,750,2500	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
800283	4Game Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
800304	Spy Mask  	2	259200,2592000,5184000	0,2300,4140	1,0,0	0	0	f	0	0	0	0	2	06,12,26
800309	DFN Mask  	2	86400,604800,2592000	300,900,3000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
800311	Arena Normal Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
800314	Serpent Mask  	2	259200	0	1	0	0	f	0	0	0	0	2	06
800338	Phantom Mask  	2	86400,604800,2592000	150,450,1500	0,0,0	0	0	f	0	0	0	0	2	04,08,12
800152	Latin Ecuador  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
800142	Latin Chile  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
800257	Midnight Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800261	PBIC 2014 Mask  	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300019	UV Job Knight PER  	2	1	1	1	0	0	f	0	0	0	0	2	00
3200370	2023 U20 WC SPRAY  	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200366	WBC2023 SPRAY	2	259200,604800,2592000	93,189,675	0,0,0	0	0	f	0	0	0	0	2	06,08,12
103200	AUG A3 Bolivia	2	259200,604800,2592000	93,189,675	0,0,0	0	2	t	0	0	0	0	2	06,08,12
3200385	Spray Summer2024	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200001	 D-Fox Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200010	 Fabulous Red Bulls Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200044	 Dark Moon Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200072	 Evil Red Bulls Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200081	 Glass Bird Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200110	 Lighthouse Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200187	 Overcome COVID-19 Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200198	 Hygiene Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200221	 Halloween 2020 Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000073	Birds of Heaven Key Chain	2	259200,604800,2592000	200,300,1000	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400219	Birds of Heaven NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
800380	Phantom Mask  	2	86400,604800,2592000	300,1500,4500	0,0,0	0	0	f	0	0	0	0	2	04,08,12
1800056	Clear Clan Point	1	1	5000	0	0	0	f	0	0	0	0	2	51
1800120	Point Bomb Basic	1	1,3	400,1200	0,0	0	0	f	0	0	0	0	2	51,65
1800121	Point Bomb Premium	1	1,2,3	800,0,2400	0,1,0	0	0	f	0	0	0	0	2	51,64,65
3200002	 Red Bulls Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200003	 Tarantula Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200004	 Viper Red Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200005	 Hide Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
1800047	Change Name	1	1,3,5	5000,9000,0	0,0,1	0	0	t	0	0	0	0	2	51,65,52
1800051	Change Clan Name	1	1	6000	0	0	0	t	0	0	0	0	2	51
3200006	 Leopard Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200007	 Keen Eyes Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200008	 Acid Pol Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200009	 Pretty D-Fox Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200011	 Camper Viper Red Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200012	 Shocked Leopard Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200013	 OnFire Acid Pol Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200014	 Amazed Chou Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200015	 Shocked Tarantula Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200016	 Shy Keen Eyes Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200017	 Teary Rica Spray	2	86400,604800,2592000	0,0,0	1000,3000,10000	0	0	f	0	0	0	0	2	04,08,12
3200018	 LOL Hide Spray	2	86400,604800,2592000	0,0,0	1000,3000,10000	0	0	f	0	0	0	0	2	04,08,12
3200019	 Angry Acid Pol Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200020	 Dancing Red Bulls Spray	2	86400,604800,2592000	0,0,0	1000,3000,10000	0	0	f	0	0	0	0	2	04,08,12
3200021	 Smiley Sun Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200022	 Happy Weather Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200023	 Rushing Star Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200024	 Sleeping Moon Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200025	 Snow Cloud Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200026	 Lightning Cloud Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200027	 Rain Cloud Cloud Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200028	 Happy Umbrella Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200029	 CT-Force Female Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200030	 Free Rebel Female Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200031	 CT-Force male Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200032	 Free Rebel male Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200033	 Female Mechanic Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200034	 Female Construction worker Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200035	 Rose Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200036	 True Love Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200037	 Green Mint Wings Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200038	 Pink Wings Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200039	 Skull Paint	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200040	 Bone Free Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200041	 Bird Love Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200042	 Flower spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200043	 Symbols Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200045	 Sunny Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200046	 Clouds Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200047	 Frosty Clouds Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200048	 Dark Umbrella Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200049	 Rainbow Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200050	 Lightning Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200051	 Wow Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200052	 Go Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200053	 Nice Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200054	 Ok Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200056	 Wave Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200057	 Sunset Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200058	 Alps Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200059	 Whale Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200060	 Owl Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200061	 Taunting Viper Red Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200062	 Sweat Viper Red Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200063	 Surprised Viper Red Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200064	 Crying Viper Red Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200065	 Sigh Viper Red Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200066	 Silenced Viper Red Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200067	 Happy Viper Red Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200068	 Wicked Viper Red Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200069	 Angry Viper Red Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200070	 Sad Viper Red Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200071	 Dead Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200073	 High Five Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200074	 Flower Paint Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200075	 Dolphin Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200076	 Glass Feather Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200077	 Glass Deer Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200078	 Glass Bear Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200079	 Glass Earth Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200080	 Glass Island Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200082	 Acid Pol 2 Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200083	 Caiman Grey Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200084	 Chou Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200085	 D-Fox 2 Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200086	 Hide 2 Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200087	 Keen Eyes 2 Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200088	 Leopard 2 Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200089	 Red Bulls 2 Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200090	 Rica Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200091	 Tarantula 2 Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200092	 Viper Red 2 Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200093	 Wolf Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200094	 Flaming Bullet Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200095	 Pistol Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200096	 Bullet Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200097	 Thumb Down Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200098	 Eye Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200099	 Halloween Crow Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200100	 Halloween Ghost Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200101	 Halloween Tombstone Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200102	 Valentine's Gift Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200103	 X-MAS fairy spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200104	 X-MAS sox spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200105	 X-MAS Santa spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200106	 Boat Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200107	 Sakura Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200108	 Forythia Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200109	 Grassland Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200111	 Maple Tree Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200112	 X-MAS Snowman spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200113	 Night snow mountain spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200119	 Battle cup Viper Red	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200125	 Summer Viper Red Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200126	 Summer Hide Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200127	 Summer Red Bulls Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200128	 Summer Cayman Gray Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200129	 Battle Cup Wanted D-Fox Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200130	 Battle Cup Wanted Viper Red Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200131	 Battle Cup Wanted Hide Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200132	 Battle Cup Wanted Leopard Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200133	 Battle Cup Trophy Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200134	 Battle Cup skull Logo Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200138	 Spider Down Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200139	 Spider Side Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200140	 Spider Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200161	 Noble Vampire spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200162	 Vampire queen spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200163	 Hangul Day Ink Heart Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200164	 Hangul Day Black and White Flower Heart Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200165	 Hangul Day Red Flower Heart Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200179	 X-MAS2019 Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200181	 Cheese Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200182	 Happy New Year Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200184	 Poisonous Snake Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200185	 Death and skull spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200186	 Valentine bear spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200188	 Mermaid Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400001	 Flower NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400016	 Aurora NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400017	 Black and White Sky NameCard	2	604800,2592000	400,1200	0,0	0	0	f	0	0	0	0	2	08,12
3400018	 Fire NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400019	 Beast's eye NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400020	 Bullet in Flame NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400021	 Black Cloud NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400022	 Camouflage NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400023	 Black and White Camouflage NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400024	 Green Camouflage NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400025	 Digital Camouflage NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400026	 Yellow Camouflage NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400027	 Leafy Camouflage NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400028	 Desert Camouflage NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400029	 Purple Mondrian NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400030	 Blue Green Mondrian NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400031	 Green Mondrian NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400032	 Thuder NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400033	 Cute Rabbit NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400034	 Cute Bear NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400035	 Cute Kitty NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400036	 Red Heart NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400037	 Blue Heart NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400038	 Green Heart NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400039	 Digital Rainbow  NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400040	 Cute elephant NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400041	 Cute dog NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400042	 Ghost NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400043	 Bacteria Character NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400044	 Dust Character NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400045	 Fire Effect NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400046	 Light effect NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400047	 Firefly effect NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400048	 Pollen effect NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200224	 Red Bulls Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200225	 D-Fox Zoom-in Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200226	 Rock N Roll Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200227	 Skull Effect Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200228	 Laughing Hide Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200229	 Crow Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200230	 X-MAS 2020 Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200234	 Crying ViperRed Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200235	 Delighted Chou Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200236	 Shocked Leopard Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200237	 Shocked Tarantula Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200238	 Worried KeenEyes Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200239	 Furious Chou Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200240	 Crying Rica Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200253	 Valentine 2021 Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200263	 Valentine Tarantula Spray	2	604800,2592000	400,1000	0,0	0	0	f	0	0	0	0	2	08,12
3200264	 Valentine Chou Spray	2	604800,2592000	400,1000	0,0	0	0	f	0	0	0	0	2	08,12
3200271	 KESGAB Spray	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3200272	 Assassin Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200276	 Summer 2021 Spray	2	2592000	1500	0	0	0	f	0	0	0	0	2	12
3200278	 Gatot Kaca Spray	2	259200,604800,2592000	105,259,775	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400049	 Fireworks Effect NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400051	 Wolf NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400052	 Solo Matchmaking Platinum NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400053	 Solo Matchmaking Gold NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400054	 Magnetic Field NameCard for BattleCup	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400055	 Shield NameCard for Clan Match Making	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400056	 Trophy NameCard for Clan Match Making	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400057	 Clan Mark NameCard for Match Making	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400065	 Like Redbulls Name Card	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400066	 Like Hide Name Card	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400067	 Like NeonHeart Name Card	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400068	 Like Heart Name Card	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400070	 Spider Namecard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400085	 Vampire Namecard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400099	 Hangeul2019 NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400101	 Vampire Rica Namecard 	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400102	 Vampire Hide Namecard 	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400103	 Zombie Butcher D-fox Namecard	2	259200,604800,2592000	105,259,775	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400104	 Frankenstein Acid Pol Namecard	2	259200,604800,2592000	105,259,775	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400105	 X-MAS2019 NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400106	 Happy New Year NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400107	 Cheese NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400134	 Lovely valentine doll Namecard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400135	 Shy valentine doll Namecard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400145	 Mermaid NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400147	11th Anniversary Namecard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400148	 Hygiene NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400153	Adana Namecard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400154	Ankara Namecard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400155	Antalya Namecard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400159	Egypt Namecard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400169	 Vermilion Bird NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400170	 Halloween 2020 NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400171	 Crow NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400172	 X-MAS 2020 NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400174	Aquarius Namecard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400176	 Valentine 2021 NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400190	 Barong NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400191	 KESGAB NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400192	 Assassin NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400193	 Summer 2021 NameCard	2	2592000	2000	0	0	0	f	0	0	0	0	2	12
3400195	 Racing NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400196	 PBTW2021 NameCard	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3400215	 Gatot Kaca NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400216	 Black Tortoise NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3602092	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602093	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602094	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602095	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602096	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602097	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602098	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3602099	 Season Level	1	1	15	0	0	0	f	0	0	0	0	2	51
3400010	 Flag of Brazil	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400220	 Skull Bride NameCard	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
214016	Dual D-Eagle G E-Sport	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3400194	 Goat NameCard	2	259200,604800,2592000	93,189,675	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3600000	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600001	 Season Challenge Pass	1	1	10000	0	0	0	t	0	0	0	0	2	00
3600002	 Season Challenge Pass	1	1	16000	0	0	0	t	0	0	0	0	2	00
3600003	 Season Challenge Pass	1	1	16000	0	0	0	t	0	0	0	0	2	00
3600004	 Season Challenge Pass	1	1	16000	0	0	0	t	0	0	0	0	2	00
3000056	PBOC2020 Key Chain	2	259200,604800,2592000	93,189,675	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3200306	 Skull Bride Spray	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3300036	SPRAY Deadly Hydra PER  	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
202038	HK45 Halloween	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3300042	CartoonTarantula_PER	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3300043	PBIC2026_PER	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000155	ACC S Deadly Hydra Red  	2	2592000	0	1000	0	2	t	0	0	0	0	2	12
3000156	ACC S Deadly Hydra Blue  	2	2592000	0	1000	0	2	t	0	0	0	0	2	12
3000157	ACC S Deadly Hydra Green  	2	2592000	0	1000	0	2	t	0	0	0	0	2	12
116003	RPG7 Boss	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
116001	RPG7 Outpost	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301022	Arrow	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411023	Arrow_Flashbang	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411022	Arrow_Grenade	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411020	Arrow_Smoke	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411021	Arrow_WPSmoke	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
103205	AUG_A3_Emblem-Chile	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301039	BallisticKnife_GRS_I3S	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301020	BallisticKnife_I3S	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301116	BallisticKnife_SPY-Deluxe_I3S	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
5009001	C4	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
135001	Cerberus_Dual	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301061	ChineseCleaver_Seized	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301062	ChineseCleaver_Seized_DUMMY	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119001	DinoRaptorBite	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
119002	DinoRaptorScratch	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
119003	DinoTRexBite	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
301078	FangBlade_PBNC6	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411008	GrenadeShell_AK_FC	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411013	GrenadeShell_AK_FC_Flame	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411019	GrenadeShell_AK_FC_P	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411002	GrenadeShell_Boss	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
103028	FGS_AUG_A3_Sarada	2	86400,604800,2592000	0,0,0	100,300,1000	0	1	t	0	0	0	0	2	04,08,12
411026	GrenadeShell_EVO3	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411027	GrenadeShell_EVO3_Gold	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411007	GrenadeShell_FAMAS_G2_M203	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411014	GrenadeShell_GL_06	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411025	GrenadeShell_GL_06_CNY2015	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411011	GrenadeShell_HK69	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411015	GrenadeShell_K201	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411006	GrenadeShell_M4_SR16_FC	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411005	GrenadeShell_M4_SR16_LV3	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411012	GrenadeShell_M79	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411024	GrenadeShell_MGL_32	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411009	GrenadeShell_POISON	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411017	GrenadeShell_SCAR-L_FC	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411028	GrenadeShell_SCAR-L_FC_PBNC2015_US	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301031	Hak_D_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301003	Hak_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301029	Hak_EV_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301030	Hak_GW_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301045	Hak_Reload_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301032	Hak_Silver_D_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301010	Hak_Silver_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
103047	K-2_IN_MODE	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411004	RPG7Shell	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411003	RPG7ShellForDino	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411016	RPG7ShellForMode	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
202009	K5_Dual_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
104053	KrissSuperV_Batik_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
104048	KrissSuperV_Batik_Dummy_D	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118001	KrissSuperV_Dual	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118024	KrissSuperV_Dual_4th_Anniversary	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118068	KrissSuperV_Dual_Basketball	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118012	KrissSuperV_Dual_Batik	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118015	KrissSuperV_Dual_Batik_D	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118010	KrissSuperV_Dual_Black	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118022	KrissSuperV_Dual_Black_P	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118035	KrissSuperV_Dual_Brazuca	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118036	KrissSuperV_Dual_Champion	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118047	KrissSuperV_Dual_CNY-2015	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118046	KrissSuperV_Dual_CoupleBreaker	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
118003	KrissSuperV_Dual_D	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118062	KrissSuperV_Dual_DarkDays	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118073	KrissSuperV_Dual_DFN	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118014	KrissSuperV_Dual_Esports	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118018	KrissSuperV_Dual_EV	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118058	KrissSuperV_Dual_Flame	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118041	KrissSuperV_Dual_G_ESports	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118002	KrissSuperV_Dual_Gold	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118020	KrissSuperV_Dual_GRS	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118021	KrissSuperV_Dual_GSL	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118031	KrissSuperV_Dual_GSL2014	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118071	KrissSuperV_Dual_Halloween	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118055	KrissSuperV_Dual_Harimau	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118017	KrissSuperV_Dual_IC	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118030	KrissSuperV_Dual_Inferno	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118061	KrissSuperV_Dual_Mech	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118032	KrissSuperV_Dual_Midnight	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118038	KrissSuperV_Dual_Midnight_NonLogo	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118077	KrissSuperV_Dual_Monkey	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118049	KrissSuperV_Dual_NEWBORN_2015	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118072	KrissSuperV_Dual_Obsidian	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118052	KrissSuperV_Dual_Ongame	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118025	KrissSuperV_Dual_PBIC2013	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118064	KrissSuperV_Dual_PBIC2015	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118059	KrissSuperV_Dual_PBNC2015	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118051	KrissSuperV_Dual_PBNC6	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118040	KrissSuperV_Dual_PBSC2014	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118060	KrissSuperV_Dual_PBTC2015	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118019	KrissSuperV_Dual_PBTN	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118039	KrissSuperV_Dual_PC_Cafe	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118029	KrissSuperV_Dual_R	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118053	KrissSuperV_Dual_Redemption	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118067	KrissSuperV_Dual_Sheep	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118026	KrissSuperV_Dual_SILENCE	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118070	KrissSuperV_Dual_Steam	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118054	KrissSuperV_Dual_Summer	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118042	KrissSuperV_Dual_Toy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118027	KrissSuperV_Dual_Turkey	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118016	KrissSuperV_Dual_Vector	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118037	KrissSuperV_Dual_WOE	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118045	KrissSuperV_Dual_Xmas	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118075	KrissSuperV_Dual_Xmas2015	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
104202	KrissSuperV_Flame_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
104028	KrissSuperV_Gold_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
104084	KrissSuperV_GRS_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301036	M-7_BallisticKnife	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301117	M-7_BallisticKnife_DELUXE	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301118	M-7_BallisticKnife_SPY	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301033	M-7_MiniAxe	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301034	M-7_MiniAxe_D	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301035	M-7_MiniAxe_EV	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301091	Madness_Death_Scythe	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
301085	Madness_M-7	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
104233	OA93_Cobra_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118033	OA93_Dual	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118069	OA93_Dual_Basketball	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118065	OA93_Dual_Cobra	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118074	OA93_Dual_DFN	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118034	OA93_Dual_Gold	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118050	OA93_Dual_GSL2015	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118056	OA93_Dual_Independence	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118066	OA93_Dual_Medical	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118063	OA93_Dual_PBNC2015_US	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118057	OA93_Dual_PBST2015	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118043	OA93_Dual_Q	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118044	OA93_Dual_Xmas	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
118076	OA93_Dual_Xmas2015	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
104229	OA93_Medical_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
104252	OA93_Xmas2015_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
104166	OA93_Xmax_Dummy	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
213005	P99-Hak_CIC_EV	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
105025	SSG69_IN_MODE	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119010	DinoAcidBite	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119011	DinoAcidExplosion	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119021	DinoAcidVulcanBite	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119022	DinoAcidVulcanExplosion	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119015	DinoCCAcidBite	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119016	DinoCCAcidExplosion	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119017	DinoCCRaptorBite	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119018	DinoCCRaptorScratch	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119019	DinoCCStingBite	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119020	DinoCCStingSpit	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119013	DinoEliteHowl	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119012	DinoEliteScratch	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119023	DinoRaptorMercuryBite	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119024	DinoRaptorMercuryScratch	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119014	DinoStingBite	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119007	DinoStingBreath	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119025	DinoStingMarsBite	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119026	DinoStingMarsSpit	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119006	DinoStingSpit	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119008	DinoTankButt	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
119009	DinoTankCrash	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
411001	GrenadeShell	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
202025	Hk45	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
412003	MissionSentrygunTrigger	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
412002	MissionTrigger	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
602060	Hide_Madness	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
602061	Leopard_Madness	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
602058	SWAT_Female_Madness	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
602059	SWAT_Male_Madness	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000163	ACC_S_AeroStrikeCorps_Red	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000164	ACC_S_AeroStrikeCorps_Yellow	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000095	ACC_S_2022WorldCup_Maroon	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000096	ACC_S_2022WorldCup_Qatar	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000094	ACC_S_2022WorldCup_White	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000150	ACC_S_Butterfly_Blue	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000148	ACC_S_Butterfly_Purple	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000149	ACC_S_Butterfly_Yellow	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000079	ACC_S_Ddakji_Blue	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000080	ACC_S_Ddakji_Green	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000078	ACC_S_Ddakji_Red	2	259200,604800,2592000	150,300,1000	0,0,0	0	0	f	0	0	0	0	2	06,08,12
3000099	ACC_S_Archer_Blue	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000097	ACC_S_Archer_Red	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000098	ACC_S_Archer_Yellow	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000083	ACC_S_Lotus	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000117	ACC_S_PBIC2024_Neon_Blue	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000115	ACC_S_PBIC2024_Neon_Red	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000116	ACC_S_PBIC2024_Neon_Yellow	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000175	ACC_S_PBIC2026_Blue	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000176	ACC_S_PBIC2026_Green	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000086	ACC_S_Berserker_Blue	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000177	ACC_S_PBIC2026_Red	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000174	ACC_S_PBNC2025	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000158	ACC_S_Popcorn	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000178	ACC_S_Rappel_Tarantula	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000166	ACC_S_Reformatio2024	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000173	ACC_S_Snowfall_Sovereign_Blue	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000172	ACC_S_Snowfall_Sovereign_Green	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000171	ACC_S_Snowfall_Sovereign_Red	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000182	ACC_S_Pbis_GoldTooth	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000181	ACC_S_Pbis_Tooth	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000142	ACC_S_Rudolph_Cookie	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000168	ACC_S_Halloween2025_Red	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000169	ACC_S_Halloween2025_Yellow	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000179	ACC_S_PBST26	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000170	ACC_S_Halloween2025_Green	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000167	ACC_S_TheerathonFive2024	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000092	ACC_S_Whale_Blue	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000093	ACC_S_Whale_Camouflage	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000091	ACC_S_Whale_Pink	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000185	ACC_S_WildArena_Blue	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000184	ACC_S_WildArena_Green	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000183	ACC_S_WildArena_Red	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000162	ACC_S_Wildcats	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000058	ACC_T_GMCLAN	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000143	ACC_S_Snowman_Cookie	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000165	ACC_S_AeroStrikeCorps_Blue	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000180	ACC_S_Hieroglyph	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3000141	ACC_S_Santa_Cookie	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
800203	A_F_Jason_White_EV	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700360	A_H_Zombie	2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400131	NameCard_4Q_KingdomofBlood	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200287	ID_KukiraKerasTaunyaKertas	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200274	UV_BC_Chiroptera	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
1500505		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1500514		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1500515		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1500516		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1500517		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1500518		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1500519		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1500520		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1500521		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1800094		2	1	750	0	0	0	f	0	0	0	0	2	51
1800510		2	1	750	0	0	0	f	0	0	0	0	2	51
1800752		2	1,2	600,0	0,1	0	0	f	0	0	0	0	2	51,64
1800753		2	1,2	600,0	0,1	0	0	f	0	0	0	0	2	51,64
1800837		2	1,2,3	1200,0,3450	0,1,0	0	0	f	0	0	0	0	2	51,64,65
1800838		2	1,2,3	700,0,1700	0,1,0	0	0	f	0	0	0	0	2	51,64,65
1800839		2	1,3	700,1850	0,0	0	0	f	0	0	0	0	2	51,65
1800866		2	1,2,5,10	950,0,4230,7650	0,1,0,0	0	0	f	0	0	0	0	2	51,64,52,54
1800875		2	1,2,3	1000,0,2700	0,1,0	0	0	f	0	0	0	0	2	51,64,65
1800896		2	1,2,3	400,0,0	0,1,1	0	0	f	0	0	0	0	2	51,64,65
1800903		2	1,3	1450,3480	0,0	0	0	f	0	0	0	0	2	51,65
1800904		2	1,3	1000,2700	0,0	0	0	f	0	0	0	0	2	51,65
1800961		2	1,3	1100,2900	0,0	0	0	f	0	0	0	0	2	51,65
1800962		2	1,3	850,2100	0,0	0	0	f	0	0	0	0	2	51,65
1800967		2	1,3	1000,2700	0,0	0	0	f	0	0	0	0	2	51,65
1800988		2	1,3	1400,3750	0,0	0	0	f	0	0	0	0	2	51,65
1800997		2	1,3	1400,3750	0,0	0	0	f	0	0	0	0	2	51,65
1800998		2	1,2	0,0	0,0	0	0	f	0	0	0	0	2	51,64
1801017		2	1,3	2500,6750	0,0	0	0	f	0	0	0	0	2	51,65
1801039		2	1,3	1500,3600	0,0	0	0	f	0	0	0	0	2	51,65
1801044		2	1,3	1500,4450	0,0	0	0	f	0	0	0	0	2	51,65
1801051		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1801052		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1801053		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1801084		2	1,3	1300,3300	0,0	0	0	f	0	0	0	0	2	51,65
1801141		2	1,3	1100,2950	0,0	0	0	f	0	0	0	0	2	51,65
1801142		2	1,3	1600,4200	0,0	0	0	f	0	0	0	0	2	51,65
1801149		2	1,3	1100,2950	0,0	0	0	f	0	0	0	0	2	51,65
1801150		2	1,3	3870,9680	0,0	0	0	f	0	0	0	0	2	51,65
1801154		2	1,3	4000,12000	0,0	0	0	f	0	0	0	0	2	51,65
1801155		2	1,3,5,10	1400,4185,5830,9770	0,0,0,0	0	0	f	0	0	0	0	2	51,65,52,54
1801163		2	1,3	1660,4980	0,0	0	0	f	0	0	0	0	2	51,65
1801164		2	1,3	3900,11700	0,0	0	0	f	0	0	0	0	2	51,65
1801177		2	1,3,5,10	1500,3825,7050,13500	0,0,0,0	0	0	f	0	0	0	0	2	51,65,52,54
1801178		2	1,3	1540,4620	0,0	0	0	f	0	0	0	0	2	51,65
1801185		2	1,3,5	1480,4210,6630	0,0,0	0	0	f	0	0	0	0	2	51,65,52
1801186		2	1,3	1050,2965	0,0	0	0	f	0	0	0	0	2	51,65
1801195		2	1,3,5,7	1420,4740,5940,0	0,0,0,1	0	0	f	0	0	0	0	2	51,65,52,67
1801196		2	1,3	1415,4020	0,0	0	0	f	0	0	0	0	2	51,65
1801206		2	1,3,5,10	1445,4335,6800,13000	0,0,0,0	0	0	f	0	0	0	0	2	51,65,52,54
1801215		2	1,3	1480,4440	0,0	0	0	f	0	0	0	0	2	51,65
1801216		2	1,3	1500,4500	0,0	0	0	f	0	0	0	0	2	51,65
1801234		2	1,3,5	3600,9000,19570	0,0,0	0	0	f	0	0	0	0	2	51,65,52
1801246		2	1,3,5	1650,4700,7300	0,0,0	0	0	f	0	0	0	0	2	51,65,52
1801262		2	1,3	1600,4300	0,0	0	0	f	0	0	0	0	2	51,65
1801263		2	1,3	1590,4200	0,0	0	0	f	0	0	0	0	2	51,65
1801264		2	1,3	1460,3870	0,0	0	0	f	0	0	0	0	2	51,65
1801265		2	1,3	585,1570	0,0	0	0	f	0	0	0	0	2	51,65
1801270		2	1,3	550,1470	0,0	0	0	f	0	0	0	0	2	51,65
1801271		2	1,2,3	1580,0,4200	0,1,0	0	0	f	0	0	0	0	2	51,64,65
1801272		2	1,2,3	1580,0,4200	0,1,0	0	0	f	0	0	0	0	2	51,64,65
1801294		2	1,3	1645,4380	0,0	0	0	f	0	0	0	0	2	51,65
1801295		2	1,3	1630,4340	0,0	0	0	f	0	0	0	0	2	51,65
1801298		2	1,3	1650,4350	0,0	0	0	f	0	0	0	0	2	51,65
1801299		2	1,3	1650,4350	0,0	0	0	f	0	0	0	0	2	51,65
1801307		2	1,3	1600,4300	0,0	0	0	f	0	0	0	0	2	51,65
1801308		2	1,3	1600,4300	0,0	0	0	f	0	0	0	0	2	51,65
1801309		2	1,3	1550,4150	0,0	0	0	f	0	0	0	0	2	51,65
1801310		2	1,3	1550,4150	0,0	0	0	f	0	0	0	0	2	51,65
1801327		2	1,3	1610,4300	0,0	0	0	f	0	0	0	0	2	51,65
1801328		2	1,3	1610,4300	0,0	0	0	f	0	0	0	0	2	51,65
1801340		2	1,3	1650,4400	0,0	0	0	f	0	0	0	0	2	51,65
1801341		2	1,3	1650,4400	0,0	0	0	f	0	0	0	0	2	51,65
1801342		2	1,3	1500,4000	0,0	0	0	f	0	0	0	0	2	51,65
1801343		2	1,3	1500,4000	0,0	0	0	f	0	0	0	0	2	51,65
1801405		2	1,3	1000,2700	0,0	0	0	f	0	0	0	0	2	51,65
1801406		2	1,3	1000,2700	0,0	0	0	f	0	0	0	0	2	51,65
1801407		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1801428		2	1,3,5	1100,3300,3500	0,0,0	0	0	f	0	0	0	0	2	51,65,52
1801429		2	1,3	1220,3250	0,0	0	0	f	0	0	0	0	2	51,65
1801446		2	1,3	880,2220	0,0	0	0	f	0	0	0	0	2	51,65
1801447		2	1,3	880,2220	0,0	0	0	f	0	0	0	0	2	51,65
1801448		2	1,3	1090,2910	0,0	0	0	f	0	0	0	0	2	51,65
1801479		2	1,3	1000,2700	0,0	0	0	f	0	0	0	0	2	51,65
1801480		2	1,3	1000,2700	0,0	0	0	f	0	0	0	0	2	51,65
1801481		2	1,3	1050,2800	0,0	0	0	f	0	0	0	0	2	51,65
1801482		2	1,3	1050,2800	0,0	0	0	f	0	0	0	0	2	51,65
1801498		2	1,3,5	720,1920,2800	0,0,0	0	0	f	0	0	0	0	2	51,65,52
1801499		2	1,3	780,2080	0,0	0	0	f	0	0	0	0	2	51,65
1801523		2	1,3	250,700	0,0	0	0	f	0	0	0	0	2	51,65
1801533		2	1,3,5,10	1140,3040,5360,10260	0,0,0,0	0	0	f	0	0	0	0	2	51,65,52,54
1801534		2	1,3,5	1200,3150,4800	0,0,0	0	0	f	0	0	0	0	2	51,65,52
1801569		2	1,3	840,2240	0,0	0	0	f	0	0	0	0	2	51,65
1801570		2	1,3	820,2180	0,0	0	0	f	0	0	0	0	2	51,65
1801591		2	1,3	1250,3350	0,0	0	0	f	0	0	0	0	2	51,65
1801592		2	1,3	1140,3040	0,0	0	0	f	0	0	0	0	2	51,65
1801593		2	1,3	1000,2650	0,0	0	0	f	0	0	0	0	2	51,65
1801615		2	1,3,5,10	1050,2955,4700,8490	0,0,0,0	0	0	f	0	0	0	0	2	51,65,52,54
1801616		2	1,3	1110,2955	0,0	0	0	f	0	0	0	0	2	51,65
1801617		2	1,3,5,10	1250,3000,6000,11250	0,0,0,0	0	0	f	0	0	0	0	2	51,65,52,54
1801652		2	1,3	1120,3000	0,0	0	0	f	0	0	0	0	2	51,65
1801653		2	1,3	1150,3000	0,0	0	0	f	0	0	0	0	2	51,65
1801654		2	1,3	1140,3050	0,0	0	0	f	0	0	0	0	2	51,65
1801701		2	1,3	1150,3070	0,0	0	0	f	0	0	0	0	2	51,65
1801702		2	1,3,5,10	1110,3100,4950,8950	0,0,0,0	0	0	f	0	0	0	0	2	51,65,52,54
1801703		2	1,3	1050,2800	0,0	0	0	f	0	0	0	0	2	51,65
1801709		2	1,3	300,800	0,0	0	0	f	0	0	0	0	2	51,65
1801710		2	1,3	1200,3200	0,0	0	0	f	0	0	0	0	2	51,65
1801711		2	1,3	1020,2720	0,0	0	0	f	0	0	0	0	2	51,65
1801712		2	1,3,10	1100,3000,9900	0,0,0	0	0	f	0	0	0	0	2	51,65,54
1801738		2	1,3	1150,3100	0,0	0	0	f	0	0	0	0	2	51,65
1801739		2	1,3	1000,2700	0,0	0	0	f	0	0	0	0	2	51,65
1801740		2	1,3	1100,2950	0,0	0	0	f	0	0	0	0	2	51,65
1801767		2	1,3	1100,2940	0,0	0	0	f	0	0	0	0	2	51,65
1801769		2	1,3	920,2450	0,0	0	0	f	0	0	0	0	2	51,65
1801792		2	1,3	1550,4100	0,0	0	0	f	0	0	0	0	2	51,65
1801796		2	1,5	0,0	1000,3000	0	0	f	0	0	0	0	2	51,52
1801803		2	1,3	1100,3000	0,0	0	0	f	0	0	0	0	2	51,65
1801804		2	1,3	1100,3000	0,0	0	0	f	0	0	0	0	2	51,65
1801831		2	1,3,5,10	1060,2700,4740,8570	0,0,0,0	0	0	f	0	0	0	0	2	51,65,52,54
1801832		2	1,3	1080,2900	0,0	0	0	f	0	0	0	0	2	51,65
1801836		2	1,3	1150,3080	0,0	0	0	f	0	0	0	0	2	51,65
1801837		2	1,3	1100,2790	0,0	0	0	f	0	0	0	0	2	51,65
1801873		2	1,3	1270,3400	0,0	0	0	f	0	0	0	0	2	51,65
1801874		2	1,3	1150,3000	0,0	0	0	f	0	0	0	0	2	51,65
1801884		2	1,3,11	1000,3000,10000	0,0,0	0	0	f	0	0	0	0	2	51,65,55
1801885		2	1	400	0	0	0	f	0	0	0	0	2	51
1801893		2	2,3,10,13	800,1200,4000,5200	0,0,0,0	0	0	f	0	0	0	0	2	64,65,54,72
1801909		2	1	1200	0	0	0	f	0	0	0	0	2	51
1801910		2	1	1100	0	0	0	f	0	0	0	0	2	51
1801922		2	1	1200	0	0	0	f	0	0	0	0	2	51
1801923		2	1	1100	0	0	0	f	0	0	0	0	2	51
1801943		2	1,2,3,5	0,0,0,0	0,0,0,0	0	0	f	0	0	0	0	2	51,64,65,52
1801944		2	1,10	900,8100	0,0	0	0	f	0	0	0	0	2	51,54
1801976		2	1	1100	0	0	0	f	0	0	0	0	2	51
1801977		2	1,5,10	1350,6400,12150	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802009		2	1	1100	0	0	0	f	0	0	0	0	2	51
1802010		2	1	4000	0	0	0	f	0	0	0	0	2	51
1802021		2	1	1000	0	0	0	f	0	0	0	0	2	51
1802022		2	1	1000	0	0	0	f	0	0	0	0	2	51
1802043		2	1,5,10	3800,17055,30600	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802044		2	1	1100	0	0	0	f	0	0	0	0	2	51
1802049		2	1	1100	0	0	0	f	0	0	0	0	2	51
1802050		2	1	1000	0	0	0	f	0	0	0	0	2	51
1802064		2	1,3,5	1200,3400,4800	0,0,0	0	0	f	0	0	0	0	2	51,65,52
1802065		2	1,3	1250,3300	0,0	0	0	f	0	0	0	0	2	51,65
1802075		2	1,3	1180,3100	0,0	0	0	f	0	0	0	0	2	51,65
1802076		2	1,3	1300,3400	0,0	0	0	f	0	0	0	0	2	51,65
1802096		2	1	3500	0	0	0	f	0	0	0	0	2	51
1802098		2	1,3	1300,3400	0,0	0	0	f	0	0	0	0	2	51,65
1802135		2	1,3	1100,3000	0,0	0	0	f	0	0	0	0	2	51,65
1802136		2	1,3	1300,3400	0,0	0	0	f	0	0	0	0	2	51,65
1802160		2	1	1000	0	0	0	f	0	0	0	0	2	51
1802161		2	1	1100	0	0	0	f	0	0	0	0	2	51
1802189		2	1	1200	0	0	0	f	0	0	0	0	2	51
1802190		2	1	1100	0	0	0	f	0	0	0	0	2	51
1802204		2	1	1100	0	0	0	f	0	0	0	0	2	51
1802205		2	1,5,10	1100,4910,9900	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802239		2	1	1000	0	0	0	f	0	0	0	0	2	51
1802240		2	1	1000	0	0	0	f	0	0	0	0	2	51
1802265		2	1,3,5	1200,3200,4800	0,0,0	0	0	f	0	0	0	0	2	51,65,52
1802267		2	1	1100	0	0	0	f	0	0	0	0	2	51
1802284		2	1,3,10,11	1200,3600,10000,12000	0,0,0,0	0	0	f	0	0	0	0	2	51,65,54,55
1802285		2	1,5,10	1000,4700,9000	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802334		2	1,5,10	1330,5655,9450	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802335		2	1	1100	0	0	0	f	0	0	0	0	2	51
1802366		2	1,5,10	1250,5875,11250	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802367		2	1,5,10	1100,5170,9900	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802391		2	1,5,10	1200,5600,10800	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802431		2	1,5,10	1200,5640,10800	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802432		2	1,5,10	1350,6400,12150	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802450		2	1,5,10	1100,5170,9900	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802451		2	1,5,10	1200,5640,10800	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802470		2	1,5,10	1100,5170,9900	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802471		2	1,5,10	1100,5170,9900	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802496		2	1,5,10	1100,5170,9900	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802497		2	1,5,10	1200,5640,10800	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802527		2	1,5,10	1200,5640,10800	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802528		2	1,5,10	1000,4700,9000	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802554		2	1,5,10	1100,5170,9900	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802555		2	1,5,10	1250,5875,11250	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802594		2	1,5,10	1200,5640,10800	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802596		2	1,5,10	1050,4950,9450	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802602		2	1,5,10	1250,5875,11250	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802603		2	1,5,10	1200,4800,10800	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802636		2	1,5,10	1400,6550,12600	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802637		2	1,5,10	1400,6580,12600	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802638		2	1,5,10	1500,7050,13500	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802648		2	1,5,10	700,3300,6300	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802697		2	1	0	0	0	0	f	0	0	0	0	2	51
1802714		2	1,5,10	1100,5170,9900	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802745		2	1	5000	0	0	0	f	0	0	0	0	2	51
1802785		2	1,5,10	1100,5150,9900	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802787		2	1	0	0	0	0	f	0	0	0	0	2	51
1802799		2	1	5300	0	0	0	f	0	0	0	0	2	51
1802814		2	1,3,5	4800,14250,22500	0,0,0	0	0	f	0	0	0	0	2	51,65,52
1802815		2	1,3,5	4700,14000,22000	0,0,0	0	0	f	0	0	0	0	2	51,65,52
1802890		2	1,5,10	1250,5875,11250	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802891		2	1	3000	0	0	0	f	0	0	0	0	2	51
1802954		2	1,5,10	1000,4700,9000	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802955		2	1,5,10	1050,4935,9450	0,0,0	0	0	f	0	0	0	0	2	51,52,54
1802997		2	1	1000	0	0	0	f	0	0	0	0	2	51
3000186		2	2592000	1500	0	0	0	f	0	0	0	0	2	12
3111001		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3111002		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3111003		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3111004		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3111005		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3111006		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3112001		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3112002		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3112003		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3112004		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3113001		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3113002		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3113003		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3113004		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3113005		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3113006		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3113007		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3113008		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200411		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200412		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200413		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200414		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200415		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200416		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200417		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200418		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200419		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200420		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200421		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200422		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200423		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200424		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200425		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200426		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200427		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200428		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200429		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3200430		2	2592000	1500	0	0	0	f	0	0	0	0	2	12
3200431		2	2592000	2000	0	0	0	f	0	0	0	0	2	12
3300044		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3300045		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400364		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400365		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400366		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400367		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400368		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400369		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
3400370		2	2592000	1500	0	0	0	f	0	0	0	0	2	12
3400371		2	2592000	2000	0	0	0	f	0	0	0	0	2	12
3600005		2	1	16000	0	0	0	f	0	0	0	0	2	00
3601005		2	1	2000	0	0	0	f	0	0	0	0	2	51
3604005		2	1	0	1	0	0	f	0	0	0	0	2	51
3604006		2	1	0	1	0	0	f	0	0	0	0	2	51
3604007		2	1	0	1	0	0	f	0	0	0	0	2	51
3604020		2	1	0	1	0	0	f	0	0	0	0	2	51
3604021		2	1	0	1	0	0	f	0	0	0	0	2	51
3604022		2	1	0	1	0	0	f	0	0	0	0	2	51
3605001		2	1	0	10	0	0	f	0	0	0	0	2	51
3700500		2	1	40000	0	0	0	f	0	0	0	0	2	51
4000001		2	1	16000	0	0	0	f	0	0	0	0	2	51
4000002		2	1	16000	0	0	0	f	0	0	0	0	2	51
4000003		2	1	16000	0	0	0	f	0	0	0	0	2	51
4000004		2	1	12000	0	0	0	f	0	0	0	0	2	51
4000005		2	1	0	0	0	0	f	0	0	0	0	2	51
4000006		2	1	0	0	0	0	f	0	0	0	0	2	51
4000007		2	1	0	0	0	0	f	0	0	0	0	2	51
4000008		2	1	0	0	0	0	f	0	0	0	0	2	51
4000009		2	1	0	0	0	0	f	0	0	0	0	2	51
4000010		2	1	0	0	0	0	f	0	0	0	0	2	51
4000011		2	1	0	0	0	0	f	0	0	0	0	2	51
4000012		2	1	0	0	0	0	f	0	0	0	0	2	51
4000013		2	1	0	0	0	0	f	0	0	0	0	2	51
4000014		2	1	0	0	0	0	f	0	0	0	0	2	51
4000015		2	1	0	0	0	0	f	0	0	0	0	2	51
4000016		2	1	0	0	0	0	f	0	0	0	0	2	51
4000017		2	1	0	0	0	0	f	0	0	0	0	2	51
4000018		2	1	0	0	0	0	f	0	0	0	0	2	51
4000019		2	1	0	0	0	0	f	0	0	0	0	2	51
4000020		2	1	0	0	0	0	f	0	0	0	0	2	51
4100055		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100056		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100057		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100058		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100059		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100060		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100061		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100062		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100063		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100064		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100065		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100066		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100067		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100068		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100069		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100070		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100071		2	2592000	2000	0	0	0	f	0	0	0	0	2	12
4100072		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100073		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4100074		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120003		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120004		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120005		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120006		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120007		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120008		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120009		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120010		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120011		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120012		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120013		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120014		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120015		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120016		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
4120017		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
9100001		2	1,5	1200,4800	0,0	0	0	f	0	0	0	0	2	51,52
9100002		2	1,5	4000,4800	0,0	0	0	f	0	0	0	0	2	51,52
9100003		2	1,5,10	1300,6000,11700	0,0,0	0	0	f	0	0	0	0	2	51,52,54
9100004		2	1,5,6,10	700,4500,3500,5600	0,0,0,0	0	0	f	0	0	0	0	2	51,52,53,54
9100005		2	1,5,6,10	700,4500,3500,5600	0,0,0,0	0	0	f	0	0	0	0	2	51,52,53,54
9100006		2	1,5,6,10	700,11500,3500,5600	0,0,0,0	0	0	f	0	0	0	0	2	51,52,53,54
9100007		2	1,5,6,10	700,11500,3500,5600	0,0,0,0	0	0	f	0	0	0	0	2	51,52,53,54
9100008		2	1,5,6,10	700,4500,3500,5600	0,0,0,0	0	0	f	0	0	0	0	2	51,52,53,54
9100009		2	1,5,6,10	700,4500,3500,5600	0,0,0,0	0	0	f	0	0	0	0	2	51,52,53,54
9100010		2	1,5,6,10	700,11500,3500,5600	0,0,0,0	0	0	f	0	0	0	0	2	51,52,53,54
9100011		2	1,5,6,10	700,11500,3500,5600	0,0,0,0	0	0	f	0	0	0	0	2	51,52,53,54
9100012		2	1,6,10	700,3500,5600	0,0,0	0	0	f	0	0	0	0	2	51,53,54
9100013		2	1,6,10	900,4500,7200	0,0,0	0	0	f	0	0	0	0	2	51,53,54
9100014		2	1,6,10	900,4500,7200	0,0,0	0	0	f	0	0	0	0	2	51,53,54
9100015		2	1,6,10	900,4500,7200	0,0,0	0	0	f	0	0	0	0	2	51,53,54
9100016		2	1	4000	0	0	0	f	0	0	0	0	2	51
9100017		2	1	4000	0	0	0	f	0	0	0	0	2	51
9100018		2	1,10	0,0	2000,20000	0	0	f	0	0	0	0	2	51,54
9100019		2	1,5	900,4000	0,0	0	0	f	0	0	0	0	2	51,52
9100020		2	10	9000	0	0	0	f	0	0	0	0	2	54
9100021		2	1,10	1200,10800	0,0	0	0	f	0	0	0	0	2	51,54
9100022		2	1,10	1100,9900	0,0	0	0	f	0	0	0	0	2	51,54
9100023		2	1,6,10	1200,6000,9600	0,0,0	0	0	f	0	0	0	0	2	51,53,54
9100024		2	1	3000	0	0	0	f	0	0	0	0	2	51
9100025		2	1	3000	0	0	0	f	0	0	0	0	2	51
9100026		2	1	4000	0	0	0	f	0	0	0	0	2	51
9100027		2	1,10	1200,10800	0,0	0	0	f	0	0	0	0	2	51,54
9100028		2	1,10	1100,9900	0,0	0	0	f	0	0	0	0	2	51,54
9100029		2	1	4000	0	0	0	f	0	0	0	0	2	51
9100030		2	1	3000	0	0	0	f	0	0	0	0	2	51
9100031		2	1	3000	0	0	0	f	0	0	0	0	2	51
9100032		2	1	4000	0	0	0	f	0	0	0	0	2	51
9100033		2	1	2000	0	0	0	f	0	0	0	0	2	51
9100034		2	1	2000	0	0	0	f	0	0	0	0	2	51
9100035		2	1	3120	0	0	0	f	0	0	0	0	2	51
9100036		2	1	3500	0	0	0	f	0	0	0	0	2	51
9100037		2	1	4000	0	0	0	f	0	0	0	0	2	51
9100038		2	1,6,10	1500,7500,12000	0,0,0	0	0	f	0	0	0	0	2	51,53,54
9100039		2	1	2500	0	0	0	f	0	0	0	0	2	51
9100040		2	1,6,10	1500,7500,12000	0,0,0	0	0	f	0	0	0	0	2	51,53,54
9100041		2	1,6,10	1500,7500,12000	0,0,0	0	0	f	0	0	0	0	2	51,53,54
9100042		2	1,5,10	1500,7500,15000	0,0,0	0	0	f	0	0	0	0	2	51,52,54
9100043		2	1,6,10	1000,6000,10000	0,0,0	0	0	f	0	0	0	0	2	51,53,54
1600169		2	100	1000	0	0	0	f	0	0	0	0	2	01
9100044		2	1,6,10	1300,6500,10400	0,0,0	0	0	f	0	0	0	0	2	51,53,54
9100045		2	1	800	0	0	0	f	0	0	0	0	2	51
9100046		2	1,10	1700,15300	0,0	0	0	f	0	0	0	0	2	51,54
9100047		2	1,6,10	1300,6500,10400	0,0,0	0	0	f	0	0	0	0	2	51,53,54
9100048		2	1,6,10	1200,7200,12000	0,0,0	0	0	f	0	0	0	0	2	51,53,54
9101001		2	1,4	4500,8000	0,0	0	0	f	0	0	0	0	2	51,70
9101002		2	1,4	4500,8000	0,0	0	0	f	0	0	0	0	2	51,70
9101003		2	1,4	4500,8000	0,0	0	0	f	0	0	0	0	2	51,70
9101004		2	1,4	5400,14800	0,0	0	0	f	0	0	0	0	2	51,70
9101005		2	1	14400	0	0	0	f	0	0	0	0	2	51
9101006		2	1	14000	0	0	0	f	0	0	0	0	2	51
9101007		2	1	20000	0	0	0	f	0	0	0	0	2	51
9101008		2	1	5200	0	0	0	f	0	0	0	0	2	51
9101009		2	1	32000	0	0	0	f	0	0	0	0	2	51
9101010		2	1	8000	0	0	0	f	0	0	0	0	2	51
9101011		2	1	8000	0	0	0	f	0	0	0	0	2	51
9101012		2	1	8000	0	0	0	f	0	0	0	0	2	51
9101013		2	1	5700	0	0	0	f	0	0	0	0	2	51
9101014		2	1	4200	0	0	0	f	0	0	0	0	2	51
9101015		2	1	11800	0	0	0	f	0	0	0	0	2	51
9101016		2	1	11800	0	0	0	f	0	0	0	0	2	51
9101017		2	1	26000	0	0	0	f	0	0	0	0	2	51
9101018		2	1	2700	0	0	0	f	0	0	0	0	2	51
9101019		2	1	6500	0	0	0	f	0	0	0	0	2	51
9101020		2	1	9900	0	0	0	f	0	0	0	0	2	51
9101021		2	1	8000	0	0	0	f	0	0	0	0	2	51
9101022		2	1	8000	0	0	0	f	0	0	0	0	2	51
9101023		2	1	20000	0	0	0	f	0	0	0	0	2	51
9101024		2	1	12900	0	0	0	f	0	0	0	0	2	51
9101025		2	1	5700	0	0	0	f	0	0	0	0	2	51
9101026		2	1	9900	0	0	0	f	0	0	0	0	2	51
9101027		2	1	9900	0	0	0	f	0	0	0	0	2	51
9101028		2	1	5700	0	0	0	f	0	0	0	0	2	51
9101029		2	1	16000	0	0	0	f	0	0	0	0	2	51
9101030		2	1	20000	0	0	0	f	0	0	0	0	2	51
9101031		2	1	19000	0	0	0	f	0	0	0	0	2	51
9101032		2	1	20000	0	0	0	f	0	0	0	0	2	51
9101033		2	1	22000	0	0	0	f	0	0	0	0	2	51
9101034		2	1	14000	0	0	0	f	0	0	0	0	2	51
9101035		2	1	22000	0	0	0	f	0	0	0	0	2	51
9101036		2	1	16000	0	0	0	f	0	0	0	0	2	51
9101037		2	1	6500	0	0	0	f	0	0	0	0	2	51
9101038		2	1	24000	0	0	0	f	0	0	0	0	2	51
9101039		2	1	19500	0	0	0	f	0	0	0	0	2	51
9101040		2	1	5700	0	0	0	f	0	0	0	0	2	51
9101041		2	1	6000	0	0	0	f	0	0	0	0	2	51
9101042		2	1	17000	0	0	0	f	0	0	0	0	2	51
9101043		2	1	1500	0	0	0	f	0	0	0	0	2	51
9101044		2	1	10000	0	0	0	f	0	0	0	0	2	51
9101045		2	1	9500	0	0	0	f	0	0	0	0	2	51
9101046		2	1,10	1150,4400	0,0	0	0	f	0	0	0	0	2	51,54
9101047		2	1	10000	0	0	0	f	0	0	0	0	2	51
9101048		2	1	8700	0	0	0	f	0	0	0	0	2	51
9101049		2	1	8300	0	0	0	f	0	0	0	0	2	51
9101050		2	1	9900	0	0	0	f	0	0	0	0	2	51
9101051		2	1	16000	0	0	0	f	0	0	0	0	2	51
9101052		2	1	12500	0	0	0	f	0	0	0	0	2	51
9101053		2	1	11970	0	0	0	f	0	0	0	0	2	51
9101054		2	1	16000	0	0	0	f	0	0	0	0	2	51
9101055		2	1	1500	0	0	0	f	0	0	0	0	2	51
9101056		2	1	4000	0	0	0	f	0	0	0	0	2	51
9101057		2	1	12000	0	0	0	f	0	0	0	0	2	51
9101058		2	1	13000	0	0	0	f	0	0	0	0	2	51
9101059		2	1	13000	0	0	0	f	0	0	0	0	2	51
9101060		2	1	23250	0	0	0	f	0	0	0	0	2	51
9101061		2	1	9000	0	0	0	f	0	0	0	0	2	51
9101064		2	1	23000	0	0	0	f	0	0	0	0	2	51
9900034		2	2592000	12000	0	0	0	f	0	0	0	0	2	12
9900035		2	2592000	11000	0	0	0	f	0	0	0	0	2	12
9900055		2	1	12000	0	0	0	f	0	0	0	0	2	12
9900056		2	2592000	13500	0	0	0	f	0	0	0	0	2	12
9900061		2	1	14000	0	0	0	f	0	0	0	0	2	12
9900062		2	1	13500	0	0	0	f	0	0	0	0	2	12
9900343		2	1,1,1	1400,3800,12100	0,0,0	0	0	f	0	0	0	0	2	04,08,12
9900376		2	1,1,1	1370,3800,11875	0,0,0	0	0	f	0	0	0	0	2	04,08,12
9900694		2	1,1,1	1450,4300,12500	0,0,0	0	0	f	0	0	0	0	2	04,08,12
9900704		2	1,1,1	1350,4400,13510	0,0,0	0	0	f	0	0	0	0	2	04,08,12
9901664		2	1,1,1	1370,3800,11875	0,0,0	0	0	f	0	0	0	0	2	04,08,12
9902029		2	259200,604800,2592000	1200,3000,9000	0,0,0	0	0	f	0	0	0	0	2	06,08,12
1500511	 Raptor	2	86400	0	1	0	0	f	0	0	0	0	2	04
1500512	 Sting	2	86400	0	1	0	0	f	0	0	0	0	2	04
1500513	 Acid	2	86400	0	1	0	0	f	0	0	0	0	2	04
1600186		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600181		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600182		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600183		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600185		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600002		2	86400,259200,604800,2592000	300,0,1500,4500	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600003		2	86400,259200,604800,2592000	400,0,1700,5000	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600004		2	86400,259200,604800,2592000	300,0,1500,4500	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600005		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600007		2	86400,259200,604800,2592000	200,0,850,3000	0,2500,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600008		2	86400,259200,604800,2592000	200,0,850,3000	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600009		2	86400	0	1	0	0	f	0	0	0	0	2	04
1600010		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600011		2	86400,259200,604800,2592000	500,0,3000,9000	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600012		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600014		2	86400,259200,604800,2592000	100,0,300,1000	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600017		2	86400,604800,2592000	350,1500,4800	0,0,0	0	0	f	0	0	0	0	2	04,08,12
1600018		2	604800,2592000	415,1400	0,0	0	0	f	0	0	0	0	2	08,12
1600019		2	604800,2592000	415,1400	0,0	0	0	f	0	0	0	0	2	08,12
1600020		2	604800,2592000	415,1400	0,0	0	0	f	0	0	0	0	2	08,12
1600021		2	604800,2592000	415,1400	0,0	0	0	f	0	0	0	0	2	08,12
1600022		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600023		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600024		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600025		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600026		2	86400,259200,604800,2592000	300,0,1000,3600	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600027		2	86400,259200,604800,2592000	300,0,1000,3600	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600028		2	86400,259200,604800,2592000	350,0,1050,3500	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600029		2	86400,259200,604800,2592000	300,0,1100,3800	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600030		2	86400,259200,604800,2592000	300,0,1200,4000	0,3500,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600031		2	86400,259200,604800,2592000	250,0,1000,3600	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600032		2	86400,259200,604800,2592000	250,0,1000,3600	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600033		2	86400,604800,2592000	120,360,1200	0,0,0	0	0	f	0	0	0	0	2	04,08,12
1600034		2	86400,259200,604800,2592000	300,0,1100,3800	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600035		2	86400,259200,604800,2592000	250,0,1200,4000	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600036		2	86400,259200,604800,2592000	270,0,1300,4000	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600037		2	86400,259200,604800,2592000	450,0,2500,8500	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600038		2	86400,259200,604800,2592000	450,0,2500,8500	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600040		2	86400,259200,604800,2592000	250,0,770,2700	0,3500,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600044		2	86400,259200,604800,2592000	400,0,1600,5000	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600062		2	604800,2592000	415,1400	0,0	0	0	f	0	0	0	0	2	08,12
1600063		2	604800,2592000	415,1400	0,0	0	0	f	0	0	0	0	2	08,12
1600064		2	86400,259200,604800,2592000	250,0,1000,3500	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600065		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1600077		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600078		2	86400,259200,604800,2592000	270,0,1300,4000	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600079		2	86400,259200,604800,2592000	480,600,1920,6000	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600080		2	86400,259200,604800,2592000	300,0,1100,3800	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600109		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600110		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600119		2	86400,259200,604800,2592000	400,0,1700,5000	0,1,0,0	0	0	f	0	0	0	0	2	04,06,08,12
1600159		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1600160		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1600161		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600162		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600163		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600164		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600165		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1600166		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600167		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600168		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600170		2	259200	0	1	0	0	f	0	0	0	0	2	06
1600172		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1600173		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600174		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600175		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600176		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1600177		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600178		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600180		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600187		2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
1600191		2	86400,604800,2592000	250,1200,4000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
1600193		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600194		2	86400,604800,2592000	100,300,1000	0,0,0	0	0	f	0	0	0	0	2	04,08,12
1600195		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600197		2	86400	250	0	0	0	f	0	0	0	0	2	04
1600198		2	86400	350	0	0	0	f	0	0	0	0	2	04
1600199		2	86400	400	0	0	0	f	0	0	0	0	2	04
1600200		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600201		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1600202		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1600203		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1600204		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600205		2	1	0	834	0	0	f	0	0	0	0	2	01
1600206		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1600207		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1600208		2	2592000	0	1000	0	0	f	0	0	0	0	2	12
1600209		2	259200,604800,2592000	350,1050,3500	0,0,0	0	0	f	0	0	0	0	2	06,08,12
1600211		2	100	1000	0	0	0	f	0	0	0	0	2	01
1600212		2	100	1000	0	0	0	f	0	0	0	0	2	01
105029	VSK94	1	100	0	18750	0	0	t	0	0	0	0	2	61
106001	870MCS	1	500	0	28000	0	0	t	0	0	0	0	2	63
106005	M1887	1	100,500	0,0	15000,65000	0	0	t	0	0	0	0	2	61,63
202007	C. Python	1	100,500	0,0	10500,49000	0	0	t	0	0	0	0	2	61,63
202017	C. Python G	1	100,500	0,0	12000,56000	0	0	t	0	0	0	0	2	61,63
202027	MK.23 Sl.	1	25	0	1	0	0	t	0	0	0	0	2	56
301024	Candy Cane	1	100	0	1	0	0	t	0	0	0	0	2	61
407004	K-413 Dual	1	100,500	0,0	3750,17500	0	0	t	0	0	0	0	2	61,63
700137	Santa Hat	2	100	0	1	0	0	t	0	0	0	0	2	61
700158	Toy Hat	2	86400,259200,604800,2592000	0,0,0,1500	1,1,1,0	0	0	t	0	0	0	0	2	04,06,08,12
700195	Monkey Mask	2	259200	0	1	0	0	t	0	0	0	0	2	06
700038	Pumpkin Mask	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
301057	Fang Blade Inferno	2	86400,259200,604800,2592000	0,600,900,3000	1,0,0,0	0	2	t	0	0	0	0	2	04,06,08,12
105119	XM-2010 Prime	2	86400,604800,2592000	0,0,0	100,300,1000	0	2	t	0	0	0	0	2	04,08,12
301002	M-9	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
103111	AUG A3 BR Camo	2	86400,2592000,5184000	0,4000,7200	1,0,0	0	0	t	0	0	0	0	2	04,12,26
103062	FAMAS G2 Commando E-Sport	2	86400,172800	0,0	1,1	0	0	t	0	0	0	0	2	04,05
105033	L115A1 E-Sport	2	7200,86400,172800,259200	0,0,0,0	1,1,1,1	0	0	t	0	0	0	0	2	02,04,05,06
104138	P90 Brazuca	2	172800,259200,604800,2592000	350,700,1050,3500	0,0,0,0	0	0	t	0	0	0	0	2	05,06,08,12
105083	Cheytac M200 Brazuca	2	172800,259200,604800,2592000	530,1260,1890,6300	0,0,0,0	0	0	t	0	0	0	0	2	05,06,08,12
106037	M1887 Brazuca	2	172800,259200,604800,2592000	450,900,1350,4500	0,0,0,0	0	0	t	0	0	0	0	2	05,06,08,12
301041	Arabian Sword	2	86400,259200,604800,2592000	280,0,840,2800	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301069	Ice Fork	2	86400,259200,604800,2592000	0,400,600,2000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103168	HK-417 G.	2	86400,259200,604800,2592000	440,0,1320,4400	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103009	AK-47 G.	2	86400,604800,2592000	400,1200,4000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
103003	M4A1 Ext.	1	50,100,500	0,0,0	1,9750,45500	0	0	t	0	0	0	0	2	58,61,63
103002	AK-47 Ext.	1	100,500	0,0	15000,70000	0	0	t	0	0	0	0	2	61,63
103147	AUG A3 Inferno	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103148	AUG A3 Desert	2	86400,604800,2592000	380,1080,3400	0,0,0	0	0	t	0	0	0	0	2	04,08,12
103149	AUG A3 Star	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103153	SC-2010	1	100,500	0,0	20000,90000	0	0	t	0	0	0	0	2	61,63
104008	UMP45 Ext.	1	100,500	0,0	4500,21000	0	0	t	0	0	0	0	2	61,63
104103	Kriss S V PBIC2013	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104105	MP7 GRS	2	259200	0	76	0	0	t	0	0	0	0	2	01
104106	PP-19 Bizon	2	86400,259200,604800,2592000	300,0,900,3000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104108	Kriss S V Silence	2	86400,259200,604800,2592000	0,0,0,0	1,1,1,1	0	0	t	0	0	0	0	2	04,06,08,12
104110	Kriss S.V Turkey	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104113	P90 M.C. LATIN3	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104100	MP5K Reload	1	100,500	0,0	8550,38000	0	0	t	0	0	0	0	2	61,63
104134	OA-93	2	86400,604800,2592000	330,990,3300	0,0,0	0	0	t	0	0	0	0	2	04,08,12
105031	Winchester M70	2	86400,259200,604800,2592000	350,0,1050,3500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105034	DSR-1	2	7200,86400,604800,2592000	0,360,1080,3600	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
105036	L115A1 SE	2	7200,86400,604800,2592000	0,460,1380,4600	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
105039	Dragunov G. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105111	Cheytac M200 PBST	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105112	Cheytac M200 4game	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106029	SPAS-15 PBSC2013	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106032	SPAS-15 Elite	2	86400,172800,259200	0,0,0	1,1,1	0	0	t	0	0	0	0	2	04,05,06
106033	M1887 1st Anniversary	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
202054	GL-06 CNY 2015	2	86400,259200,604800,2592000	0,600,900,3000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202057	D-Eagle Ongame	2	86400,259200	0,0	1,1750	0	0	t	0	0	0	0	2	04,06
202058	C. Python Summer	2	86400,604800,2592000,5184000	300,900,3000,5400	0,0,0,0	0	0	t	0	0	0	0	2	04,08,12,26
202067	C.Python Devotion	2	2592000,5184000	3000,5400	0,0	0	0	t	0	0	0	0	2	12,26
301098	Hair Dryer	2	259200	0	2000	0	0	t	0	0	0	0	2	06
315008	Kunai	2	86400,172800,604800,2592000	280,0,840,2800	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
315009	BoneKnife Devotion	2	2592000,5184000	1350,2430	0,0	0	0	t	0	0	0	0	2	12,26
315010	BoneKnife Camo Soldier	2	86400,172800,604800,2592000	0,0,0,1300	1,1,1,0	0	0	t	0	0	0	0	2	04,05,08,12
315011	Dual Knife VeraCruz 2016	2	86400,259200,604800,2592000	0,200,300,1000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
407002	C-5	1	100,500	0,0	4500,21000	0	0	t	0	0	0	0	2	61,63
323009	GarenaKnuckle	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
508004	Flash Bang Plus	2	86400,259200,604800,2592000	120,0,360,1200	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
528006	Desert Medical Kit	2	86400,259200,345600	0,0,0	1,1,1	0	0	t	0	0	0	0	2	04,06,15
528007	Easter kit	2	259200,604800,2592000	260,390,1300	0,0,0	0	0	t	0	0	0	0	2	06,08,12
528008	Medical Kit Lotus 2014	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
528009	Date palm medical kit	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
528012	Medical Kit PBNC2015	2	86400	0	1	0	0	t	0	0	0	0	2	04
103071	AUG A3 IC	2	86400,259200,604800,2592000	0,800,1200,4000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104115	Kriss S.V Sakura	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105068	XM-2010 Normal	2	86400,259200,604800,2592000	300,1090,1635,5450	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104069	P90 Ext. EV	1	25	0	1	0	0	t	0	0	0	0	2	56
528003	Chocolate Kit	2	86400,259200,604800,2592000	0,475,675,2500	1,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
528011	Pigeon Medical Kit	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
110002	MK.46 Sl.	2	86400,604800,2592000	250,750,2500	0,0,0	0	0	t	0	0	0	0	2	04,08,12
118007	Dual Uzi Silencer	2	86400,604800,2592000	275,825,2750	0,0,0	0	0	t	0	0	0	0	2	04,08,12
118008	Dual Mini Uzi Silencer	2	86400,604800,2592000	250,750,2500	0,0,0	0	0	t	0	0	0	0	2	04,08,12
118009	Dual Micro Uzi Silencer	2	86400,604800,2592000	225,750,2250	0,0,0	0	0	t	0	0	0	0	2	04,08,12
118013	Dual Mini Uzi G	2	7200,86400,604800,2592000	0,300,900,3000	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
214005	Dual Handgun D	2	86400,259200,604800,2592000	150,0,450,1500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
214008	Dual Handgun EV	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
214010	Dual D-Eagle G (Period)	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
214011	Dual D-Eagle GRS	2	86400,259200,604800,2592000	250,0,750,2500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
214012	HK45 Pumpkin Dual	2	86400	0	1	0	0	t	0	0	0	0	2	04
602002	Acid Pol	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
602034	Hide kopassus	2	86400,259200,604800,2592000	380,0,1900,5700	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
602039	Hide Recon	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
602062	Acidpol Madness	2	86400,259200,604800,2592000	380,0,1900,6330	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
602063	Keeneyes Madness	2	86400,604800,2592000	380,1900,6330	0,0,0	0	0	t	0	0	0	0	2	04,08,12
602064	Hide Madness	2	86400,259200,604800,2592000	360,680,1430,2850	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
602065	Leopard Madness	2	86400,604800,2592000	380,1900,6330	0,0,0	0	0	t	0	0	0	0	2	04,08,12
602067	Hide Strike	2	86400,604800,2592000	380,1900,5700	0,0,0	0	0	t	0	0	0	0	2	04,08,12
601030	REBEL_Male_GRS	2	86400,604800,2592000	0,0,0	70,330,1000	0	0	t	0	0	0	0	2	04,08,12
602031	SWAT_Male_GRS	2	86400,604800,2592000	0,0,0	70,330,1000	0	0	t	0	0	0	0	2	04,08,12
104007	MP5K G.	1	100,500	0,0	6000,28000	0	0	t	0	0	0	0	2	61,63
104033	AKS74U Ext.	1	100,500	0,0	8000,38000	0	0	t	0	0	0	0	2	61,63
601003	Tarantula	1	25,50,100,500	0,0,0,0	1,1,20000,90000	0	0	t	0	0	0	0	2	56,58,61,63
602004	Keen Eyes	1	25,50,100,500	0,0,0,0	1,1,20000,90000	0	0	t	0	0	0	0	2	56,58,61,63
116002	RPG7	2	86400,259200,604800,2592000	35,70,150,456	0,0,0,0	0	0	f	0	0	0	0	2	04,06,08,12
602017	Reinforced Acid Pol	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
602019	Reinforced Keen Eyes	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
602021	Reinforced Leopard	2	86400,259200,604800,2592000	350,0,1750,5250	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
3000075	ACC_S_Police	2	100	1000	0	0	0	f	0	0	0	0	2	01
602023	Reinforced Hide	2	86400,259200,604800,2592000	380,0,1900,5700	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
602027	Reinforced Combo Leopard	2	86400,604800,2592000	400,2000,6000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
3400233	NameCard_Comeback	2	100	1000	0	0	0	f	0	0	0	0	2	01
3200307	ID_Police	2	100	1000	0	0	0	f	0	0	0	0	2	01
3200315	UV_X-MAS2021_Tree	2	100	1000	0	0	0	f	0	0	0	0	2	01
301044	GH5007_PBSC2013	2	100	1000	0	0	0	t	0	0	0	0	2	01
103001	SG 550 Ext.	1	100,500	0,0	12750,59500	0	0	t	0	0	0	0	2	61,63
103017	AK-47 Sl.	2	7200,86400,604800,2592000	0,350,1050,3500	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
103018	SG 550 Mb.	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103019	SG 550 Sl.	2	86400,604800,2592000	300,900,3000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
103020	SG 550 Wh.	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103021	M4A1 Sl.	2	86400,604800,2592000	250,600,2000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
103022	M4A1 Wh.	2	259200	0	76	0	0	t	0	0	0	0	2	01
103025	AK-47 Sl.+	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103026	SG 550 Mb.+10%	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103027	G36C EV.	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103029	G36C Sl.	2	7200,86400,604800,2592000	0,350,1050,3500	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
103030	SG 550 Mb. +20%	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103031	G36C Sl. +20%	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103032	F2000 Sl.	2	86400,259200,604800,2592000	250,0,750,2500	0,2500,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103033	AK SOPMOD + 20%	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103037	AUG A3 G	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103038	G36C Ext. D	2	7200,86400,604800,2592000	0,300,900,3000	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
103039	AK SOPMOD D	2	86400,604800,2592000	400,1200,4000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
103041	AK SOPMOD CG	2	86400,259200,604800,2592000	450,0,1350,4000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103046	F2013 Sl.(Period)	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103048	AUG A3 Black	2	86400,172800,604800,2592000	250,0,750,2500	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
103050	FAMAS G2 Commando	2	7200,86400,604800,2592000	0,390,1170,3900	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
103052	FAMAS G2 M203	2	86400,604800,2592000	400,1200,4000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
103054	AK-47 G. D	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103055	M4A1 Wh. D	2	259200	0	76	0	0	t	0	0	0	0	2	01
103056	SG 550 Sl. D	2	259200	0	2250	0	0	t	0	0	0	0	2	06
103013	G36C Ext.	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
103034	G36C Sl. +20%	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
103057	Vz. 52	2	86400,604800,2592000	250,750,2500	0,0,0	0	0	t	0	0	0	0	2	04,08,12
103058	AK47 F.C	2	7200	0	1	0	0	t	0	0	0	0	2	02
103066	SG550	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103072	AK-47 OLD SPEC	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103073	SG 550 S EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103074	AK SOPMOD EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103076	AK-47 Sl.+ EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103077	F2000 Sl. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103078	AK-47 Ext. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103079	M4A1 Ext. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103081	M4A1 Sl. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103086	AK-47 Goddess	2	86400,172800	0,0	1,1	0	0	t	0	0	0	0	2	04,05
103090	FAMAS G2/M	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103092	AK SOPMOD R	2	172800,259200,2592000,5184000	0,0,4500,8100	1,1,0,0	0	0	t	0	0	0	0	2	05,06,12,26
103093	AUG A3 Blaze	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103094	SCAR-L Carbine	2	86400,259200,604800,2592000	280,0,840,2800	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103095	SCAR-L Recon	2	86400,259200,604800,2592000	290,0,870,2900	0,2000,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103096	SCAR-L F.C	2	86400,604800,2592000	400,1200,4000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
103049	FAMAS G2	2	86400,604800,2592000	380,1140,3800	0,0,0	0	0	t	0	0	0	0	2	04,08,12
103087	Famas G2 Sl	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103015	AK SOPMOD	1	100,500	0,0	22500,105000	0	0	t	0	0	0	0	2	61,63
103053	SS2-V4  Para Sniper	1	100,500	0,0	9900,48000	0	0	t	0	0	0	0	2	61,63
103098	M4A1 GRS	2	259200	0	76	0	0	t	0	0	0	0	2	01
103100	Famas G2 GRS	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103101	AK SOPMOD PBNC	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103104	AUG A3 Galaxy	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103105	FAMAS G2 Commando Galaxy	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103106	AUG A3 ITALIA	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103107	AUG A3 Black	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103108	AUG A3 GRS EV	2	86400	0	1	0	0	t	0	0	0	0	2	04
103109	AUG A3 TW1st	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103110	AUG A3 TW1st 	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103112	AUG A3 Turkey	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103113	Famas G2 GRS EV	2	259200	0	1	0	0	t	0	0	0	0	2	06
103114	M4A1 Elite	2	86400,259200,2592000	0,0,0	1,1,1	0	0	t	0	0	0	0	2	04,06,12
103115	AN-94	2	7200,86400,604800,2592000	0,380,1140,3800	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
103119	AK-47 Elite	2	86400,259200,604800,2592000	0,0,0,0	1,3000,1,1	0	0	t	0	0	0	0	2	04,06,08,12
301001	M-7	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103120	AUG A3 PBIC2013	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103121	M4A1 PBIC2013	2	86400,259200,604800,2592000	255,540,810,2700	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103122	AK-47 PBIC2013	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103123	TAR-21	2	86400,259200,604800,2592000	280,0,840,2800	0,4500,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103124	AK-47 G. (Period)	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103125	AK47 F.C (Period)	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103126	AK SOPMOD CG (Period)	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103128	AUG A3 Azerbaijan	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103129	AUG A3 Bloody	2	86400	0	1	0	0	t	0	0	0	0	2	04
103130	AUG A3 Gold Bloody	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103067	G36C	2	86400	0	1	0	0	t	0	0	0	0	2	04
103142	AUG A3 1st Anniversary	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103143	FG 42	2	86400,604800,2592000,315360000	250,750,2500,2500	0,0,0,0	0	0	t	0	0	0	0	2	04,08,12,34
103144	AUG A3 R	2	86400,259200,604800,2592000	360,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103146	G36C Elite	2	86400,172800,259200	0,0,0	1,1,3000	0	0	t	0	0	0	0	2	04,05,06
104098	Spectre Reload	1	100	0	8100	0	0	t	0	0	0	0	2	61
103150	TAR-21 Mid-night	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103151	Tar-21 BR Camo 2014	2	86400,259200,604800,2592000	0,0,0,0	1,1,1,1	0	0	t	0	0	0	0	2	04,06,08,12
103152	AK SOPMOD BR Camo 2014	2	86400,604800	0,0	1,1	0	0	t	0	0	0	0	2	04,08
103154	SC-2010 G.	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103155	AUG A3 Graffiti	2	172800,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	05,06,08,12
103158	AUG A3 W.O.E	2	259200,604800,2592000	800,1200,4000	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103159	AUG A3 PBIC2014	2	259200,604800,2592000	800,1200,4000	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103160	AUG A3 Dimension	2	86400,259200,604800,2592000	380,0,1080,3400	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103161	AUG A3 NonLogo LATIN3	2	86400,259200,604800	0,0,0	1,1,1	0	0	t	0	0	0	0	2	04,06,08
103162	TAR-21 NonLogo Mid-night	2	86400,172800,259200,2592000	0,0,0,3300	1,1,1,0	0	0	t	0	0	0	0	2	04,05,06,12
103165	AUG A3 Toy	2	86400,172800,604800,2592000	360,0,1020,4000	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
103167	AN-94 G.	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103169	TAR-21 G.	2	86400,259200,604800,2592000	330,0,990,3300	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103170	SCAR-L Carbine G.	2	86400,259200,604800,2592000	350,0,1050,3500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103171	AUG A3 Latin4	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103173	AUG A3 Cangaceiro	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103177	XM8 GOLD	2	86400,259200,604800,2592000	310,0,930,3100	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103164	AUG A3 G E-Sport	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103180	AUG A3 CNY 2015	2	259200,604800,2592000	800,1200,4000	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103181	AUG A3 Sheep	2	86400,604800,2592000	360,1080,3600	0,0,0	0	0	t	0	0	0	0	2	04,08,12
103183	AUG A3 GRS2	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103184	AUG A3 Newborn 2015	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103117	SG-550 Reload	1	50,100,150,500	0,0,0,0	1,18000,1,84000	0	0	t	0	0	0	0	2	58,61,66,63
103178	AUG A3 Couple Breaker	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103116	F2000 Reload	1	100,500	0,0	18000,84000	0	0	t	0	0	0	0	2	61,63
103185	SC 2010 Newborn 2015	2	86400,259200,604800,2592000	380,0,1080,3400	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103186	AUG A3 Super Star	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103188	AUG A3 Ongame	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103189	AUG A3 Redemption	2	86400,259200,604800,2592000	360,800,1080,3600	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103208	M4A1 GRS EV	2	259200	0	1	0	0	t	0	0	0	0	2	06
103209	Vz.52 BlackPearl	2	259200,604800,2592000	700,1050,3500	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103218	SCAR-L F.C PBNC2015	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103221	AK Sopmod G	2	86400,259200,604800,2592000	450,0,1350,4500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103225	AK SOPMOD Medical	2	259200,2592000,5184000	0,3500,6300	1,0,0	0	0	t	0	0	0	0	2	06,12,26
103229	G36C Camo Soldier	2	2592000,5184000	3300,5940	0,0	0	0	t	0	0	0	0	2	12,26
103234	AUG A3 LATIN5	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103235	AUG A3 Obsidian	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103236	K2C	2	86400,172800,604800,2592000	260,0,780,2600	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
103237	K2C G.	2	172800,432000	0,0	1,1	0	0	t	0	0	0	0	2	05,07
103239	M14 EBR G.	2	259200,604800,2592000	800,1200,4000	0,0,0	0	0	t	0	0	0	0	2	06,08,12
103250	AUG A3 Cupid	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103252	AK SOPMOD Sakura	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103254	Watergun 2016	2	86400,259200,604800,2592000	0,800,1200,4000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
103192	AUG A3 Rose	2	86400,259200,604800,2592000	0,800,1200,4000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104001	MP5K Ext.	1	100,500	0,0	4500,21000	0	0	t	0	0	0	0	2	61,63
104005	Kriss S.V Cupid	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104014	MP5K Sl.	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
104015	MP5K Wh.	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104016	Spectre Wh.	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104017	P90 Ext. Cupid	2	86400,259200,604800,2592000	350,700,1050,3500	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104021	K-1 Sl.	2	7200,86400,604800,2592000	0,100,300,1000	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
104022	MP7 Sl.	2	86400,259200,604800,2592000	200,0,600,2000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104024	MP5K G D	2	7200,86400,604800,2592000	0,150,450,1500	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
104025	Spectre W D.	2	7200,86400,604800,2592000	0,200,600,2000	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
104027	P90 M.C. S	2	86400,259200,604800,2592000	320,0,960,3200	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104029	P90 Ext. D	2	86400,172800,604800,2592000	250,0,750,2500	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
104031	Kriss S.V D	2	172800	0	1	0	0	t	0	0	0	0	2	05
104032	P90 M.C. D	2	86400,259200,604800,2592000	300,0,900,3000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104037	MP7 Sl.(Period)	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104038	MP7 S.	2	86400,259200,604800,2592000	250,0,750,2500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104039	Kriss S.V Black	2	86400,172800,604800,2592000	350,0,1050,3500	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
104041	MP5K Sl. D	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104046	UMP45 Ext. D	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104054	KrissSuperV Vector	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104057	Spectre	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104058	UMP45 Black	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104059	MP7 SE2	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104060	PBIC 2012 Kriss S.V	2	86400,604800,2592000,5184000	0,0,4000,7200	1,1,0,0	0	0	t	0	0	0	0	2	04,08,12,26
104062	Spectre W. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104063	MP5K G. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104064	P90 M.C. S. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104065	Kriss S.V EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104067	MP5K Sl. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104050	Kriss S.V E-Sport	2	7200,86400	0,0	1,1	0	0	t	0	0	0	0	2	02,04
104082	P90 M.C. GRS	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104085	P90 Newborn	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104086	P90 M.C PBNC	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104087	Kriss S.V Galaxy	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104089	P90 Galaxy	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104090	Kriss S.V Black	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104092	UMP45 Black	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104093	Kriss S.V GRS EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104095	P90 M.C. GRS EV	2	259200	0	76	0	0	t	0	0	0	0	2	01
104011	P90 Ext.	1	25,100,500	0,0,0	1,9000,42000	0	0	t	0	0	0	0	2	56,61,63
104013	Kriss S.V	1	100,500	0,0	9000,40000	0	0	t	0	0	0	0	2	61,63
104076	AKS74U (Count)	1	100	0	35000	0	0	t	0	0	0	0	2	01
104002	Spectre Ext.	1	100,500	0,0	6000,28000	0	0	t	0	0	0	0	2	61,63
104056	MP7	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104101	Kriss S V 4th Anniversary	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104009	Spectre W.	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104140	KrissSuperV_Brazuca_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104114	P90 BR Camo	2	172800,604800,1296000,2592000	0,0,0,0	1,1,1,1	0	0	t	0	0	0	0	2	05,08,11,12
104125	P90 Newborn	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104126	Kriss S.V Inferno	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104128	P90 Inferno	2	86400,259200,604800,2592000	330,700,1050,3500	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104010	P90 M.C.	2	86400	0	1	0	0	t	0	0	0	0	2	04
104130	Kriss S.V GSL2014	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104132	Kriss S.V Mid-night	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104136	OA-93 G.	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104141	P90 Ext 5th Anniversary	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104142	Kriss S.V Champion	2	172800,259200,604800,2592000	0,800,1200,4000	1,0,0,0	0	0	t	0	0	0	0	2	05,06,08,12
104146	P90 Ext PBIC2014	2	259200,604800,2592000	700,1050,3500	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104147	P90 PBSC	2	259200	0	1	0	0	t	0	0	0	0	2	06
104149	Kriss S.V Midnight	2	259200	0	76	0	0	t	0	0	0	0	2	01
104153	Kriss S V Red Dawn	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104157	Kriss S.V Toy	2	86400,172800,604800,2592000	360,0,1020,4000	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
104159	OA-93 D	2	259200	0	4500	0	0	t	0	0	0	0	2	06
104162	PP-19 Bizon G.	2	86400,259200,604800,2592000	360,0,1080,3600	0,2500,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104163	P90 Ext Latin4	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104165	OA-93 X-MAS	2	86400,259200,604800,2592000	380,700,960,2800	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104167	PP-19 Bizon X-MAS	2	86400,259200,604800,2592000	0,650,860,2520	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104168	Kriss S.V X-MAS	2	86400,259200,604800,2592000	0,720,960,2800	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104172	Kriss S.V CNY 2015	2	259200,604800,2592000	800,1200,4000	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104175	Kriss S.V GRS2	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104177	P90 Newborn 2015	2	86400,604800,2592000	330,945,2975	0,0,0	0	0	t	0	0	0	0	2	04,08,12
104178	Kriss S.V Newborn 2015	2	86400,604800,2592000	380,1080,3400	0,0,0	0	0	t	0	0	0	0	2	04,08,12
104180	OA-93 Super Star	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104182	P90 Ext. Super Star	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104139	Kriss S.V Brazuca	2	86400,259200,604800,2592000	0,800,1200,4000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104155	Kriss S.V G E-Sport	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104185	Kriss S.V Ongame	2	259200,604800,2592000	800,1200,4000	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104187	P90 Ext Ongame	2	86400,259200,604800,2592000	0,700,1050,3500	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104188	Kriss S.V Redemption	2	259200,864000,3024000	800,1200,4000	0,0,0	0	0	t	0	0	0	0	2	06,09,23
104190	P90 Ext Redemption	2	259200,864000,3024000	700,1050,3500	0,0,0	0	0	t	0	0	0	0	2	06,09,23
104191	Kriss S.V Summer	2	86400,604800,2592000,5184000	400,1200,4000,7200	0,0,0,0	0	0	t	0	0	0	0	2	04,08,12,26
104193	EVO 3	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104198	OA-93 Independence	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104200	P90 M.C. Brazil	2	604800	0	1	0	0	t	0	0	0	0	2	08
104203	OA-93 PBST	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104205	Kriss S.V Devotion	2	2592000,5184000	4000,7200	0,0	0	0	t	0	0	0	0	2	12,26
104207	Kriss S.V PBTC2015	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104209	Kriss S.V Mech	2	259200,604800,2592000,5184000	800,1200,4000,7200	0,0,0,0	0	0	t	0	0	0	0	2	06,08,12,26
104097	UMP45 Reload	1	100,500	0,0	6000,28000	0	0	t	0	0	0	0	2	61,63
104170	Kriss S.V Couple Breaker	2	86400,259200,604800,2592000	380,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104096	AKS74U Reload	1	50,100,150,500	0,0,0,0	1,8100,1,37800	0	0	t	0	0	0	0	2	58,61,66,63
104164	MP9 Ext X-MAS	2	86400,259200,604800,2592000	0,630,840,2450	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104161	MP9 Ext G.	2	86400,259200,604800,2592000	350,0,1050,3500	0,3000,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104107	MP9 Ext	1	25,100,500	0,0,0	1,8250,38500	0	0	t	0	0	0	0	2	56,61,63
104210	P90 Ext Mech	2	259200,604800,2592000,5184000	700,1050,3500,6300	0,0,0,0	0	0	t	0	0	0	0	2	06,08,12,26
104211	Kriss S.V Mech	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104213	Kriss S.V Dark Days	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104214	OA-93 Prime	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104216	Kriss S.V PBIC 2015	2	259200,604800,2592000	800,1200,4000	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104218	P90 Ext PBIC 2015	2	259200,604800,2592000	700,1050,3500	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104219	P90 M.C. G.	2	86400,259200,604800,2592000	350,700,1050,3500	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104225	OA-93 Basketball	2	86400,172800	0,0	1,1	0	0	t	0	0	0	0	2	04,05
104227	P90 Ext Basketball	2	172800	0	1	0	0	t	0	0	0	0	2	05
104230	P90 Ext Medical	2	259200,2592000,5184000	0,3500,6300	1,0,0	0	0	t	0	0	0	0	2	06,12,26
104231	MP9 D	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104234	P90 M.C Camo Soldier	2	2592000,5184000	3500,6300	0,0	0	0	t	0	0	0	0	2	12,26
104235	Kriss S.V Steam	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104237	Kriss S.V Halloween	2	86400,604800,2592000	380,1080,3400	0,0,0	0	0	t	0	0	0	0	2	04,08,12
104239	P90 Ext Halloween	2	86400,604800,2592000	370,1050,3315	0,0,0	0	0	t	0	0	0	0	2	04,08,12
104241	P90 MC LATIN5	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104242	Kriss S.V Obsidian	2	2592000,5184000	4000,7200	0,0	0	0	t	0	0	0	0	2	12,26
104244	P90 M.C Spy Deluxe	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
104245	Kriss S.V DFN	2	86400,604800,2592000	400,1200,4000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
104247	OA-93 DFN	2	86400,604800,2592000	400,1200,4000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
104249	Kriss S.V X-Mas 2015	2	86400,259200,604800,2592000	360,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104253	Kriss S.V CNY 2016	2	86400,259200,604800,2592000	400,800,1200,4000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104255	P90 M.C VeraCruz 2016	2	86400,259200,604800,2592000	400,700,1050,3500	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
104297	P90 Ext. Alien	2	86400,259200,604800,2592000	0,700,1050,3500	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301009	M-7 G.	2	86400,259200,604800,2592000	150,0,450,1500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202064	Desert Eagle Snake	2	86400,259200	0,0	1,1	0	0	t	0	0	0	0	2	04,06
105008	SSG-69 Sl.	2	86400,604800,2592000	300,600,2000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
105009	PSG1 Sl.	2	7200,86400,604800,2592000	0,300,900,3000	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
105010	Dragunov Sl.	2	86400,604800,2592000	250,750,2500	0,0,0	0	0	t	0	0	0	0	2	04,08,12
105011	Dragunov CS.	2	86400,259200,604800,2592000	300,0,900,3000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105012	Dragunov CG.	2	7200,86400,604800,2592000	0,300,900,3000	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
105014	Dragunov G D.	2	86400,172800,604800,2592000	300,0,900,3000	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
105015	L115A1 G.	2	86400,259200,604800,2592000	460,0,1380,4600	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105017	L115A1 D	2	86400,259200,604800,2592000	400,0,1200,4000	0,2000,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105024	PSG1 G	2	86400,172800,604800,2592000	380,0,1140,3800	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
105026	L115A1 Black	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105027	SSG-69 Sl. D	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105028	Dragunov D	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105040	Dragunov Sl. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105041	L115A1 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105042	PSG1 Sl. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105043	SSG-69 Sl. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105048	VSK94 (Count)	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105049	Dragunov CG. (Period)	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105050	L115A1 PBTN	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105053	L115A1 PBNC	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105054	SVU S	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105056	L115A1 Black	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105060	Rangemaster .338 Reload	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105063	Cheytac M200 Turkey	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105064	L115A1 LATIN3	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105065	L115A1 BR Camo	2	86400,172800,259200	0,0,0	1,1,1	0	0	t	0	0	0	0	2	04,05,06
105071	Cheytac M200 1st Anniversary	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105072	Walther Wa-2000	2	7200,86400,604800,2592000	0,250,750,2500	1,0,0,0	0	0	t	0	0	0	0	2	02,04,08,12
105076	Dragunov Elite	2	7200,86400,259200	0,0,0	1,1,2500	0	0	t	0	0	0	0	2	02,04,06
105077	SVU Elite	2	7200,86400,259200	0,0,0	1,1,1	0	0	t	0	0	0	0	2	02,04,06
105002	PSG1	1	100,500	0,0	15000,70000	0	0	t	0	0	0	0	2	61,63
105005	L115A1	1	100,500	0,0	18750,105000	0	0	t	0	0	0	0	2	61,63
105006	Dragunov G.	1	100,500	0,0	13500,63000	0	0	t	0	0	0	0	2	61,63
105059	PSG1 Reload	1	100,150,500	0,0,0	18750,1,87500	0	0	t	0	0	0	0	2	61,66,63
105001	Dragunov	1	100,500	0,0	11250,52500	0	0	t	0	0	0	0	2	61,63
105078	VSK94 Elite	2	7200,86400,259200	0,0,0	1,1,1	0	0	t	0	0	0	0	2	02,04,06
105079	Cheytac M200 Inferno	2	86400,259200,604800,2592000	500,1260,1890,6300	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105081	L115A1 GSL2014	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105084	Cheytac M200 Champion	2	259200,604800,2592000	1060,1590,5300	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105085	Dragunov W.O.E	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105086	Cheytac M200 W.O.E	2	432000,1296000,2592000,5184000	0,3710,5300,9540	1,0,0,0	0	0	t	0	0	0	0	2	07,11,12,26
105087	Cheytac M200 PBIC2014	2	259200,604800,2592000	1260,1890,6300	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105090	Cheytac M200 Merdeka	2	86400,172800	0,0	1,1	0	0	t	0	0	0	0	2	04,05
105092	L115A1 Toy	2	86400,172800,604800,2592000	410,0,1170,4600	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
105093	VSK94 G.	2	259200	0	2000	0	0	t	0	0	0	0	2	06
105094	SVU G.	2	86400,604800,2592000	360,1080,3600	0,0,0	0	0	t	0	0	0	0	2	04,08,12
105095	DSR-1 G.	2	86400,604800,2592000	400,1200,4000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
105096	Cheytac M200 Latin4	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105097	Cheytac M200 Cangaceiro	2	86400,259200,604800,2592000	530,0,1590,5300	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105098	DSR-1 D	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105100	Cheytac M200 GRS2	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105101	L115A1 Newborn 2015	2	86400,604800,2592000	410,1170,3680	0,0,0	0	0	t	0	0	0	0	2	04,08,12
105102	Cheytac M200 Super Star	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105103	Cheytac M200 PBNC6	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105104	Cheytac M200 Ongame	2	259200,604800,2592000	1060,1590,5300	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105105	Cheytac M200 Redemption	2	259200,864000,3024000	1060,1590,3500	0,0,0	0	0	t	0	0	0	0	2	06,09,23
105106	L115A1 Summer	2	86400,172800,604800,2592000	0,0,0,5100	1,1,1,0	0	0	t	0	0	0	0	2	04,05,08,12
105110	Cheytac M200 Brazil	2	86400,604800,2592000	530,1590,5300	0,0,0	0	0	t	0	0	0	0	2	04,08,12
105113	Cheytac M200 4game Special	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105114	Cheytac M200 Devotion	2	2592000,5184000	5300,9540	0,0	0	0	t	0	0	0	0	2	12,26
105115	Cheytac M200 PBTC2015	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105117	L115A1 Mech	2	259200,604800,1296000,2592000	800,1200,3220,4000	0,0,0,0	0	0	t	0	0	0	0	2	06,08,11,12
105118	Cheytac M200 Dark Days	2	86400	0	1	0	0	t	0	0	0	0	2	04
105120	Cheytac M200 PBIC 2015	2	259200,604800,2592000	1060,1590,5300	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105121	Cheytac M200 G.	2	86400,259200,604800,2592000	630,1260,1890,6300	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105122	Cheytac M200 VeraCruz	2	259200	0	76	0	0	t	0	0	0	0	2	01
105126	Cheytac M200 Medical	2	259200,2592000,5184000	0,5300,9540	1,0,0	0	0	t	0	0	0	0	2	06,12,26
105091	Cheytac M200 G E-Sport	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105130	Cheytac M200 Steam	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105131	Cheytac M200 Halloween	2	86400,604800,2592000	500,1430,4500	0,0,0	0	0	t	0	0	0	0	2	04,08,12
105134	Cheytac M200 LATIN5	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105135	Cheytac M200 Obsidian	2	86400,604800,2592000,5184000	530,1590,5300,9540	0,0,0,0	0	0	t	0	0	0	0	2	04,08,12,26
105136	DSR-1 Spy Deluxe	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105137	Cheytac M200 DFN	2	86400,604800,2592000	530,1590,5300	0,0,0	0	0	t	0	0	0	0	2	04,08,12
105138	Cheytac M200 X-Mas 2015 	2	86400,259200,604800,2592000	475,1260,1890,6300	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105140	Cheytac M200 CNY 2016	2	86400,259200,604800,2592000	530,1260,1890,6300	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105141	Cheytac M200 Arena Normal	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105142	Cheytac M200 Arena Deluxe	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105143	Cheytac M200 VeraCruz 2016	2	86400,172800,864000,2592000	0,530,1590,5300	1,0,0,0	0	0	t	0	0	0	0	2	04,05,09,12
105144	Cheytac M200 Silence	2	86400	0	1	0	0	t	0	0	0	0	2	04
105145	PGM Hecate2	2	86400,604800,2592000	510,1530,5100	0,0,0	0	0	t	0	0	0	0	2	04,08,12
105146	PGM Hecate2 Gold	2	86400,259200,604800,2592000	580,1160,1740,5800	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105147	Cheytac M200 Cupid	2	86400,259200,604800,2592000	530,1260,1890,6300	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105099	Cheytac M200  Couple Breaker	2	86400,259200,604800,2592000	500,1260,1890,6300	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105148	Cheytac M200 Sakura	2	86400,259200,604800,2592000	530,1260,1890,6300	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105127	L115A1 Cobra	2	86400,172800,604800,2592000	460,0,1380,4600	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
105107	Dragunov Rose	2	259200,604800,1296000,2592000	800,1200,1800,4000	0,0,0,0	0	0	t	0	0	0	0	2	06,08,11,12
105173	Cheytac M200 Alien	2	86400,259200,604800,2592000	0,1260,1890,6300	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
106034	M1887 R	2	2592000,5184000	4500,8100	0,0	0	0	t	0	0	0	0	2	12,26
106006	SPAS-15 Sl.	2	86400,172800,604800,2592000	300,0,900,3000	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
106008	870MCS Sl.	2	86400,604800,2592000	150,450,1500	0,0,0	0	0	t	0	0	0	0	2	04,08,12
106009	SPAS-15 Sl. +	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106010	M1887 W.	2	86400,259200,604800,2592000	450,0,1350,4500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
106012	SPAS-15 D	2	86400,259200,604800,2592000	250,0,750,2500	0,3000,0,0	0	0	t	0	0	0	0	2	04,06,08,12
106014	870MCS Sl.	2	259200	0	4000	0	0	t	0	0	0	0	2	06
106015	870MCS D	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106016	SPAS-15 Sl. D	2	259200	0	4000	0	0	t	0	0	0	0	2	06
106017	M1887 D	2	86400,172800,604800,2592000	350,0,1100,3500	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
106018	SPAS-15 MSC	2	86400,172800,604800,2592000	400,0,1200,4000	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
106021	M1887 SL	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106022	SPAS-15 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106024	SPAS-15 Sl. EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106027	M1887 PBNC	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
105124	Cheytac M200 Sheep	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
106035	M1887 Desert	2	86400,259200	0,0	1,1	0	0	t	0	0	0	0	2	04,06
106036	Kel-Tec KSG 15 GSL2014	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106038	M1887 PBIC2014	2	259200,604800,2592000	900,1350,4500	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106041	M1887 LionHeart	2	86400	0	1	0	0	t	0	0	0	0	2	04
106044	Remington ETA G.	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106046	UTS-15 D	2	259200	0	6000	0	0	t	0	0	0	0	2	06
106047	Cerberus Shotgun	2	86400,259200,604800,2592000	350,0,1050,3500	0,5000,0,0	0	0	t	0	0	0	0	2	04,06,08,12
106048	UTS-15 G.	2	86400,259200,604800,2592000	450,0,1350,4500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
106049	M1887 Super Star	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106051	Water Gun	2	86400,259200,604800,2592000	0,900,1350,4500	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
106052	M1887 Summer	2	86400,604800,2592000,5184000	450,1350,4500,8100	0,0,0,0	0	0	t	0	0	0	0	2	04,08,12,26
106053	M1887 Devotion	2	2592000,5184000	4500,8100	0,0	0	0	t	0	0	0	0	2	12,26
106054	SPAS-15 Devotion	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106055	M1887 PBTC2015	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106056	M1887 Mech	2	259200,604800,2592000,5184000	900,1350,4500,8100	0,0,0,0	0	0	t	0	0	0	0	2	06,08,12,26
106057	SPAS-15 MSC Prime	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106058	M1887 PBIC 2015	2	259200,604800,2592000	900,1350,4500	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106059	M1887 G.	2	86400,259200,604800,2592000	450,900,1350,4500	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
106060	M1887 Medical	2	259200,2592000,5184000	0,4500,8100	1,0,0	0	0	t	0	0	0	0	2	06,12,26
106061	M1887 Steam	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106062	M1887 Obsidian	2	2592000,5184000	4500,8100	0,0	0	0	t	0	0	0	0	2	12,26
106064	M1887 Arena Deluxe	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
106065	M1887 Cupid	2	86400,259200,604800,2592000	450,900,1350,4500	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
106043	Remington ETA	1	100	35000	0	0	0	t	0	0	0	0	2	01
106003	SPAS-15	1	100,500	0,0	13500,63000	0	0	t	0	0	0	0	2	61,63
110011	Ultimax 100	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
110012	Ultimax 100 G.	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
110013	Ultimax 100 Madness	2	86400,259200,604800,2592000	335,0,1005,3350	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202005	D-Eagle S.	2	86400,259200,604800,2592000	250,0,750,2500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202010	C. Python G.+	2	259200	0	57	0	0	t	0	0	0	0	2	01
202012	C. Python D	2	86400,259200,604800,2592000	250,0,750,2500	0,2000,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202013	R.B 454 SS2M	2	86400,259200,604800,2592000	220,0,660,2200	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202014	R.B 454 SS5M	2	86400,259200,604800,2592000	250,0,750,2500	0,1750,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202016	R.B 454 SS8M+S	2	86400,259200,604800,2592000	0,600,900,3000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
3600040	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600041	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
202018	C. Python G D	2	86400,259200,604800,2592000	300,0,900,3000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202019	MK.23 Ext. D	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
202020	C. Python(Period)	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
202024	Kriss Vector SDP	2	86400,259200,604800,2592000	250,0,750,2500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202030	Desert Eagle EV	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
202031	Colt 45 (Count)	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
202037	Glock 18 Turkey	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
202039	Glock 18 Azerbaijan	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
202040	C.Python Desert	2	86400	0	1	0	0	t	0	0	0	0	2	04
202047	Glock 18 BR Camo 2014	2	604800	0	1	0	0	t	0	0	0	0	2	08
202052	C. Python Toy	2	86400,172800,604800,2592000	270,0,765,3000	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
106030	M1887 Bloody	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
106040	SPAS-15 PBSC	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
202068	R.B 454 SS9M Scope Mech	2	86400,259200,604800,2592000	320,640,960,3200	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202069	Kriss Vector SDP Dark Days	2	259200	0	1	0	0	t	0	0	0	0	2	06
202059	C. Python Rose	2	86400,259200,604800,2592000	280,600,900,3000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202002	MK.23 Ext.	1	100,500	0,0	2250,10500	0	0	t	0	0	0	0	2	61,63
202035	MK.23 Reload	1	100,500	0,0	4800,22400	0	0	t	0	0	0	0	2	61,63
202036	Desert Eagle Reload	1	50,100,150,500	0,0,0,0	1,5400,1,25200	0	0	t	0	0	0	0	2	58,61,66,63
202001	Desert Eagle	1	100,500	0,0	4500,21000	0	0	t	0	0	0	0	2	61,63
202072	C. Python VeraCruz	2	86400,259200,604800,2592000	280,0,800,2500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202074	Kriss Vector SDP Camo Soldier	2	172800,259200,2592000,5184000	0,0,2750,4950	1,2000,0,0	0	0	t	0	0	0	0	2	05,06,12,26
202076	C.Python LATIN5	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
202077	MK.23 Spy Deluxe	2	259200	0	57	0	0	t	0	0	0	0	2	01
202079	C.Python Arena Normal	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
202081	R.B 454 SS8M+S VeraCruz 2016	2	86400,259200,604800,2592000	0,640,960,3200	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202091	MK.23 Alien	2	86400,259200,604800,2592000	0,500,750,2500	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202082	C.Python Sakura	2	86400,259200,604800,2592000	280,600,900,3000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202073	R.B 454 SS8M+S Cobra	2	86400,259200,604800,2592000	320,640,960,3200	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
213007	P99&HAK Reload	1	100,500	0,0	6400,30000	0	0	t	0	0	0	0	2	61,63
213008	C. Python & Cutlass BlackPearl	2	86400,259200,604800,2592000	0,600,900,3000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301007	Mini Axe	1	2,100,500	0,0,0	1,6000,28000	0	0	t	0	0	0	0	2	64,61,63
301021	Keris	1	100	0	35000	0	0	t	0	0	0	0	2	01
301004	Amok Kukri	1	100,500	0,0	9000,42000	0	0	t	0	0	0	0	2	61,63
301011	Amok Kukri D	2	86400,259200,604800,2592000	250,0,750,2500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301012	Mini Axe D	2	86400,259200,604800,2592000	150,0,450,1500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301014	Combat Machete	2	86400,259200,604800,2592000	200,0,600,2000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301017	Fang Blade	2	86400,259200,604800,2592000	280,0,840,2800	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301018	Ballistic Knife	2	86400,259200,604800,2592000	300,0,1080,3600	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301023	Keris SE	2	86400,259200,604800,2592000	230,0,690,2300	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301025	Field Shovel	2	86400,259200,604800,2592000	300,0,900,3000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301026	Amok Kukri EV	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301046	Kukrii Turkey	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301049	Arabian Sword2	2	86400	0	1	0	0	t	0	0	0	0	2	04
301051	Fang Blade GSL2014	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301052	Fang Blade Brazuca	2	172800,259200,604800,2592000	300,600,900,3000	0,0,0,0	0	0	t	0	0	0	0	2	05,06,08,12
301058	Chinese Kitchen Knife	2	86400,259200,604800,2592000	0,0,0,0	1,1500,1,1	0	0	t	0	0	0	0	2	04,06,08,12
301059	Combat Machete PBSC	2	86400,259200,604800,2592000	210,0,630,2100	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301064	Badminton Racket	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301067	Fang Blade Latin4	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301070	Combat Machete Cangaceiro	2	86400,259200,604800,2592000	220,0,660,2200	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301073	Chinese Cleaver CNY 2015	2	86400,259200,604800,2592000	0,600,900,3000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301077	Fang Blade Newborn 2015	2	86400,259200,604800,2592000	265,600,900,3000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301079	Fang Blade Ongame	2	86400,259200,604800,2592000	0,600,900,3000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301080	Royal Spetsnaz	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301082	Arabian Sword Midnight	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301093	Combat Machete Brazil	2	86400,604800,1296000,2592000	0,0,1400,2000	1,1,0,0	0	0	t	0	0	0	0	2	04,08,11,12
301094	Fang Blade PBST	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301095	Combat Machete 4game	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301096	Combat Machete 4game Special	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301101	Fang Blade Devotion	2	259200,604800,2592000	600,900,3000	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301103	Bamboo Spear	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301104	Keris PBIC 2015	2	259200,604800,2592000	480,720,2400	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301065	Keris G E-Sport	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301106	Combat Machete VeraCruz	2	86400	0	1	0	0	t	0	0	0	0	2	04
301113	FangBlade LATIN5	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301114	Ballistitc Knife Spy Deluxe	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301119	Combat Machete DEFINITE	2	86400,604800,2592000	200,600,2000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
301120	Monkey Hammer	2	86400,259200,604800,2592000	200,400,600,2000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301122	Butterfly Knife	2	86400,172800,259200,2592000	0,0,0,0	1,1,1,1	0	0	t	0	0	0	0	2	04,05,06,12
301123	FangBlade Arena Normal	2	259200	0	57	0	0	t	0	0	0	0	2	01
301124	FangBlade Special Arena	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301127	FangBlade Sakura	2	86400,259200,604800,2592000	300,600,900,3000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301066	Death Scythe	2	259200,604800,2592000	500,750,2500	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301108	FangBlade Cobra	2	86400,259200,604800,2592000	300,600,900,3000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301084	Combat Machete Rose	2	86400,259200,604800,2592000	0,500,750,2500	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
301149	Fang Blade Alien	2	86400,259200,604800,2592000	0,600,900,3000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
315001	Dual Knife	1	100,500	0,0	4500,21000	0	0	t	0	0	0	0	2	61,63
407001	K-400	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
407003	C-5 D	2	86400,259200,604800,2592000	100,0,300,1000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
407005	ChocolateGrenade	2	86400	0	1	0	0	t	0	0	0	0	2	04
407006	C-5 EV	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
407007	K-413 G	2	86400,259200,604800,2592000	100,0,300,1000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
407008	Ketupat Grenade	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
407009	Lollipop Grenade	2	86400,2592000,5184000	0,1000,1800	1,0,0	0	0	t	0	0	0	0	2	04,12,26
407010	Lantern Bomb	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
407011	Ma’amoul Grenade	2	86400,259200	0,0	1,1	0	0	t	0	0	0	0	2	04,06
407012	Decoy Bomb	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
407013	M-14 Mine	2	86400	0	1	0	0	t	0	0	0	0	2	04
407014	K-479	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
407016	Soccerball Grenade	2	86400,259200	0,0	1,1	0	0	t	0	0	0	0	2	04,06
407018	M-14 Mine D	2	86400,259200	0,0	1,1	0	0	t	0	0	0	0	2	04,06
407020	K-413 Dual PC Cafe	2	259200	0	1	0	0	t	0	0	0	0	2	06
407023	M18A1 Claymore	2	86400,259200,604800,2592000	130,0,390,1300	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
407024	K-413 Dual	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
407044	C-5 CNY 2015	2	86400,259200,604800,2592000	0,260,390,1300	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
407045	PB Chocolate	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
407046	K413 Redemption	2	86400,172800,259200,864000	0,0,200,300	1,1,0,0	0	0	t	0	0	0	0	2	04,05,06,09
407047	K-413 4game	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
407049	Snowman Grenade	2	86400,259200,604800,2592000	85,0,245,765	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
407050	Water Bomb	2	86400,259200,604800,2592000	100,700,1050,3500	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
315003	Dual Boneknife	2	86400,259200,604800,2592000	130,0,390,1300	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
315004	Dual Knife EV	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
315005	BoneKnife GRS	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
407015	Easter Day Egg	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
202015	R.B 454 SS8M	2	86400,259200,604800,2592000	300,0,900,3000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202049	C.Python Brazuca	2	86400,259200,604800,2592000	0,600,900,3000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202080	C.Python Special Arena	2	259200,604800,2592000	57,126,375	0,0,0	0	0	t	0	0	0	0	2	06,08,12
301050	FangBlade Desert	2	86400,259200,604800,2592000	0,600,900,3000	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
315002	Dual Knife D	2	86400,259200,604800,2592000	100,0,300,1000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
105030	Cheytac M200	2	86400,604800,2592000	506,1518,5060	0,0,0	0	0	t	0	0	0	0	2	04,08,12
407025		2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
103163	AUG A3 PC Café	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
103166	SC-2010 D	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
103175	SCAR-L Carbine D	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
103176	SCAR-L Recon D	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
103182	TAR-21 Sheep	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104112	P90 MC Bloody	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104129	P90 Ext Desert	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104144	Kriss S.V W.O.E	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104148	P90 M.C NonLogo LATIN3	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104151	Kriss S.V PC Cafe	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104174	P90 M.C. Sheep	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104196	Kriss S.V Tiger	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104212	Kriss S.V Dark Days	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104220	P90 M.C VeraCruz	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104221	Kriss S.V Sheep	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104223	Kriss S.V Basketball	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
105057	Cheytac M200 Bloody	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
105080	Cheytac M200 Desert	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
105088	L115A1 NonLogo LATIN3	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
105108	Cheytac M200 LionFlame	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
105109	L115A1 Tiger	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
105125	L115A1 Basketball	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
106063	M1887 Arena Normal	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
202029	GL-06	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
202060	C. Python Brazil	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
202070	R.B 454 SS8M+S PBIC 2015	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301043	Combat Machete G	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301071	Sheep hammer	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104143	KrissSuperV_Champion_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
103131	AUG A3 LATIN3	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
202008	Dessert Eagle Gold	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
106007	870MCS_IN_MODE	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
103089	AUG-A3_Gold_Non	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301037	BallisticKnife_GRS	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301074	ChineseCleaver_CNY-2015_DUMMY	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301060	ChineseCleaver_DUMMY	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301105	Cutlass_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
202048	DesertEagle_BR_Camo	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
202051	DesertEagle_G_ESports	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
202032	DesertEagle_GRS	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
315007	Dual_BoneKnife_GRS2	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301063	Field_Shovel_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301081	Field_Shovel_Royal_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301072	Goat_Hammer_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301099	HairDryer_DUMMY	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
407048	K-413_4Game-SE	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
407017	K-413_T	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
407019	K-413_Traditional	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104102	KrissSuperV_4th_Anniversary_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104224	KrissSuperV_Basketball_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104040	KrissSuperV_Black_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104091	KrissSuperV_Black_P_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104173	KrissSuperV_CNY-2015_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104171	KrissSuperV_CoupleBreaker_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104018	KrissSuperV_Cupid_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104246	KrissSuperV_DFN_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104012	KrissSuperV_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104030	KrissSuperV_Dummy_D	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104051	KrissSuperV_ESports_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104073	KrissSuperV_EV_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104019	KrissSuperV_Event	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104156	KrissSuperV_G_ESports_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104094	KrissSuperV_GRS_EV_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104176	KrissSuperV_GRS2_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104088	KrissSuperV_GSL_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104131	KrissSuperV_GSL2014_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104238	KrissSuperV_Halloween_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104197	KrissSuperV_Harimau_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104061	KrissSuperV_IC_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104127	KrissSuperV_Inferno_DUMMY	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104133	KrissSuperV_Midnight_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104150	KrissSuperV_Midnight_NonLogo_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104254	KrissSuperV_Monkey_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104179	KrissSuperV_NEWBORN_2015_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104243	KrissSuperV_Obsidian_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104186	KrissSuperV_Ongame_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104104	KrissSuperV_PBIC2013_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104217	KrissSuperV_PBIC2015_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104206	KrissSuperV_PBNC2015_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104184	KrissSuperV_PBNC6_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104154	KrissSuperV_PBSC2014_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104208	KrissSuperV_PBTC2015_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104152	KrissSuperV_PC_Cafe_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104189	KrissSuperV_Redemption_DUMMY	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104044	KrissSuperV_Sakura_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104222	KrissSuperV_Sheep_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104109	KrissSuperV_SILENCE_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104236	KrissSuperV_Steam_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104192	KrissSuperV_Summer_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104158	KrissSuperV_Toy_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104111	KrissSuperV_Turkey_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104145	KrissSuperV_WOE_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104169	KrissSuperV_Xmas_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104250	KrissSuperV_Xmas2015_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
315006	M-9_Dual_PBNC	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301042	M-9_PBNC	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301125	M-9_VeraCruz2016	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301090	Madness_Arabian_Sword	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301088	Madness_FangBlade	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301092	Madness_GH5007	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301089	Madness_Keris	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301086	Madness_Kukrii	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301006	MiniAxe_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301013	MiniAxe_Dummy_D	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301028	MiniAxe_Dummy_EV	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301027	MiniAxe_EV	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301121	Monkey_Hammer_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104226	OA93_Basketball_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104248	OA93_DFN_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104135	OA93_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104137	OA93_Gold_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104181	OA93_GSL2015_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104199	OA93_Independence_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104215	OA93_PBNC2015_US_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104204	OA93_PBST2015_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
104160	OA93_Q_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
103156	Pindad_SS2_V4_Gold_GW	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
407022	Sepaktakraw_Grenade	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
407021	ShuttleCock_Grenade	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
301107	Kunai	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
528001	Medical Kit	2	86400,604800,2592000	150,450,1500	0,0,0	0	0	t	0	0	0	0	2	04,08,12
528002	Halloween Medical Kit	2	86400,604800,2592000	250,750,2500	0,0,0	0	0	t	0	0	0	0	2	04,08,12
103174	XM8	2	86400,172800,604800,2592000	280,0,840,2800	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
103223	M14 EBR	2	86400,604800,2592000	350,1050,3500	0,0,0	0	0	t	0	0	0	0	2	04,08,12
106020	Kel-Tec KSG	2	86400,259200,604800,2592000	450,0,1400,4500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
202022	Colt 45	2	86400	0	1	0	0	t	0	0	0	0	2	04
3000053	RASCAL Key chain	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3000054	RASCAL Wolf Face	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3000061	PBJOC2020 Lapel Soldier	2	259200,604800,2592000	93,189,675	0,0,0	0	1	t	0	0	0	0	2	06,08,12
3000059	PBJOC2020 Soldier	2	259200,604800,2592000	93,189,675	0,0,0	0	1	t	0	0	0	0	2	06,08,12
3600042	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
104055	KrissSuperV_Vector_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
301016	BoneKnife	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
601037	Worldcup Tarantula	2	86400,259200,604800,2592000	380,650,1300,2850	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
2200001	Tutorial Mission Card	1	1	500	0	0	0	t	0	0	0	0	2	51
2200002	Dino Tutorial Mission Card	1	1	1200	0	0	0	t	0	0	0	0	2	51
2200003	Human Tutorial Mission Card	1	1	2000	0	0	0	t	0	0	0	0	2	51
2600002	Unk Mission Card	1	1	0	35000	0	0	t	0	0	0	0	2	01
2600003	Unk Mission Card	1	1	0	35000	0	0	t	0	0	0	0	2	01
2600004	Unk Mission Card	1	0,1	2500,0	0,5500	0	0	t	0	0	0	0	2	00,51
2600005	Assault Mission Card	1	1,1	0,0	5000,5000	0	0	t	0	0	0	0	2	00,51
2600006	Battalion Mission Card	1	1,1	0,0	5000,5000	0	0	t	0	0	0	0	2	00,51
2600007	Invasion Mission Card	1	1,1	0,0	5000,5000	0	0	t	0	0	0	0	2	00,51
2600008	Defence Mission Card	1	1,1	0,0	5400,5400	0	0	t	0	0	0	0	2	00,51
2600009	Explosion Mission Card	1	1,1	0,0	5800,5800	0	0	t	0	0	0	0	2	00,51
2600010	Supression Mission Card	1	1,1	0,0	8300,8300	0	0	t	0	0	0	0	2	00,51
2600011	Special Force Mission Card	1	1,1	0,0	11000,11000	0	0	t	0	0	0	0	2	00,51
2600012	Def Recon Mission Card	1	1,1	0,0	11400,14000	0	0	t	0	0	0	0	2	00,51
2600013	Unk Mission Card (Event)	1	1	0	50000	0	0	t	0	0	0	0	2	01
2600014	Dino Mission Card Card	1	1,1	0,0	5500,5500	0	0	t	0	0	0	0	2	00,51
2600015	Human Mission Card	1	1,1	0,0	5000,5000	0	0	t	0	0	0	0	2	00,51
2600016	Unk Mission Card (Event)	1	1,1	0,0	6500,9500	0	0	t	0	0	0	0	2	00,51
2600017	Unk Mission Card (Event)	1	1,1	0,0	6000,9000	0	0	t	0	0	0	0	2	00,51
800157	Latin Peru  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3000013	Ninja Dart	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
3000014	Ninja SD badge	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
3000015	Ninja SD Character	2	86400,604800,2592000	100,300,1000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
3000055	Eagle PBOC2020	2	259200,604800,2592000	93,189,675	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3000052	RASCAL Wolf	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3600007	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600008	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600009	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600010	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600011	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600012	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600013	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600014	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600015	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600016	 Season Challenge Pass	1	1	5300	0	0	0	t	0	0	0	0	2	00
3600017	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600018	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600019	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600020	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600021	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600022	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600023	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600025	 Season Challenge Pass	1	1	1	0	0	0	t	0	0	0	0	2	00
3600026	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600027	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600028	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600029	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600030	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600031	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600032	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600033	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600034	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600035	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600036	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600037	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600038	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600039	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600043	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600044	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600045	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600046	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600048	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600049	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600050	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600051	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600052	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600053	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600054	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600055	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600056	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600057	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600058	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600059	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600060	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600061	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600062	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600063	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600064	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600065	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600066	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600067	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600068	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600069	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600071	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600072	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600073	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600074	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600075	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600076	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600077	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600078	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600079	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600080	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600081	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600082	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600083	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600084	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600085	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600086	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600089	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600090	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600091	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600092	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600093	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600094	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600095	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600096	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600097	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600098	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600099	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
103201	AUG A3 Ecuador	2	259200,604800,2592000	93,189,675	0,0,0	0	2	t	0	0	0	0	2	06,08,12
214007	Hk45 Dual	1	100	0	35000	0	0	t	0	0	0	0	2	01
508002	FlashBang	1	100,500	0,0	2250,10500	0	0	t	0	0	0	0	2	61,63
3600006	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600024	 Season Challenge Pass	1	1	10600	0	0	0	t	0	0	0	0	2	00
3600047	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600070	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3600087	 Season Challenge Pass	1	1	5000	0	0	0	t	0	0	0	0	2	00
3400345	NameCard Hilal  	2	259200,604800,2592000	93,189,675	0,0,0	0	1	t	0	0	0	0	2	06,08,12
800019	Death Mask  	2	86400,259200,604800,2592000	250,0,750,2500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
800020	Frail Skull Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800022	Black Mask  	2	7200,86400,172800,259200	0,0,0,0	1,1,1,1	0	0	t	0	0	0	0	2	02,04,05,06
800030	Jason Mask  	2	86400,604800,2592000	160,455,1445	0,0,0	0	0	t	0	0	0	0	2	04,08,12
800033	Red Cross Mask  	2	86400,259200,604800,2592000	170,0,510,1700	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
800113	Pierrot Mask  	2	86400,259200,604800,2592000	300,0,900,3000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
800131	Belorus Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800139	Latin Bahamas  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800140	Latin Bolivia  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800141	Latin Cayman  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800144	Latin Costarica  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800145	Latin Honduras  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800146	Latin Jamaica  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800147	Latin Mexico  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800148	Latin Nicaragua  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800149	Latin Panama  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800150	Latin Paraguay  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800151	Latin Dominican  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800153	Latin FR Guyana  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800154	Latin Guatemala  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800155	Latin Guyana  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800156	Latin Haiti  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800158	Latin Puertorico  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800159	Latin Suriname  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800161	Latin Uruguay  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800162	Latin Venezuela  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800163	Latin Argentina  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800165	Canada Mask  	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
800296	Zombie Mask  	2	86400,604800,2592000	235,675,2125	0,0,0	0	0	t	0	0	0	0	2	04,08,12
800319	Skull Mask  	2	259200,345600,2592000,5184000	0,0,3000,5400	1,1,0,0	0	0	t	0	0	0	0	2	06,15,12,26
800198	IC'12 Mask  	2	2592000,5184000	1500,2700	0,0	0	0	t	0	0	0	0	2	12,26
800302	Cobra Mask  	2	2592000,5184000	3000,5400	0,0	0	0	t	0	0	0	0	2	12,26
103199	AUG A3 Mexico	2	259200,604800,2592000	93,189,675	0,0,0	0	2	t	0	0	0	0	2	06,08,12
602035	Leopard Special Team	2	86400,172800,604800,2592000	280,0,1400,4200	0,1,0,0	0	0	t	0	0	0	0	2	04,05,08,12
3400298	NameCard 2023 U20 WC  	2	2592000	0	1000	0	1	t	0	0	0	0	2	12
3400294	NameCard WBC2023  	2	259200,604800,2592000	93,189,675	0,0,0	0	1	t	0	0	0	0	2	06,08,12
3400324	NameCard Summer2024	2	259200,604800,2592000	93,189,675	0,0,0	0	1	t	0	0	0	0	2	06,08,12
213001	P99&HAK	1	100,500	0,0	6000,28000	0	0	t	0	0	0	0	2	61,63
1800048	Reset History	1	1	3000	0	0	0	t	0	0	0	0	2	51
1800050	Reset Escape	1	1	6000	0	0	0	t	0	0	0	0	2	51
1800052	Change Clan Mark	1	1	3000	0	0	0	t	0	0	0	0	2	51
1800053	Reset Clan History	1	1	5000	0	0	0	t	0	0	0	0	2	51
1800055	Clan Member +50	1	1	3000	0	0	0	t	0	0	0	0	2	51
3000057	Eagle Head	2	259200,604800,2592000	93,189,675	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3400002	 Moon NameCard	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400003	 Flag of Russia	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400004	 Flag of Turkey	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3400005	 Flag of Indonesia	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400006	 Flag of U.S.A.	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3400007	 Flag of Thailand	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3400008	 Flag of Phillippines	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3400009	 Flag of Taiwan	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3400011	 Flag of Argentina	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3400012	 Flag of Pakistan	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3400013	 Flag of Singapore	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3400014	 Flag of Czech	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3400015	 Flag of Azerbaijan	2	259200,604800,2592000	76,159,475	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3400050	 Sunrise NameCard	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
601024	Reinforced_Bella	2	86400,604800,2592000	1000,5000,15000	0,0,0	0	0	t	0	0	0	0	2	01,08,12
3000064	ACC_F_Jakarta2020	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000121	ACC_S_A3	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000128	ACC_S_AttackAllAround2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000084	ACC_S_Berserker_Red	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000085	ACC_S_Berserker_Yellow	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000146	ACC_S_Bio_Chip_Blue	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000145	ACC_S_Bio_Chip_Green	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000144	ACC_S_Bio_Chip_Red	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000076	ACC_S_Christmas2021	2	259200,604800,2592000	150,300,1000	0,0,0	0	0	t	0	0	0	0	2	06,08,12
3000134	ACC_S_Clown	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000137	ACC_S_CombatDiver_Bronze	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000135	ACC_S_CombatDiver_Gold	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000136	ACC_S_CombatDiver_Silver	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000107	ACC_S_Comeback	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000131	ACC_S_DarkBlue_Rose	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000132	ACC_S_DarkPurple_Rose	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000133	ACC_S_DarkRed_Rose	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000087	ACC_S_Emerald	2	2592000	2000	0	0	0	t	0	0	0	0	2	12
3000081	ACC_S_Equanimity	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000119	ACC_S_FlashLight_Green	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000120	ACC_S_FlashLight_Red	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000118	ACC_S_FlashLight_White	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000159	ACC_S_Astel_Pink	2	2592000	0	1000	0	2	t	0	0	0	0	2	12
3000160	ACC_S_Astel_Yellow	2	2592000	0	1000	0	2	t	0	0	0	0	2	12
3000127	ACC_S_GhillieSuit_Sniper_Leaf	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000126	ACC_S_GhillieSuit_Sniper_Sand	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000125	ACC_S_GhillieSuit_Sniper_Snow	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000153	ACC_S_Hwarang_Blue	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000151	ACC_S_Hwarang_Red	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000152	ACC_S_Hwarang_Yellow	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000072	ACC_S_Indomaret	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000063	ACC_S_Jakarta2020	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000112	ACC_S_Katana_Akai	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000110	ACC_S_Katana_Aoi	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000111	ACC_S_Katana_Midori	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000103	ACC_S_Knight_Blue	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000101	ACC_S_Knight_Red	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000102	ACC_S_Knight_Yellow	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000122	ACC_S_Ninjastar_Blue	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000123	ACC_S_Ninjastar_Green	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000124	ACC_S_Ninjastar_Red	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000108	ACC_S_OP3K	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000129	ACC_S_PAP2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000130	ACC_S_Pegasus	2	2592000	2000	0	0	0	t	0	0	0	0	2	12
3000147	ACC_S_PunkWave	2	2592000	2000	0	0	0	t	0	0	0	0	2	12
3000100	ACC_S_Rafflesia	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000113	ACC_S_RedbackSpider	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
601032	REBEL_Female_GRS	2	86400,604800,2592000	0,0,0	70,330,1000	0	0	t	0	0	0	0	2	04,08,12
3000082	ACC_S_RMD22_Lamp	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000090	ACC_S_Sorceress_Blue	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000088	ACC_S_Sorceress_Red	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000089	ACC_S_Sorceress_Yellow	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000140	ACC_S_Squid_Game_Blue	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000139	ACC_S_Squid_Game_Green	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000138	ACC_S_Squid_Game_Red	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000104	ACC_S_Tactical_Bronze	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000106	ACC_S_Tactical_Gold	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000105	ACC_S_Tactical_Silver	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000077	ACC_S_Tiger	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000154	ACC_S_Turkey_Balloon	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000071	ACC_S_Vidio	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000109	ACC_S_WhoCares	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000114	ACC_T_2024Anniversary	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000062	ACC_T_Jakarta2020	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
2700001	A_E_Beret_Black	2	259200,345600,604800,2592000	0,0,0,0	1,1,1,1	0	0	t	0	0	0	0	2	06,15,08,12
2700002	A_E_Beret_Brazil	2	86400,259200,604800,2592000	170,0,510,1700	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
2700012	A_E_Beret_PBNC5	2	86400,259200	0,0	1,1	0	0	t	0	0	0	0	2	04,06
2700013	A_E_Beret_PBTN	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
2700008	A_E_Beret_S-General	2	86400,604800,2592000	0,0,0	1,1,1	0	0	t	0	0	0	0	2	04,08,12
2700010	A_E_Beret_Turkey	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
2700019	A_E_Beret_VeraCruz2016	2	86400,259200,604800,2592000	0,340,510,1700	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
800292	A_F_Jason_Azerbaijan	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800202	A_F_Jason_Black_EV	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800213	A_F_Jason_BlackSnake	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800335	A_F_Jason_BRClown	2	86400,259200,604800,2592000	150,0,450,1500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
800337	A_F_Jason_Chain	2	86400,604800,2592000	150,450,1500	0,0,0	0	0	t	0	0	0	0	2	04,08,12
800334	A_F_Jason_Furious	2	86400,259200,604800,2592000	150,0,450,1500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
800275	A_F_Jason_GRS2	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800241	A_F_Jason_GSL2014	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800276	A_F_Jason_GSL2015	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800322	A_F_Jason_ID_1stAnni	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800168	A_F_Jason_Indonesia	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800293	A_F_Jason_Latin3	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800269	A_F_Jason_Latin3_NonLogo	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800294	A_F_Jason_Latin3_Premium	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800270	A_F_Jason_Latin3_Premium_Non-Logo	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800274	A_F_Jason_Latin4_Premium	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800306	A_F_Jason_Latin5	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800305	A_F_Jason_Latin5_Premium	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800328	A_F_Jason_Liberty	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800297	A_F_Jason_Madness	2	86400,172800,259200,604800	0,0,0,0	1,1,1,1	0	0	t	0	0	0	0	2	04,05,06,08
800273	A_F_Jason_Mask_Latin4	2	86400,259200,604800,2592000	250,0,750,2500	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
800340	A_F_Jason_NightHunter	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800277	A_F_Jason_Ongame	2	86400,172800,259200	0,0,0	1,1,1	0	0	t	0	0	0	0	2	04,05,06
800278	A_F_Jason_Ongame_Premium	2	86400,259200,604800,2592000	300,0,900,3000	0,1,0,0	0	0	t	0	0	0	0	2	04,06,08,12
800316	A_F_Jason_PBGC	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800215	A_F_Jason_PBNC4	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800217	A_F_Jason_PBSC2013	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800282	A_F_Jason_PBST2015	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800332	A_F_Jason_PBST2016	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800286	A_F_Jason_PBTC2015	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800287	A_F_Jason_PBTC2015_Half	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800331	A_F_Jason_PBTC2016	2	86400,604800,2592000	300,900,3000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
800333	A_F_Jason_PBTC2016_Half	2	86400,604800,2592000	300,900,3000	0,0,0	0	0	t	0	0	0	0	2	04,08,12
800336	A_F_Jason_Skull_Half	2	86400,604800,2592000	150,450,1500	0,0,0	0	0	t	0	0	0	0	2	04,08,12
800266	A_F_Jason_Soccer_Canary	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800263	A_F_Jason_Soccer_Eagle	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800265	A_F_Jason_Soccer_Lion	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800264	A_F_Jason_Soccer_Storm	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800260	A_F_Jason_Sol_Premium	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800279	A_F_Jason_Songkran2015	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
800301	A_F_Jason_VeraCruz	2	86400,259200,864000	0,0,0	1,1,1	0	0	t	0	0	0	0	2	04,06,09
700126	A_H_BA_Egg	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700129	A_H_BC_DinoSkull	2	86400,259200,604800,2592000	300,500,750,2500	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
700138	A_H_BD_ChineseHat-CTF+ChineseHat-FR	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700150	A_H_BE_ChineseHat2-CTF+ChineseHat2-FR	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700142	A_H_BG_Fes-Hat-CTF+Fes-Hat-FR	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700141	A_H_BH_Hair-Band-CTF+Hair-Band-FR_GW	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700152	A_H_BW_GRS-White	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700153	A_H_BX_GRS-Red	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700154	A_H_BY_GRS-Gold	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700175	A_H_CE_Egg-Viper	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700172	A_H_CF_Egg-DFox	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700167	A_H_CJ_LionFlame	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700168	A_H_CK_Harimau	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700170	A_H_CM_Paper-Hat	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700197	A_H_CV_Tiger_Deluxe	2	86400,604800,2592000	380,1140,3800	0,0,0	0	0	t	0	0	0	0	2	04,08,12
700179	A_H_Gatotkaca	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700180	A_H_Gatotkaca_Gold	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700206	A_H_Kitsune	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700128	A_H_Red-Devil	2	86400,259200,604800,2592000	0,500,750,2500	1,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
700135	A_H_Sheep	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
700122	A_H_Skull	2	86400,259200,604800,2592000	285,600,900,3000	0,0,0,0	0	0	t	0	0	0	0	2	04,06,08,12
3400299	NameCard_1_2023Anniv	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400058	NameCard_10thConfetti	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400300	NameCard_2_2023Anniv	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400249	NameCard_2022Anniv	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500009	NameCard_2022Anniv_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400317	NameCard_2024Anniversary	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400113	NameCard_4Q_BlueBaroque	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400111	NameCard_4Q_BlueParticle	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400115	NameCard_4Q_ColorfulParticle	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400126	NameCard_4Q_GoldFireworks	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400117	NameCard_4Q_GoldParticle	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400133	NameCard_4Q_Handgun	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400123	NameCard_4Q_KindomofFire	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400130	NameCard_4Q_KingdomofIce	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500002	NameCard_4Q_KingdomofIce_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400132	NameCard_4Q_KingdomofSand	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400124	NameCard_4Q_LavaFireRain	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400110	NameCard_4Q_OrangeParticle	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400128	NameCard_4Q_PoisonousSnake	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400118	NameCard_4Q_PrisonofDeath	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400129	NameCard_4Q_PurpleLeather	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400116	NameCard_4Q_PurpleParticle	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400121	NameCard_4Q_Rainbowwave	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400114	NameCard_4Q_RedBaroque	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400119	NameCard_4Q_RedGun	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400112	NameCard_4Q_RedParticle	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400125	NameCard_4Q_SilverSnake	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400127	NameCard_4Q_SkullAndDeath	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400122	NameCard_4Q_Space	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400120	NameCard_4Q_Waterwave	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400232	NameCard_7th_Seiryu_Onemore	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400062	NameCard_9th_Anniversary	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400311	NameCard_A3	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400319	NameCard_A3_PBL_Winner_Basic	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400141	NameCard_AltruistClanMember	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500003	NameCard_Ankara_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400151	NameCard_Ankaragucu	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400331	NameCard_AoeXe_Basic	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400208	NameCard_ArabEmirates	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400178	NameCard_Aries	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400213	NameCard_AttackAllAround	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400327	NameCard_AttackAllAround2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400284	NameCard_Autumn_RU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400156	NameCard_Baku	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400229	NameCard_BananaTree	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400205	NameCard_Belgium	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400149	NameCard_Besiktas	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400108	NameCard_BeyondLimits	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400071	NameCard_BRIX	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400072	NameCard_BRIXCAKE	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400136	NameCard_BulletMaster	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400342	NameCard_Butterfly	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400157	NameCard_Canakkale	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400181	NameCard_Cancer	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400173	NameCard_Capricorn	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400325	NameCard_Carnival	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400344	NameCard_Casual_Influencer	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500007	NameCard_Cendrawasih_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400187	NameCard_ChampionRookie	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400142	NameCard_ClanBomber	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400144	NameCard_ClanOwl	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400240	NameCard_ClanWar2022	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400334	NameCard_ClanWar2024	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400335	NameCard_Clown	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400302	NameCard_Comeback_2nd	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500010	NameCard_Crow_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400320	NameCard_Dark_Cupid	2	2592000	2000	0	0	0	t	0	0	0	0	2	12
3400312	NameCard_DarkHorse	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400230	NameCard_DashHeart	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500011	NameCard_DashHeart_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400332	NameCard_Division_Tournament	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400158	NameCard_Dlyarbakir	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400207	NameCard_Egypt_Flag	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400266	NameCard_Element_Fire	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400296	NameCard_Element_Light	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400297	NameCard_Element_Nature	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400241	NameCard_Element_Water	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400251	NameCard_Emerald	2	2592000	2000	0	0	0	t	0	0	0	0	2	12
3400199	NameCard_England	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400236	NameCard_Equanimity_Guardian_Evil	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400234	NameCard_Equanimity_MGA	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400211	NameCard_EU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400291	NameCard_Explosion_RU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400292	NameCard_Fire_RU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400313	NameCard_FiveChainz	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400314	NameCard_FlyToMoon	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400202	NameCard_France	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400078	NameCard_FriendBest	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400248	NameCard_G9	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400152	NameCard_Galatasaray	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400160	NameCard_Gaziantap	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400180	NameCard_Gemini	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400198	NameCard_Germany	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400323	NameCard_GGC	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400189	NameCard_GoodUser	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400074	NameCard_GrenadeBest	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400274	NameCard_Halloween2022	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400358	NameCard_Halloween2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400059	NameCard_HappyBirthday	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400161	NameCard_Hatay	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400301	NameCard_Hawaii_Summer2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400076	NameCard_HeadshotBest	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400206	NameCard_Hungary	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400081	NameCard_ID_GoldGaruda	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400084	NameCard_ID_Map	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400295	NameCard_ID_Mudik	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400082	NameCard_ID_Paskibra	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400060	NameCard_ID_PBNC2019	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400083	NameCard_ID_Revolusi	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400279	NameCard_ID_Unipin	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400069	NameCard_Independence817	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400217	NameCard_Indomaret	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400289	NameCard_INN_RU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400162	NameCard_Istanbul	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400197	NameCard_Italy	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400243	NameCard_Italy_Milan	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400244	NameCard_Italy_Napoli	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400247	NameCard_Italy_Palermo	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400246	NameCard_Italy_Roma	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400245	NameCard_Italy_Torino	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400163	NameCard_Izmir	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500020	NameCard_Job_Archer_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3500021	NameCard_Job_Archer_Star_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3400250	NameCard_Job_Berserker	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500008	NameCard_Job_Berserker_PER	2	1	999999	0	0	0	t	0	0	0	0	2	00
3500013	NameCard_Job_Sorceress_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3500014	NameCard_Job_Sorceress_Star_PER	2	1	999999	0	0	0	t	0	0	0	0	2	00
3500015	NameCard_Job_Sorceress_Star1_PER	2	1	999999	0	0	0	t	0	0	0	0	2	00
3500016	NameCard_Job_Sorceress_Star2_PER	2	1	999999	0	0	0	t	0	0	0	0	2	00
3500017	NameCard_Job_Sorceress_Star3_PER	2	1	999999	0	0	0	t	0	0	0	0	2	00
3500018	NameCard_Job_Sorceress_Star4_PER	2	1	999999	0	0	0	t	0	0	0	0	2	00
3500019	NameCard_Job_Sorceress_Star5_PER	2	1	999999	0	0	0	t	0	0	0	0	2	00
3400164	NameCard_Kayseri	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400186	NameCard_KingOfKing	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400073	NameCard_KnifeBest	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400165	NameCard_Konya	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400214	NameCard_LamphunTheerathonEsportsLady	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400137	NameCard_LastManStanding	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400146	NameCard_Lebaran2020	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400182	NameCard_Leo	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400184	NameCard_Libra	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400351	NameCard_Lotus	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400322	NameCard_Malaysia	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400143	NameCard_MasterOfClans	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400138	NameCard_MasterOfMelee	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400075	NameCard_MaxkillBest	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400339	NameCard_Mecha	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400340	NameCard_Mecha_Black	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400166	NameCard_Mersin	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400079	NameCard_MissionBest	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400200	NameCard_Netherlands	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400228	NameCard_NewYear2022	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500012	NameCard_NewYear2022_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400139	NameCard_NinjaDefuse	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400304	NameCard_OP3K	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400352	NameCard_Orangutan	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400328	NameCard_PAP2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400252	NameCard_PB_BlueLight	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400253	NameCard_PB_ChickenMockery	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400254	NameCard_PB_ColorFirecracker	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400257	NameCard_PB_Flirt	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400262	NameCard_PB_GoldenLight	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400255	NameCard_PB_GoldFirecracker	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400261	NameCard_PB_Ice	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400259	NameCard_PB_PBBullet	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400260	NameCard_PB_PBPink	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400256	NameCard_PB_Question	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400290	NameCard_PB_RU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400258	NameCard_PB_Screaming	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400263	NameCard_PB_Sign	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400265	NameCard_PB_Stop	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400264	NameCard_PB_X	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400087	NameCard_PBCL	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400355	NameCard_PBCWALLSTAR	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400280	NameCard_PBIC2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400092	NameCard_PBLTC_1stEsport	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400093	NameCard_PBLTC_AAA	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400088	NameCard_PBLTC_CrystalByCougar	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400094	NameCard_PBLTC_EXE	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400095	NameCard_PBLTC_ExperiencePlan	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400090	NameCard_PBLTC_illuminate	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400089	NameCard_PBLTC_LadyOutdoor	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400096	NameCard_PBLTC_Logitech	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400097	NameCard_PBLTC_lucidDream	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400098	NameCard_PBLTC_TokioStriker_M	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400091	NameCard_PBLTC_TokioStriker_W	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400218	NameCard_PBNC2021	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400273	NameCard_PBNC2022	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400361	NameCard_PBNC2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400338	NameCard_PBNC2025_XV	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400363	NameCard_PBNC2026_XVI	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400109	NameCard_PBOC2020	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400267	NameCard_PBOC2022	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400305	NameCard_PBOC2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400354	NameCard_PBOC2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400359	NameCard_PBSEA2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400221	NameCard_PBTC2021	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500004	NameCard_PBTC2021_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400222	NameCard_PBTC2021_SeasonChallenge	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500005	NameCard_PBTC2021_SeasonChallenge_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400223	NameCard_PBTC2021_SeasonMaster	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3500006	NameCard_PBTC2021_SeasonMaster_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400329	NameCard_Pegasus	2	2592000	2000	0	0	0	t	0	0	0	0	2	12
3400350	NameCard_Persian	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400061	NameCard_PH_Independence2	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400177	NameCard_Pisces	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400077	NameCard_PlaytimeBest	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400204	NameCard_Poland	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400224	NameCard_Police	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400349	NameCard_Popcorn	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400201	NameCard_Portugal	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400330	NameCard_Pro_Influencer	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400333	NameCard_Pro_Tournament	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400341	NameCard_PunkWave	2	2592000	2000	0	0	0	t	0	0	0	0	2	12
3400237	NameCard_Querencia_Neverland713	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400278	NameCard_Rafflesia	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400310	NameCard_RedbackSpider	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400064	NameCard_RedZone	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400356	NameCard_Reformatio2024	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400242	NameCard_RMD22	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400210	NameCard_Romania	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400188	NameCard_Rookie	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400235	NameCard_Royal_Raftel	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400175	NameCard_Sagittarius	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400209	NameCard_SaudiArabia	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400185	NameCard_Scorpio	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400293	NameCard_SeasonGames_RU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400343	NameCard_Semi_Pro_Influencer	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400275	NameCard_Shoot_Fire	2	604800,2592000	0,0	12000,32000	0	0	t	0	0	0	0	2	08,12
3400276	NameCard_Shoot_Tornado	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400140	NameCard_SniperMaster	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400285	NameCard_Winter_RU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400238	NameCard_SPCL	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400282	NameCard_Spring_RU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400321	NameCard_Spring2024	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400286	NameCard_SpringHearts_RU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400336	NameCard_Squid_Game2024	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400225	NameCard_SquidGame	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400268	NameCard_Star1	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400269	NameCard_Star2	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400270	NameCard_Star3	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400271	NameCard_Star4	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400272	NameCard_Star5	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400283	NameCard_Summer_RU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400353	NameCard_Summer2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400167	NameCard_Sumqayit	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400203	NameCard_Switzerland	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400346	NameCard_T-Rex2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400326	NameCard_Taiwan2024	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400318	NameCard_Takjil	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400179	NameCard_Taurus	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400309	NameCard_TH_GZ-GAMING	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400308	NameCard_TH_PAP	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400316	NameCard_TH_PBCWPL2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400281	NameCard_TH_PBIC2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400357	NameCard_TheerathonFive2024	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400086	NameCard_Tokopedia	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400100	NameCard_Tokopedia_Default	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400150	NameCard_Trabzonspor	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400226	NameCard_turofwar	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400348	NameCard_Unix_Paradise	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400212	NameCard_Vidio	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400080	NameCard_VIPBest	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400239	NameCard_Viper_Noki	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400183	NameCard_Virgo	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400288	NameCard_VS_INN_RU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400287	NameCard_VS_RU	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400231	NameCard_WhiteTiger	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400306	NameCard_WhoCares_Basic	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400307	NameCard_WhoCares_Deluxe	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400063	NameCard_Wilderness	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400315	NameCard_Wiwake	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400360	NameCard_Wraith	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400227	NameCard_X-MAS2021	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400277	NameCard_X-MAS2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400337	NameCard_X-MAS2024	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400362	NameCard_X-MAS2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3400303	NameCard_Zebra	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200123	10thAnni_Anniversary	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200120	10thAnni_Female_Party	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200122	10thAnni_HappyBirthday	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200121	10thAnni_Male_Party	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200197	11thAnniversary	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200380	2024Anniversary	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300002	4Q_SkullAndDeath_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200203	Adanallylk	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300040	AeroStrikeCorps_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200199	Agabee	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200209	Aglama	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200204	Angara	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200388	AoeXe_Basic	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300032	Badminton_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200200	BakuBalasi	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200201	Barrett	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200382	BR_Dark_Cupid	2	2592000	2000	0	0	0	t	0	0	0	0	2	12
3200205	BursaCocugu	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200395	Butterfly	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300030	Climbing_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200389	Clown	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200308	Dalgona_Circle	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200312	Dalgona_PB	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200310	Dalgona_Star	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200309	Dalgona_Triangle	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200311	Dalgona_Umbrella	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200317	DashHeart	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200352	Element_Fire	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200368	Element_Light	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200369	Element_Nature	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200319	Element_Water	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200351	Emerald	2	2592000	2000	0	0	0	t	0	0	0	0	2	12
3200124	ESports_PBNC2019	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300038	Astel_Dasom_PER	2	2592000	0	1000	0	2	t	0	0	0	0	2	12
3300039	Astel_Gowoon_PER	2	2592000	0	1000	0	2	t	0	0	0	0	2	12
3200210	GelGel	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200171	GM_BombDefuse	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200169	GM_BombFirst	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200172	GM_BombMVP	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200170	GM_BombPlant	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200173	GM_BombWinner	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200178	GM_DeathBlue	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200174	GM_DeathFirst	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200175	GM_DeathLast	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200176	GM_DeathMVP	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200177	GM_DeathRed	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200202	Goztepe	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200354	Halloween2022	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300028	Halloween2024	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200406	Halloween2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300035	Hwarang_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200279	ID_AmpunBangJago	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200280	ID_AwwMaluBanget	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200281	ID_Biasalah	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200298	ID_BOMDIJUS	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200386	ID_Carnival	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200305	ID_Cendrawasih	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300003	ID_Cendrawasih_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200372	ID_Comeback	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200318	ID_Equanimity	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200220	ID_EZ	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200219	ID_FISH	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200299	ID_GGWP	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200300	ID_GITUDOANG	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200135	ID_Independence817	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200303	ID_Indomaret	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200218	ID_IRIBILANGBOS	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200196	ID_Jakarta2020	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200282	ID_JanganNangis	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200283	ID_janganNyender	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200301	ID_KAMUJAHAT	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200284	ID_KenaMental	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200285	ID_KentangBosku	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200286	ID_KerasinDong	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200288	ID_LahKokNgamok	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200289	ID_Lembek	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200402	ID_Lotus	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200393	ID_Mecha	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200290	ID_Meresahkan	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200367	ID_Mudik	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200291	ID_MulaiAktifYabund	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200374	ID_OP3K	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200403	ID_Orangutan	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200136	ID_Paskibra	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200304	ID_PBNC2021	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200392	ID_PBNC2025_XV	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200410	ID_PBNC2026_XVI	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200387	ID_Pegasus	2	2592000	2000	0	0	0	t	0	0	0	0	2	12
3200401	ID_Persian	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200400	ID_Popcorn	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200362	ID_Rafflesia_Brazil	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200363	ID_Rafflesia_English	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200358	ID_Rafflesia_Indonesia	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200360	ID_Rafflesia_Russia	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200359	ID_Rafflesia_Thai	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200361	ID_Rafflesia_Turkey	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200137	ID_Revolusi	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200320	ID_RMD22	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200292	ID_Santuy	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200302	ID_SIAPBANGJAGO	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200293	ID_SilakanCobaLagi	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200397	ID_T-Rex2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200381	ID_Takjil	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300026	ID_Takjil_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200294	ID_Tariksis	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200295	ID_TerobosAjalah	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200166	ID_Tokopedia	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200167	ID_Tokopedia_Default	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200296	ID_TQTQ	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200364	ID_Unipin	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200277	ID_Vidio	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200408	ID_Wraith	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200297	ID_YukBisaYuk	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200206	KafKaf	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200213	Kiralik	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200214	Kolsuz	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200189	Lebaran2020	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200211	Mersine	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200316	NewYear2022	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200341	PB_BlueSkull	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200349	PB_Bomb	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200346	PB_D-Fox_Sticker	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200340	PB_Error	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200348	PB_Flag	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200339	PB_Gun	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200345	PB_Hide_Sticker	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200344	PB_Leopard_Sticker	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200342	PB_RedSkull	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200335	PB_Sign	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200337	PB_Stop	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200343	PB_Tarantula_Sticker	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200350	PB_Target	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200338	PB_Toxic	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200347	PB_ViperRed_Sticker	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200336	PB_X	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200142	PBBRIX_Cake	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200141	PBBRIX_Ongame	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200365	PBIC2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200407	PBSEA2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200183	PH_PBOC2020	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200394	PunkWave	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200143	RankingSeason_1Season_Basic	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200144	RankingSeason_1Season_Bronze	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200146	RankingSeason_1Season_Gold	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200147	RankingSeason_1Season_Platinum	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200145	RankingSeason_1Season_Silver	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200148	RankingSeason_1Season_Winner	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200149	RankingSeason_2Season_Basic	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200150	RankingSeason_2Season_Bronze	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200152	RankingSeason_2Season_Gold	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200153	RankingSeason_2Season_Platinum	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200151	RankingSeason_2Season_Silver	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200154	RankingSeason_2Season_Winner	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200155	RankingSeason_3Season_Basic	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200156	RankingSeason_3Season_Bronze	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200158	RankingSeason_3Season_Gold	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200159	RankingSeason_3Season_Platinum	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200157	RankingSeason_3Season_Silver	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200160	RankingSeason_3Season_Winner	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200190	RankingSeason_6Season_Basic	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200191	RankingSeason_6Season_Bronze	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200193	RankingSeason_6Season_Gold	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200194	RankingSeason_6Season_Platinum	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200192	RankingSeason_6Season_Silver	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200195	RankingSeason_6Season_Winner	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200379	RedbackSpider	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200215	Samsun	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200114	SignaturePB_Aggressive	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200115	SignaturePB_Caspian	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200116	SignaturePB_Hudchew	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200117	SignaturePB_KaramaiL	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200118	SignaturePB_Modra	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200216	Sis	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200390	Squid_Game2024	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200313	SquidGame	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200371	Summer2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200404	Summer2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200384	TAM_GGC	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200232	TH_Aquarius	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300006	TH_Aquarius_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200255	TH_Aries	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300009	TH_Aries_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200180	TH_BeyondLimits	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200258	TH_Cancer	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300012	TH_Cancer_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200231	TH_Capricorn	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300005	TH_Capricorn_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200257	TH_Gemini	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300011	TH_Gemini_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200378	TH_GZ-GAMING	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200259	TH_Leo	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300013	TH_Leo_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200261	TH_Libra	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300015	TH_Libra_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200168	TH_ONEKILL	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200377	TH_PAP	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200353	TH_PBNC2022	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200254	TH_Pisces	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300008	TH_Pisces_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200233	TH_Sagittarius	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300007	TH_Sagittarius_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200262	TH_Scorpio	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300016	TH_Scorpio_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200256	TH_Taurus	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300010	TH_Taurus_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200260	TH_Virgo	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300014	TH_Virgo_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200212	Trakya	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200399	Unix_Paradise	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300034	UV_ACE_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200245	UV_AcidPol_Angry	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200246	UV_AcidPol_Appears	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300029	UV_AoeXe_Deluxe_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200275	UV_BC_BurningText	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200273	UV_BC_Lip	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300033	UV_CombatDiver_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200248	UV_D-Fox_Appears	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200252	UV_Hand_V	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200249	UV_Hide_Angry	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200243	UV_Hide_Sneer	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300018	UV_Job_Archer_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200321	UV_Job_Berserker	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300004	UV_Job_Berserker_PER	2	1	999999	0	0	0	t	0	0	0	0	2	00
3300017	UV_Job_Sorceress_PER	2	1	1	1	0	0	t	0	0	0	0	2	00
3200250	UV_Leopard_Despair	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300020	UV_Military_Tactical	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300024	UV_Night_Vision_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300025	UV_Ninja_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200334	UV_PB_BlueHole	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200328	UV_PB_BlueSmoke	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200329	UV_PB_Chicken	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200330	UV_PB_ChickenMockery	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200333	UV_PB_ColorFirecracker	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200325	UV_PB_Fire	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200332	UV_PB_Firecracker	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200324	UV_PB_Flirt	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200331	UV_PB_Footprints	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200322	UV_PB_Question	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200327	UV_PB_RedSmoke	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200323	UV_PB_Screaming	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200326	UV_PB_WhiteSmoke	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300023	UV_PBIC2024_Neon_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200241	UV_Redbulls_Dance	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200251	UV_RedBulls_Laugh	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200244	UV_Rica_Surprise	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300021	UV_Samurai_Girl	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200355	UV_Shoot_Fire	2	604800,2592000	0,0	10000,30000	0	0	t	0	0	0	0	2	08,12
3200356	UV_Shoot_Tornado	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300027	UV_Sniper_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300041	UV_Snowfall_Sovereign_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200383	UV_Spring2024	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200266	UV_TAM_Agabee	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200267	UV_TAM_Aglama	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200269	UV_TAM_Barrett	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200270	UV_TAM_GelGel	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200265	UV_TAM_Sis	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200268	UV_TAM_Trakya	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200247	UV_Tarantula_Sleep	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200242	UV_ViperRed_Surprise	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200376	UV_WhoCares_Deluxe	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300022	UV_WhoCares_Deluxe_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200314	UV_X-MAS2021_Wreath	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200391	UV_X-MAS2024	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200409	UV_X-MAS2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200208	VarDendi	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200217	Vermiycem	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3300031	Weight_Lifting_PER	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200375	WhoCares_Basic	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200357	X-MAS2023	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200373	Zebra	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3200405	Zombie2025	2	2592000	0	1000	0	0	t	0	0	0	0	2	12
3000161	ACC_S_Astel_Blue	2	2592000	0	1000	0	2	t	0	0	0	0	2	12
3300037	Astel_Dajeong_PER	2	2592000	0	1000	0	2	t	0	0	0	0	2	12
700191	A_H_Boonie-Hat_Camo-Soldier	2	100	1000	0	0	0	f	0	0	0	0	2	01
601012	Normal_D-Fox	2	86400	0	1	0	0	f	0	0	0	0	2	04
602013	Normal_Leopard	2	86400	0	1	0	0	f	0	0	0	0	2	04
602025	Reinforced_Chou	2	84600,604800,2592000	1000,5000,15000	0,0,0	0	0	f	0	0	0	0	2	01,08,12
602006	SWAT_Male	2	86400,259200,604800,2592000	100,270,500,2700	0,0,0,0	0	0	f	0	0	0	0	2	01,02,03,04
118078	KrissSuperV_Dual_Cupid	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
118079	KrissSuperV_Dual_Sakura	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	t	0	0	0	0	2	04,08,12
602014	Normal_Hide	2	86400,604800,2592000	0,0,0	70,330,1000	0	0	f	0	0	0	0	2	04,08,12
602033	SWAT_Female_GRS	2	86400,604800,2592000	0,0,0	70,330,1000	0	0	t	0	0	0	0	2	04,08,12
301147	Karambit	2	604800,2592000	1120,3800	0,0	0	0	t	0	0	0	0	2	08,12
602029	Reinforced Hide Combo	2	86400,604800,2592000	420,2500,6300	0,0,0	0	0	t	0	0	0	0	2	04,08,12
1600006		2	2592000	0	1000	0	0	t	0	0	0	0	2	12
119004	DinoTRexHowl	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
119005	DinoTRexCrash	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
202006	P99	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
103099	AK SOPMOD GRS	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104078	P90 PBTN	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
104079	Kriss S.V PBTN	2	259200,604800,2592000	76,159,475	0,0,0	0	0	f	0	0	0	0	2	06,08,12
301109	BoneKnife_Camo-Soldier	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
301040	BoneKnife_GRS	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
301075	BoneKnife_GRS2	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
301102	BoneKnife_PBNC2015	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
104080	KrissSuperV_PBTN_Dummy	2	86400,604800,2592000	0,0,0	100,300,1000	0	0	f	0	0	0	0	2	04,08,12
104004	MP7 Ext.	1	100,500	0,0	7500,35000	0	0	f	0	0	0	0	2	61,63
\.


--
-- TOC entry 6351 (class 0 OID 58240)
-- Dependencies: 338
-- Data for Name: system_shop_effects; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_shop_effects (coupon_id, coupon_name, coupon_count_day_list, price_cash_list, price_gold_list, shop_tag, coupon_visible, discount_percent) FROM stdin;
1700186	Fake Nick (Event)	14	540	0	3	f	0
1700205	Nick Color Border	1,3,7,30	180,320,600,1800	0,0,0,0	0	f	0
1700027	Quick Reload Weapon	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700080	Instant Respawn	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700032	Hollow Point	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700187	Change Muzzle Color	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700035	Increase Grenade Slot	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700036	Jack Hollow Point	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700191	Increase Smoke Slot	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700078	Hollow Point Plus	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700014	Change Crosshair Color	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700064	Quick Respawn 50%	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700077	Quick Respawn 20%	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700011	Free Move, Free Pass	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700017	Get Dropped Weapon	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700008	Ammo Up 40%	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700012	EXP Clan 150%	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700044	Defense Up 10%	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700040	HP Up 5%	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700030	Defense Up 5%	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700028	HP Up 10%	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700201	Season Exp Boos 20	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700202	Season Exp Boos 30	1,3,7,30	180,320,600,1800	0,0,0,0	1	t	0
1700203	Season Exp Boos 50	1,3,7,30	180,320,600,1800	0,0,0,0	1	t	0
1700204	Season Exp Boos 100	1,3,7,30	180,320,600,1800	0,0,0,0	1	t	0
1700009	Fake Rank	1,3,7,30	180,320,600,1800	0,0,0,0	0	f	0
1700010	Fake Nick	1,3,7,30	180,320,600,1800	0,0,0,0	0	f	0
1700026	Quick Change Weapon	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700185	Ammo Up 10%	1,3,7,30	180,320,600,1800	0,0,0,0	0	f	0
1700079	Defense Up 20%	1,3,7,30	180,320,600,1800	0,0,0,0	0	f	0
1700065	Vest 90% (GM)	1,3,7,30	180,320,600,1800	0,0,0,0	4	f	0
1700031	Full Metal Jack	1,3,7,30	180,320,600,1800	0,0,0,0	0	f	0
1700001	EXP Up 110%	1,3,7,30	100,270,500,1500	0,0,0,0	0	t	0
1700002	EXP Up 130%	1,3,7,30	100,270,500,1500	0,0,0,0	0	t	0
1700003	EXP Up 150%	1,3,7,30	100,270,500,1500	0,0,0,0	0	t	0
1700037	EXP Up 200%	1,3,7,30	100,270,500,1500	0,0,0,0	0	t	0
1700119	Point Up 150%	1,3,7,30	180,320,600,1800	0,0,0,0	0	t	0
1700038	Point Up 200%	1,3,7,30	100,270,500,1500	0,0,0,0	0	t	0
1700004	Point Up 130%	1,3,7,30	100,270,500,1500	0,0,0,0	0	t	0
1700006	Change Nick Color	1,3,7,30	180,320,600,1800	0,0,0,0	4	t	0
1700208	ActiveCamouflage 50	1,3,7,30	180,320,600,1800	0,0,0,0	0	f	0
1700209	ActiveCamouflage 99	1,3,7,30	180,320,600,1800	0,0,0,0	0	f	0
1700033	Flashbang Protection	1,3,7,30	180,320,600,1800	0,0,0,0	4	f	0
1700193	Clan Effect	1,3,7,30	180,320,600,1800	0,0,0,0	4	t	0
1700034	C-4 Speed Up	1,3,7,30	180,320,600,1800	0,0,0,0	4	t	0
1700029	Invisible +1 Seconds	1,3,7,30	180,320,600,1800	0,0,0,0	4	t	0
\.


--
-- TOC entry 6352 (class 0 OID 58261)
-- Dependencies: 339
-- Data for Name: system_shop_limited; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_shop_limited (id, item_id, variant_index, start_date, end_date, enabled) FROM stdin;
\.


--
-- TOC entry 6354 (class 0 OID 58275)
-- Dependencies: 341
-- Data for Name: system_shop_repair; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_shop_repair (item_id, price_cash, price_gold, quantity, repairable) FROM stdin;
301007	0	13000	100	t
301004	0	13000	100	t
315001	0	13000	100	t
104013	0	24000	100	t
104011	0	24000	100	t
104007	0	24000	100	t
104009	0	24000	100	t
105005	0	23000	100	t
105024	0	23000	100	t
105006	0	23000	100	t
103015	0	22000	100	t
103036	0	22000	100	t
103013	0	22000	100	t
407002	0	12000	100	t
106010	0	22000	100	t
106003	0	22000	100	t
106004	0	22000	100	t
214001	0	15000	100	t
213001	0	15000	100	t
\.


--
-- TOC entry 6355 (class 0 OID 58288)
-- Dependencies: 342
-- Data for Name: system_shop_sets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_shop_sets (id, name, visible) FROM stdin;
\.


--
-- TOC entry 6356 (class 0 OID 58297)
-- Dependencies: 343
-- Data for Name: system_sync_endpoints; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_sync_endpoints (remote_port, host, port) FROM stdin;
39190	127.0.0.1	1910
39191	127.0.0.1	1911
39192	127.0.0.1	1912
39193	127.0.0.1	1913
40009	127.0.0.1	2729
\.


--
-- TOC entry 6357 (class 0 OID 58305)
-- Dependencies: 344
-- Data for Name: system_template_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_template_items (kind, seq, item_id, name, item_count) FROM stdin;
basic	0	103004	K-2	1
basic	1	104006	K-1	1
basic	2	105003	SSG-69	1
basic	3	106001	870-MCS	1
basic	4	202022	Colt 45	1
basic	5	301012	Mini Axe	1
basic	7	508002	Special	1
basic	12	1500511	Dino Raptor	1
basic	13	1500512	Dino Sting	1
basic	14	1500513	Dino Acid	1
basic	17	601003	Tarantula	1
basic	19	602004	Keen Eyes	1
basic	20	601001	REBEL_Male	1
basic	21	602002	SWAT_Male	1
basic	6	407001	K-400	1
basic	8	301001	M-7	1
\.


--
-- TOC entry 6358 (class 0 OID 58315)
-- Dependencies: 345
-- Data for Name: system_title_awards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_title_awards (title_id, ordinal, item_id, item_count, equip_type, item_name) FROM stdin;
10	0	103013	10	1	G36C Ext. (10 Qty)
12	0	103036	10	1	AUG A3 (10 Qty)
12	1	103015	10	1	AK SOPMOD (10 Qty)
14	0	105006	10	1	Dragunov G. (10 Qty)
16	0	105024	10	1	PSG1 G (10 Qty)
18	0	105005	10	1	L115A1 (10 Qty)
20	0	104007	10	1	MP5K G. (10 Qty)
20	1	104009	10	1	Spectre W. (10 Qty)
22	0	104011	10	1	P90 Ext. (10 Qty)
24	0	104013	10	1	Kriss S.V (10 Qty)
26	0	315001	10	1	Dual Knife (10 Qty)
28	0	301004	10	1	Amok Kukri (10 Qty)
29	0	301007	10	1	Mini Axe (10 Qty)
30	0	213001	10	1	P99 HAK (10 Qty)
32	0	214001	10	1	Dual Handgun (10 Qty)
37	0	106003	10	1	SPAS-15 (10 Qty)
40	0	407002	10	1	C-5 (10 Qty)
8	0	103001	10	1	SG550 DotSight (10 Qty)
32	1	214004	10	1	DesertEagle Gold (10 Qty)
35	0	106001	10	1	870MCS (10 Qty)
\.


--
-- TOC entry 6359 (class 0 OID 58327)
-- Dependencies: 346
-- Data for Name: system_titles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_titles (id, class_id, ribbon, ensign, medal, master_medal, rank, slot, req_title_1, req_title_2) FROM stdin;
1	1	1	0	0	0	1	1	0	0
2	1	2	0	0	0	2	1	1	0
3	1	3	0	0	0	3	1	2	0
4	1	4	0	0	0	4	1	3	0
5	2	0	2	0	1	5	2	4	0
6	4	0	2	0	2	5	2	4	0
7	6	0	2	0	1	5	2	4	0
8	2	0	3	0	1	8	2	5	0
9	2	0	0	6	2	12	2	8	0
10	2	0	0	14	4	17	2	9	0
11	2	0	0	13	3	21	3	10	28
12	2	0	0	21	6	26	3	11	0
13	2	0	0	26	7	31	3	11	0
14	4	0	9	0	4	8	2	6	0
15	4	0	8	0	2	12	2	14	0
16	4	0	0	14	4	17	2	15	0
17	4	0	0	13	3	21	3	16	32
18	4	0	0	21	6	26	2	17	0
19	4	0	0	26	3	31	3	18	0
20	6	0	6	0	1	8	2	7	0
21	6	0	0	20	2	12	2	20	0
22	6	0	0	20	4	17	2	21	0
23	6	0	13	23	21	21	3	22	42
24	6	0	0	28	6	26	3	23	0
25	6	0	0	28	7	31	3	24	0
26	3	0	6	1	0	8	2	5	0
27	3	0	0	6	0	12	2	26	0
28	3	0	3	14	0	17	2	27	0
29	3	0	0	12	6	31	2	28	0
30	5	0	9	0	1	8	2	6	0
31	5	0	0	6	2	12	2	30	0
32	5	0	0	14	3	17	2	31	0
33	5	0	0	12	4	26	2	32	0
34	5	0	0	14	6	31	2	33	0
35	8	0	6	0	1	8	2	7	0
36	8	0	0	8	2	12	2	35	0
37	8	0	10	0	4	17	2	36	0
38	8	0	13	0	5	26	2	37	0
39	8	0	0	15	6	31	2	38	0
40	7	0	0	6	1	8	2	7	0
41	7	0	0	7	2	12	2	40	0
42	7	0	20	0	3	17	2	41	0
43	7	0	12	0	5	21	3	42	0
44	7	0	0	15	6	31	3	43	0
\.


--
-- TOC entry 6361 (class 0 OID 58350)
-- Dependencies: 348
-- Data for Name: web_adminpanel_log; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_adminpanel_log (id, description, category, date, ip_address) FROM stdin;
\.


--
-- TOC entry 6362 (class 0 OID 58357)
-- Dependencies: 349
-- Data for Name: web_config; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_config (id, token, login, open, "txtUsername", tk, "txtPassword", password, registro, banido) FROM stdin;
\.


--
-- TOC entry 6363 (class 0 OID 58362)
-- Dependencies: 350
-- Data for Name: web_history_topup; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_history_topup (truemoney_pin, player_id, amount) FROM stdin;
\.


--
-- TOC entry 6364 (class 0 OID 58367)
-- Dependencies: 351
-- Data for Name: web_log_registros; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_log_registros (mac, login) FROM stdin;
\.


--
-- TOC entry 6366 (class 0 OID 58373)
-- Dependencies: 353
-- Data for Name: web_news; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_news (id, news_title, news_date, news_description, news_img, news_sub_title, news_badge, news_description1, news_description2, news_sub_title1, news_active_class, news_img_home) FROM stdin;
\.


--
-- TOC entry 6368 (class 0 OID 58381)
-- Dependencies: 355
-- Data for Name: web_promotion_log; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_promotion_log (player_id) FROM stdin;
\.


--
-- TOC entry 6370 (class 0 OID 58386)
-- Dependencies: 357
-- Data for Name: web_quickslide; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_quickslide (id, quickslide_title, quickslide_description, quickslide_img, quickslide_date) FROM stdin;
\.


--
-- TOC entry 6372 (class 0 OID 58394)
-- Dependencies: 359
-- Data for Name: web_rankinfo; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_rankinfo (id, rank, rank_name, expend) FROM stdin;
\.


--
-- TOC entry 6373 (class 0 OID 58403)
-- Dependencies: 360
-- Data for Name: web_rcon_config; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_rcon_config (ip_address, port, password) FROM stdin;
\.


--
-- TOC entry 6374 (class 0 OID 58408)
-- Dependencies: 361
-- Data for Name: web_rcon_logger; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_rcon_logger (id, log, created_at) FROM stdin;
\.


--
-- TOC entry 6375 (class 0 OID 58414)
-- Dependencies: 362
-- Data for Name: web_rcon_respone; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_rcon_respone (config_id, text, created_at) FROM stdin;
\.


--
-- TOC entry 6376 (class 0 OID 58420)
-- Dependencies: 363
-- Data for Name: web_rcon_token; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_rcon_token (token) FROM stdin;
\.


--
-- TOC entry 6378 (class 0 OID 58424)
-- Dependencies: 365
-- Data for Name: web_recharge; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_recharge (id, recharge_title, recharge_description, recharge_amount, recharge_prize_1, recharge_prize_2, recharge_prize_3, recharge_prize_4, recharge_prize_5, recharge_prize_6, recharge_prize_7, recharge_prize_8, recharge_prize_9, recharge_prize_10) FROM stdin;
\.


--
-- TOC entry 6380 (class 0 OID 58435)
-- Dependencies: 367
-- Data for Name: web_report; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_report (id, report_title, report_description, report_proof, player_name, date, status) FROM stdin;
\.


--
-- TOC entry 6381 (class 0 OID 58448)
-- Dependencies: 368
-- Data for Name: web_session; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.web_session (token, venc, accounts, addr) FROM stdin;
\.


--
-- TOC entry 6411 (class 0 OID 0)
-- Dependencies: 220
-- Name: accounts_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.accounts_seq', 20, true);


--
-- TOC entry 6412 (class 0 OID 0)
-- Dependencies: 223
-- Name: anticheat_detections_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.anticheat_detections_id_seq', 1, false);


--
-- TOC entry 6413 (class 0 OID 0)
-- Dependencies: 225
-- Name: anticheat_dlls_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.anticheat_dlls_id_seq', 10, true);


--
-- TOC entry 6414 (class 0 OID 0)
-- Dependencies: 227
-- Name: anticheat_processes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.anticheat_processes_id_seq', 13, true);


--
-- TOC entry 6415 (class 0 OID 0)
-- Dependencies: 229
-- Name: auth_tokens_token_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.auth_tokens_token_id_seq', 1, false);


--
-- TOC entry 6416 (class 0 OID 0)
-- Dependencies: 231
-- Name: banned_hwid_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.banned_hwid_id_seq', 1, false);


--
-- TOC entry 6417 (class 0 OID 0)
-- Dependencies: 232
-- Name: base_auto_ban_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.base_auto_ban_seq', 1, false);


--
-- TOC entry 6418 (class 0 OID 0)
-- Dependencies: 234
-- Name: base_ban_history_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.base_ban_history_seq', 5, true);


--
-- TOC entry 6419 (class 0 OID 0)
-- Dependencies: 237
-- Name: base_ban_hwid_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.base_ban_hwid_id_seq', 1, false);


--
-- TOC entry 6420 (class 0 OID 0)
-- Dependencies: 238
-- Name: base_nick_history_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.base_nick_history_seq', 1, false);


--
-- TOC entry 6421 (class 0 OID 0)
-- Dependencies: 240
-- Name: base_redeem_history_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.base_redeem_history_seq', 1, false);


--
-- TOC entry 6422 (class 0 OID 0)
-- Dependencies: 242
-- Name: base_report_history_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.base_report_history_seq', 25, true);


--
-- TOC entry 6423 (class 0 OID 0)
-- Dependencies: 245
-- Name: bug_reports_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.bug_reports_id_seq', 20, true);


--
-- TOC entry 6424 (class 0 OID 0)
-- Dependencies: 247
-- Name: events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.events_id_seq', 1, false);


--
-- TOC entry 6425 (class 0 OID 0)
-- Dependencies: 249
-- Name: launcher_access_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.launcher_access_id_seq', 1, false);


--
-- TOC entry 6426 (class 0 OID 0)
-- Dependencies: 251
-- Name: macro_suspects_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.macro_suspects_id_seq', 1, false);


--
-- TOC entry 6427 (class 0 OID 0)
-- Dependencies: 253
-- Name: news_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.news_id_seq', 1, false);


--
-- TOC entry 6428 (class 0 OID 0)
-- Dependencies: 255
-- Name: notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notifications_id_seq', 1, false);


--
-- TOC entry 6429 (class 0 OID 0)
-- Dependencies: 258
-- Name: player_characters_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.player_characters_seq', 14, true);


--
-- TOC entry 6430 (class 0 OID 0)
-- Dependencies: 264
-- Name: player_friends_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.player_friends_seq', 1, false);


--
-- TOC entry 6431 (class 0 OID 0)
-- Dependencies: 266
-- Name: player_items_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.player_items_seq', 16, true);


--
-- TOC entry 6432 (class 0 OID 0)
-- Dependencies: 268
-- Name: player_messages_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.player_messages_seq', 1, false);


--
-- TOC entry 6433 (class 0 OID 0)
-- Dependencies: 286
-- Name: rewards_reward_id_seq1; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.rewards_reward_id_seq1', 1, false);


--
-- TOC entry 6434 (class 0 OID 0)
-- Dependencies: 299
-- Name: system_clan_invites_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.system_clan_invites_seq', 1, false);


--
-- TOC entry 6435 (class 0 OID 0)
-- Dependencies: 297
-- Name: system_clan_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.system_clan_seq', 1, true);


--
-- TOC entry 6436 (class 0 OID 0)
-- Dependencies: 314
-- Name: system_events_visit_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.system_events_visit_seq', 1, false);


--
-- TOC entry 6437 (class 0 OID 0)
-- Dependencies: 340
-- Name: system_shop_limited_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.system_shop_limited_id_seq', 1, false);


--
-- TOC entry 6438 (class 0 OID 0)
-- Dependencies: 347
-- Name: web_adminpanel_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.web_adminpanel_id_seq', 1, false);


--
-- TOC entry 6439 (class 0 OID 0)
-- Dependencies: 352
-- Name: web_news_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.web_news_id_seq', 1, false);


--
-- TOC entry 6440 (class 0 OID 0)
-- Dependencies: 354
-- Name: web_post_log_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.web_post_log_seq', 1, false);


--
-- TOC entry 6441 (class 0 OID 0)
-- Dependencies: 356
-- Name: web_quickslide_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.web_quickslide_id_seq', 1, false);


--
-- TOC entry 6442 (class 0 OID 0)
-- Dependencies: 358
-- Name: web_rankinfo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.web_rankinfo_id_seq', 1, false);


--
-- TOC entry 6443 (class 0 OID 0)
-- Dependencies: 364
-- Name: web_recharge_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.web_recharge_id_seq', 1, false);


--
-- TOC entry 6444 (class 0 OID 0)
-- Dependencies: 366
-- Name: web_report_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.web_report_id_seq', 1, false);


--
-- TOC entry 5849 (class 2606 OID 58470)
-- Name: account_api_credentials account_api_credentials_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.account_api_credentials
    ADD CONSTRAINT account_api_credentials_pkey PRIMARY KEY (username);


--
-- TOC entry 5851 (class 2606 OID 58472)
-- Name: accounts accounts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT accounts_pkey PRIMARY KEY (player_id);


--
-- TOC entry 5857 (class 2606 OID 58474)
-- Name: anticheat_detections anticheat_detections_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anticheat_detections
    ADD CONSTRAINT anticheat_detections_pkey PRIMARY KEY (id);


--
-- TOC entry 5860 (class 2606 OID 58476)
-- Name: anticheat_dlls anticheat_dlls_dll_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anticheat_dlls
    ADD CONSTRAINT anticheat_dlls_dll_name_key UNIQUE (dll_name);


--
-- TOC entry 5862 (class 2606 OID 58479)
-- Name: anticheat_dlls anticheat_dlls_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anticheat_dlls
    ADD CONSTRAINT anticheat_dlls_pkey PRIMARY KEY (id);


--
-- TOC entry 5865 (class 2606 OID 58481)
-- Name: anticheat_processes anticheat_processes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anticheat_processes
    ADD CONSTRAINT anticheat_processes_pkey PRIMARY KEY (id);


--
-- TOC entry 5867 (class 2606 OID 58483)
-- Name: anticheat_processes anticheat_processes_process_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anticheat_processes
    ADD CONSTRAINT anticheat_processes_process_name_key UNIQUE (process_name);


--
-- TOC entry 5870 (class 2606 OID 58485)
-- Name: auth_tokens auth_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.auth_tokens
    ADD CONSTRAINT auth_tokens_pkey PRIMARY KEY (token_id);


--
-- TOC entry 5872 (class 2606 OID 58487)
-- Name: auth_tokens auth_tokens_token_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.auth_tokens
    ADD CONSTRAINT auth_tokens_token_key UNIQUE (token);


--
-- TOC entry 5874 (class 2606 OID 58489)
-- Name: banned_hwid banned_hwid_hwid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.banned_hwid
    ADD CONSTRAINT banned_hwid_hwid_key UNIQUE (hwid);


--
-- TOC entry 5876 (class 2606 OID 58491)
-- Name: banned_hwid banned_hwid_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.banned_hwid
    ADD CONSTRAINT banned_hwid_pkey PRIMARY KEY (id);


--
-- TOC entry 5879 (class 2606 OID 58493)
-- Name: base_auto_ban base_auto_ban_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.base_auto_ban
    ADD CONSTRAINT base_auto_ban_pkey PRIMARY KEY (object_id);


--
-- TOC entry 5881 (class 2606 OID 58495)
-- Name: base_ban_history base_ban_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.base_ban_history
    ADD CONSTRAINT base_ban_history_pkey PRIMARY KEY (object_id);


--
-- TOC entry 5883 (class 2606 OID 58497)
-- Name: base_ban_hwid base_ban_hwid_hardware_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.base_ban_hwid
    ADD CONSTRAINT base_ban_hwid_hardware_id_key UNIQUE (hardware_id);


--
-- TOC entry 5885 (class 2606 OID 58499)
-- Name: base_ban_hwid base_ban_hwid_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.base_ban_hwid
    ADD CONSTRAINT base_ban_hwid_pkey PRIMARY KEY (id);


--
-- TOC entry 5887 (class 2606 OID 58501)
-- Name: base_nick_history base_nick_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.base_nick_history
    ADD CONSTRAINT base_nick_history_pkey PRIMARY KEY (object_id);


--
-- TOC entry 5889 (class 2606 OID 58503)
-- Name: base_redeem_history base_redeem_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.base_redeem_history
    ADD CONSTRAINT base_redeem_history_pkey PRIMARY KEY (object_id);


--
-- TOC entry 5891 (class 2606 OID 58505)
-- Name: base_report_history base_report_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.base_report_history
    ADD CONSTRAINT base_report_history_pkey PRIMARY KEY (object_id);


--
-- TOC entry 5894 (class 2606 OID 58507)
-- Name: bug_reports bug_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bug_reports
    ADD CONSTRAINT bug_reports_pkey PRIMARY KEY (id);


--
-- TOC entry 5896 (class 2606 OID 58509)
-- Name: events events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.events
    ADD CONSTRAINT events_pkey PRIMARY KEY (id);


--
-- TOC entry 5903 (class 2606 OID 58511)
-- Name: launcher_access launcher_access_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.launcher_access
    ADD CONSTRAINT launcher_access_pkey PRIMARY KEY (id);


--
-- TOC entry 5905 (class 2606 OID 58513)
-- Name: macro_suspects macro_suspects_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.macro_suspects
    ADD CONSTRAINT macro_suspects_pkey PRIMARY KEY (id);


--
-- TOC entry 5907 (class 2606 OID 58515)
-- Name: news news_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.news
    ADD CONSTRAINT news_pkey PRIMARY KEY (id);


--
-- TOC entry 5909 (class 2606 OID 58517)
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- TOC entry 5911 (class 2606 OID 58519)
-- Name: player_characters player_characters_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_characters
    ADD CONSTRAINT player_characters_pkey PRIMARY KEY (object_id);


--
-- TOC entry 5913 (class 2606 OID 58521)
-- Name: player_competitive player_competitive_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_competitive
    ADD CONSTRAINT player_competitive_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5915 (class 2606 OID 58523)
-- Name: player_configs player_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_configs
    ADD CONSTRAINT player_configs_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5917 (class 2606 OID 58525)
-- Name: player_equipments player_equipments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_equipments
    ADD CONSTRAINT player_equipments_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5919 (class 2606 OID 58527)
-- Name: player_events player_events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_events
    ADD CONSTRAINT player_events_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5921 (class 2606 OID 58529)
-- Name: player_friends player_friends_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_friends
    ADD CONSTRAINT player_friends_pkey PRIMARY KEY (object_id);


--
-- TOC entry 5923 (class 2606 OID 58532)
-- Name: player_items player_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_items
    ADD CONSTRAINT player_items_pkey PRIMARY KEY (object_id);


--
-- TOC entry 5925 (class 2606 OID 58534)
-- Name: player_messages player_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_messages
    ADD CONSTRAINT player_messages_pkey PRIMARY KEY (object_id);


--
-- TOC entry 5927 (class 2606 OID 58536)
-- Name: player_mission_slots player_mission_slots_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_mission_slots
    ADD CONSTRAINT player_mission_slots_pkey PRIMARY KEY (owner_id, slot);


--
-- TOC entry 5929 (class 2606 OID 58538)
-- Name: player_missions player_missions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_missions
    ADD CONSTRAINT player_missions_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5931 (class 2606 OID 58540)
-- Name: player_quickstarts player_quickstarts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_quickstarts
    ADD CONSTRAINT player_quickstarts_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5933 (class 2606 OID 58542)
-- Name: player_reports player_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_reports
    ADD CONSTRAINT player_reports_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5935 (class 2606 OID 58544)
-- Name: player_rewards player_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_rewards
    ADD CONSTRAINT player_rewards_pkey PRIMARY KEY (player_id, reward_id);


--
-- TOC entry 5937 (class 2606 OID 58546)
-- Name: player_stat_acemodes player_stat_acemodes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_stat_acemodes
    ADD CONSTRAINT player_stat_acemodes_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5941 (class 2606 OID 58548)
-- Name: player_stat_battlecups player_stat_battlecups_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_stat_battlecups
    ADD CONSTRAINT player_stat_battlecups_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5943 (class 2606 OID 58550)
-- Name: player_stat_battleroyales player_stat_battleroyale_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_stat_battleroyales
    ADD CONSTRAINT player_stat_battleroyale_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5945 (class 2606 OID 58552)
-- Name: player_stat_clans player_stat_clan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_stat_clans
    ADD CONSTRAINT player_stat_clan_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5947 (class 2606 OID 58554)
-- Name: player_stat_dailies player_stat_dailies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_stat_dailies
    ADD CONSTRAINT player_stat_dailies_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5949 (class 2606 OID 58556)
-- Name: player_stat_mercenaries player_stat_mercenaries_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_stat_mercenaries
    ADD CONSTRAINT player_stat_mercenaries_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5951 (class 2606 OID 58558)
-- Name: player_stat_seasons player_stat_seasons_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_stat_seasons
    ADD CONSTRAINT player_stat_seasons_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5953 (class 2606 OID 58560)
-- Name: player_stat_weapons player_stat_weapons_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_stat_weapons
    ADD CONSTRAINT player_stat_weapons_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5939 (class 2606 OID 58562)
-- Name: player_stat_basics player_stats_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_stat_basics
    ADD CONSTRAINT player_stats_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5955 (class 2606 OID 58564)
-- Name: player_titles player_titles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_titles
    ADD CONSTRAINT player_titles_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5957 (class 2606 OID 58566)
-- Name: player_vip player_vip_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_vip
    ADD CONSTRAINT player_vip_pkey PRIMARY KEY (owner_id);


--
-- TOC entry 5959 (class 2606 OID 58568)
-- Name: rewards rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rewards
    ADD CONSTRAINT rewards_pkey PRIMARY KEY (reward_id);


--
-- TOC entry 5961 (class 2606 OID 58570)
-- Name: system_access_levels system_access_levels_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_access_levels
    ADD CONSTRAINT system_access_levels_pkey PRIMARY KEY (key);


--
-- TOC entry 5963 (class 2606 OID 58572)
-- Name: system_access_rights system_access_rights_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_access_rights
    ADD CONSTRAINT system_access_rights_pkey PRIMARY KEY (level_key, permission_key);


--
-- TOC entry 5965 (class 2606 OID 58574)
-- Name: system_battle_box_rewards system_battle_box_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_battle_box_rewards
    ADD CONSTRAINT system_battle_box_rewards_pkey PRIMARY KEY (coupon_id, seq);


--
-- TOC entry 5967 (class 2606 OID 58576)
-- Name: system_battle_boxes system_battle_boxes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_battle_boxes
    ADD CONSTRAINT system_battle_boxes_pkey PRIMARY KEY (coupon_id);


--
-- TOC entry 5969 (class 2606 OID 58578)
-- Name: system_battle_reward_goods system_battle_reward_goods_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_battle_reward_goods
    ADD CONSTRAINT system_battle_reward_goods_pkey PRIMARY KEY (reward_type, slot_index);


--
-- TOC entry 5971 (class 2606 OID 58580)
-- Name: system_battle_rewards system_battle_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_battle_rewards
    ADD CONSTRAINT system_battle_rewards_pkey PRIMARY KEY (reward_type);


--
-- TOC entry 5973 (class 2606 OID 58582)
-- Name: system_battlepass_cards system_battlepass_cards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_battlepass_cards
    ADD CONSTRAINT system_battlepass_cards_pkey PRIMARY KEY (season_id, card_number);


--
-- TOC entry 5975 (class 2606 OID 58584)
-- Name: system_battlepass_seasons system_battlepass_seasons_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_battlepass_seasons
    ADD CONSTRAINT system_battlepass_seasons_pkey PRIMARY KEY (season_id);


--
-- TOC entry 5977 (class 2606 OID 58586)
-- Name: system_channels system_channels_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_channels
    ADD CONSTRAINT system_channels_pkey PRIMARY KEY (server_id, id);


--
-- TOC entry 5981 (class 2606 OID 58588)
-- Name: system_clan_invites system_clan_invites_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_clan_invites
    ADD CONSTRAINT system_clan_invites_pkey PRIMARY KEY (object_id);


--
-- TOC entry 5979 (class 2606 OID 58590)
-- Name: system_clan system_clan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_clan
    ADD CONSTRAINT system_clan_pkey PRIMARY KEY (id);


--
-- TOC entry 5983 (class 2606 OID 58592)
-- Name: system_clan_ranks system_clan_ranks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_clan_ranks
    ADD CONSTRAINT system_clan_ranks_pkey PRIMARY KEY (id);


--
-- TOC entry 5985 (class 2606 OID 58594)
-- Name: system_competitive_ranks system_competitive_ranks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_competitive_ranks
    ADD CONSTRAINT system_competitive_ranks_pkey PRIMARY KEY (id);


--
-- TOC entry 5987 (class 2606 OID 58596)
-- Name: system_coupon_effects system_coupon_effects_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_coupon_effects
    ADD CONSTRAINT system_coupon_effects_pkey PRIMARY KEY (item_id);


--
-- TOC entry 5989 (class 2606 OID 58598)
-- Name: system_direct_libraries system_direct_libraries_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_direct_libraries
    ADD CONSTRAINT system_direct_libraries_pkey PRIMARY KEY (seq);


--
-- TOC entry 5991 (class 2606 OID 58600)
-- Name: system_event_boost system_event_boost_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_event_boost
    ADD CONSTRAINT system_event_boost_pkey PRIMARY KEY (id);


--
-- TOC entry 5993 (class 2606 OID 58602)
-- Name: system_event_login system_event_login_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_event_login
    ADD CONSTRAINT system_event_login_pkey PRIMARY KEY (id);


--
-- TOC entry 5995 (class 2606 OID 58604)
-- Name: system_event_login_rewards system_event_login_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_event_login_rewards
    ADD CONSTRAINT system_event_login_rewards_pkey PRIMARY KEY (event_id, ordinal);


--
-- TOC entry 5997 (class 2606 OID 58606)
-- Name: system_event_quest system_event_quest_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_event_quest
    ADD CONSTRAINT system_event_quest_pkey PRIMARY KEY (id);


--
-- TOC entry 6001 (class 2606 OID 58608)
-- Name: system_event_rankup_bonuses system_event_rankup_bonuses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_event_rankup_bonuses
    ADD CONSTRAINT system_event_rankup_bonuses_pkey PRIMARY KEY (event_id, rank_id);


--
-- TOC entry 5999 (class 2606 OID 58610)
-- Name: system_event_rankup system_event_rankup_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_event_rankup
    ADD CONSTRAINT system_event_rankup_pkey PRIMARY KEY (id);


--
-- TOC entry 6005 (class 2606 OID 58612)
-- Name: system_event_visit_boxes system_event_visit_boxes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_event_visit_boxes
    ADD CONSTRAINT system_event_visit_boxes_pkey PRIMARY KEY (event_id, day);


--
-- TOC entry 6003 (class 2606 OID 58614)
-- Name: system_event_visit system_event_visit_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_event_visit
    ADD CONSTRAINT system_event_visit_pkey PRIMARY KEY (id);


--
-- TOC entry 6007 (class 2606 OID 58616)
-- Name: system_event_xmas system_event_xmas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_event_xmas
    ADD CONSTRAINT system_event_xmas_pkey PRIMARY KEY (id);


--
-- TOC entry 6009 (class 2606 OID 58618)
-- Name: system_game_rule_bans system_game_rule_bans_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_game_rule_bans
    ADD CONSTRAINT system_game_rule_bans_pkey PRIMARY KEY (rule_id, ordinal);


--
-- TOC entry 6011 (class 2606 OID 58620)
-- Name: system_game_rules system_game_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_game_rules
    ADD CONSTRAINT system_game_rules_pkey PRIMARY KEY (id);


--
-- TOC entry 6013 (class 2606 OID 58622)
-- Name: system_internet_cafe_bonuses system_internet_cafe_bonuses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_internet_cafe_bonuses
    ADD CONSTRAINT system_internet_cafe_bonuses_pkey PRIMARY KEY (id);


--
-- TOC entry 6016 (class 2606 OID 58624)
-- Name: system_item_statistics system_item_statistics_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_item_statistics
    ADD CONSTRAINT system_item_statistics_pkey PRIMARY KEY (seq);


--
-- TOC entry 6018 (class 2606 OID 58626)
-- Name: system_map_matches system_map_matches_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_map_matches
    ADD CONSTRAINT system_map_matches_pkey PRIMARY KEY (seq);


--
-- TOC entry 6020 (class 2606 OID 58628)
-- Name: system_map_rules system_map_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_map_rules
    ADD CONSTRAINT system_map_rules_pkey PRIMARY KEY (seq);


--
-- TOC entry 6022 (class 2606 OID 58630)
-- Name: system_mission_awards system_mission_awards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_mission_awards
    ADD CONSTRAINT system_mission_awards_pkey PRIMARY KEY (id);


--
-- TOC entry 6024 (class 2606 OID 58632)
-- Name: system_mission_stores system_mission_stores_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_mission_stores
    ADD CONSTRAINT system_mission_stores_pkey PRIMARY KEY (id);


--
-- TOC entry 6026 (class 2606 OID 58634)
-- Name: system_mission_stream_rewards system_mission_stream_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_mission_stream_rewards
    ADD CONSTRAINT system_mission_stream_rewards_pkey PRIMARY KEY (mission_id, record_idx);


--
-- TOC entry 6028 (class 2606 OID 58636)
-- Name: system_mission_stream_tasks system_mission_stream_tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_mission_stream_tasks
    ADD CONSTRAINT system_mission_stream_tasks_pkey PRIMARY KEY (mission_id, card_idx, task_idx);


--
-- TOC entry 6030 (class 2606 OID 58638)
-- Name: system_mission_streams system_mission_streams_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_mission_streams
    ADD CONSTRAINT system_mission_streams_pkey PRIMARY KEY (mission_id);


--
-- TOC entry 6032 (class 2606 OID 58640)
-- Name: system_pc_cafe_rewards system_pc_cafe_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_pc_cafe_rewards
    ADD CONSTRAINT system_pc_cafe_rewards_pkey PRIMARY KEY (cafe_type, seq);


--
-- TOC entry 6034 (class 2606 OID 58642)
-- Name: system_pc_cafes system_pc_cafes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_pc_cafes
    ADD CONSTRAINT system_pc_cafes_pkey PRIMARY KEY (cafe_type);


--
-- TOC entry 6036 (class 2606 OID 58644)
-- Name: system_permissions system_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_permissions
    ADD CONSTRAINT system_permissions_pkey PRIMARY KEY (key);


--
-- TOC entry 6038 (class 2606 OID 58646)
-- Name: system_player_rank_rewards system_player_rank_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_player_rank_rewards
    ADD CONSTRAINT system_player_rank_rewards_pkey PRIMARY KEY (rank_id, ordinal);


--
-- TOC entry 6040 (class 2606 OID 58648)
-- Name: system_player_ranks system_player_ranks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_player_ranks
    ADD CONSTRAINT system_player_ranks_pkey PRIMARY KEY (id);


--
-- TOC entry 6042 (class 2606 OID 58650)
-- Name: system_random_box_rewards system_random_box_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_random_box_rewards
    ADD CONSTRAINT system_random_box_rewards_pkey PRIMARY KEY (box_id, seq);


--
-- TOC entry 6044 (class 2606 OID 58652)
-- Name: system_random_boxes system_random_boxes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_random_boxes
    ADD CONSTRAINT system_random_boxes_pkey PRIMARY KEY (box_id);


--
-- TOC entry 6046 (class 2606 OID 58654)
-- Name: system_redeem_code_rewards system_redeem_code_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_redeem_code_rewards
    ADD CONSTRAINT system_redeem_code_rewards_pkey PRIMARY KEY (token, type, ordinal);


--
-- TOC entry 6048 (class 2606 OID 58656)
-- Name: system_redeem_codes system_redeem_codes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_redeem_codes
    ADD CONSTRAINT system_redeem_codes_pkey PRIMARY KEY (token, type);


--
-- TOC entry 6050 (class 2606 OID 58658)
-- Name: system_servers system_servers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_servers
    ADD CONSTRAINT system_servers_pkey PRIMARY KEY (id);


--
-- TOC entry 6052 (class 2606 OID 58660)
-- Name: system_shop system_shop_copy1_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_shop
    ADD CONSTRAINT system_shop_copy1_pkey PRIMARY KEY (item_id);


--
-- TOC entry 6054 (class 2606 OID 58662)
-- Name: system_shop_effects system_shop_effects_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_shop_effects
    ADD CONSTRAINT system_shop_effects_pkey PRIMARY KEY (coupon_id);


--
-- TOC entry 6056 (class 2606 OID 58664)
-- Name: system_shop_limited system_shop_limited_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_shop_limited
    ADD CONSTRAINT system_shop_limited_pkey PRIMARY KEY (id);


--
-- TOC entry 6058 (class 2606 OID 58666)
-- Name: system_shop_repair system_shop_repair_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_shop_repair
    ADD CONSTRAINT system_shop_repair_pkey PRIMARY KEY (item_id);


--
-- TOC entry 6060 (class 2606 OID 58668)
-- Name: system_shop_sets system_shop_sets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_shop_sets
    ADD CONSTRAINT system_shop_sets_pkey PRIMARY KEY (id);


--
-- TOC entry 6062 (class 2606 OID 58670)
-- Name: system_sync_endpoints system_sync_endpoints_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_sync_endpoints
    ADD CONSTRAINT system_sync_endpoints_pkey PRIMARY KEY (remote_port);


--
-- TOC entry 6064 (class 2606 OID 58672)
-- Name: system_template_items system_template_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_template_items
    ADD CONSTRAINT system_template_items_pkey PRIMARY KEY (kind, seq);


--
-- TOC entry 6066 (class 2606 OID 58674)
-- Name: system_title_awards system_title_awards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_title_awards
    ADD CONSTRAINT system_title_awards_pkey PRIMARY KEY (title_id, ordinal);


--
-- TOC entry 6068 (class 2606 OID 58676)
-- Name: system_titles system_titles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_titles
    ADD CONSTRAINT system_titles_pkey PRIMARY KEY (id);


--
-- TOC entry 5892 (class 1259 OID 58677)
-- Name: bug_reports_account_created_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX bug_reports_account_created_idx ON public.bug_reports USING btree (account_id, created_at DESC);


--
-- TOC entry 5852 (class 1259 OID 58678)
-- Name: idx_accounts_hwid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_accounts_hwid ON public.accounts USING btree (hwid);


--
-- TOC entry 5853 (class 1259 OID 58679)
-- Name: idx_accounts_token; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_accounts_token ON public.accounts USING btree (token);


--
-- TOC entry 5854 (class 1259 OID 58680)
-- Name: idx_accounts_username; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_accounts_username ON public.accounts USING btree (username);


--
-- TOC entry 5858 (class 1259 OID 58681)
-- Name: idx_anticheat_detections_hwid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_anticheat_detections_hwid ON public.anticheat_detections USING btree (hwid);


--
-- TOC entry 5863 (class 1259 OID 58682)
-- Name: idx_anticheat_dlls_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_anticheat_dlls_name ON public.anticheat_dlls USING btree (dll_name);


--
-- TOC entry 5868 (class 1259 OID 58683)
-- Name: idx_anticheat_processes_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_anticheat_processes_name ON public.anticheat_processes USING btree (process_name);


--
-- TOC entry 5877 (class 1259 OID 58684)
-- Name: idx_banned_hwid_hwid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_banned_hwid_hwid ON public.banned_hwid USING btree (hwid);


--
-- TOC entry 5897 (class 1259 OID 58685)
-- Name: idx_events_created_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_events_created_at ON public.events USING btree (created_at);


--
-- TOC entry 5898 (class 1259 OID 58686)
-- Name: idx_events_dates; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_events_dates ON public.events USING btree (start_date, end_date);


--
-- TOC entry 5899 (class 1259 OID 58687)
-- Name: idx_events_event_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_events_event_type ON public.events USING btree (event_type);


--
-- TOC entry 5900 (class 1259 OID 58688)
-- Name: idx_events_is_featured; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_events_is_featured ON public.events USING btree (is_featured);


--
-- TOC entry 5901 (class 1259 OID 58689)
-- Name: idx_launcher_access_hwid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_launcher_access_hwid ON public.launcher_access USING btree (hwid);


--
-- TOC entry 6014 (class 1259 OID 58690)
-- Name: idx_system_item_statistics_item; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_system_item_statistics_item ON public.system_item_statistics USING btree (item_id);


--
-- TOC entry 5855 (class 1259 OID 58691)
-- Name: ux_accounts_token_nonempty; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ux_accounts_token_nonempty ON public.accounts USING btree (token) WHERE ((token)::text <> ''::text);


--
-- TOC entry 6069 (class 2606 OID 58692)
-- Name: anticheat_detections anticheat_detections_player_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anticheat_detections
    ADD CONSTRAINT anticheat_detections_player_id_fkey FOREIGN KEY (player_id) REFERENCES public.accounts(player_id);


--
-- TOC entry 6070 (class 2606 OID 58697)
-- Name: auth_tokens auth_tokens_player_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.auth_tokens
    ADD CONSTRAINT auth_tokens_player_id_fkey FOREIGN KEY (player_id) REFERENCES public.accounts(player_id);


--
-- TOC entry 6071 (class 2606 OID 58702)
-- Name: events events_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.events
    ADD CONSTRAINT events_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.accounts(player_id);


--
-- TOC entry 6072 (class 2606 OID 58707)
-- Name: news news_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.news
    ADD CONSTRAINT news_ibfk_1 FOREIGN KEY (created_by) REFERENCES public.accounts(player_id) ON DELETE CASCADE;


--
-- TOC entry 6073 (class 2606 OID 58712)
-- Name: player_rewards player_rewards_player_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_rewards
    ADD CONSTRAINT player_rewards_player_id_fkey FOREIGN KEY (player_id) REFERENCES public.accounts(player_id) ON DELETE CASCADE;


--
-- TOC entry 6074 (class 2606 OID 58717)
-- Name: player_rewards player_rewards_reward_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.player_rewards
    ADD CONSTRAINT player_rewards_reward_id_fkey FOREIGN KEY (reward_id) REFERENCES public.rewards(reward_id) ON DELETE CASCADE;


--
-- TOC entry 6075 (class 2606 OID 58722)
-- Name: system_access_rights system_access_rights_level_key_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_access_rights
    ADD CONSTRAINT system_access_rights_level_key_fkey FOREIGN KEY (level_key) REFERENCES public.system_access_levels(key) ON DELETE CASCADE;


--
-- TOC entry 6076 (class 2606 OID 58727)
-- Name: system_access_rights system_access_rights_permission_key_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_access_rights
    ADD CONSTRAINT system_access_rights_permission_key_fkey FOREIGN KEY (permission_key) REFERENCES public.system_permissions(key) ON DELETE CASCADE;


--
-- TOC entry 6077 (class 2606 OID 58732)
-- Name: system_battle_reward_goods system_battle_reward_goods_reward_type_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_battle_reward_goods
    ADD CONSTRAINT system_battle_reward_goods_reward_type_fkey FOREIGN KEY (reward_type) REFERENCES public.system_battle_rewards(reward_type) ON DELETE CASCADE;


--
-- TOC entry 6078 (class 2606 OID 58737)
-- Name: system_channels system_channels_server_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_channels
    ADD CONSTRAINT system_channels_server_id_fkey FOREIGN KEY (server_id) REFERENCES public.system_servers(id) ON DELETE CASCADE;


--
-- TOC entry 6079 (class 2606 OID 58742)
-- Name: system_event_login_rewards system_event_login_rewards_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_event_login_rewards
    ADD CONSTRAINT system_event_login_rewards_event_id_fkey FOREIGN KEY (event_id) REFERENCES public.system_event_login(id) ON DELETE CASCADE;


--
-- TOC entry 6080 (class 2606 OID 58747)
-- Name: system_event_rankup_bonuses system_event_rankup_bonuses_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_event_rankup_bonuses
    ADD CONSTRAINT system_event_rankup_bonuses_event_id_fkey FOREIGN KEY (event_id) REFERENCES public.system_event_rankup(id) ON DELETE CASCADE;


--
-- TOC entry 6081 (class 2606 OID 58752)
-- Name: system_event_visit_boxes system_event_visit_boxes_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_event_visit_boxes
    ADD CONSTRAINT system_event_visit_boxes_event_id_fkey FOREIGN KEY (event_id) REFERENCES public.system_event_visit(id) ON DELETE CASCADE;


--
-- TOC entry 6082 (class 2606 OID 58757)
-- Name: system_game_rule_bans system_game_rule_bans_rule_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_game_rule_bans
    ADD CONSTRAINT system_game_rule_bans_rule_id_fkey FOREIGN KEY (rule_id) REFERENCES public.system_game_rules(id) ON DELETE CASCADE;


--
-- TOC entry 6083 (class 2606 OID 58762)
-- Name: system_player_rank_rewards system_player_rank_rewards_rank_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_player_rank_rewards
    ADD CONSTRAINT system_player_rank_rewards_rank_id_fkey FOREIGN KEY (rank_id) REFERENCES public.system_player_ranks(id) ON DELETE CASCADE;


--
-- TOC entry 6084 (class 2606 OID 58767)
-- Name: system_redeem_code_rewards system_redeem_code_rewards_token_type_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_redeem_code_rewards
    ADD CONSTRAINT system_redeem_code_rewards_token_type_fkey FOREIGN KEY (token, type) REFERENCES public.system_redeem_codes(token, type) ON DELETE CASCADE;


-- Completed on 2026-12-18 16:04:04

--
-- PostgreSQL database dump complete
--

\unrestrict PkalkKZCbSUG1KPiONFK5yFGQGisCvS1A5O1jwYsunewWD5MoBmwvnI6AFV6cgT

