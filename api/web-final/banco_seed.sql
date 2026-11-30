
-- ============================================================
-- Script para criar o schema do banco web_final
-- Execute conectado ao banco web_final
-- Compatível com PostgreSQL 15+
-- ============================================================

BEGIN;

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';
SET default_table_access_method = heap;

-- ============================================================
-- TABELAS
-- ============================================================

CREATE TABLE public.card (
    id integer NOT NULL,
    nome character varying,
    type character varying,
    "humanReadableCardType" character varying,
    "frameType" character varying,
    "desc" text,
    race character varying,
    ygoprodeck_url character varying,
    cardmarket_price numeric(12,2),
    tcgplayer_price numeric(12,2),
    ebay_price numeric(12,2),
    amazon_price numeric(12,2),
    coolstuffinc_price numeric(12,2)
);

CREATE TABLE public.cardset (
    id integer NOT NULL,
    set_name character varying,
    set_code character varying,
    num_of_cards integer,
    set_image text
);

CREATE TABLE public.card_cardset (
    id integer NOT NULL,
    card_id integer NOT NULL,
    cardset_id integer NOT NULL,
    set_name character varying,
    set_code character varying,
    set_rarity character varying,
    set_rarity_code character varying,
    set_price numeric(12,2)
);

CREATE TABLE public.monstro (
    card_id integer NOT NULL,
    id integer NOT NULL,
    atk integer,
    def integer,
    level integer,
    attribute_character character varying
);

CREATE TABLE public.usuario (
    id integer NOT NULL,
    nome character varying NOT NULL,
    login character varying NOT NULL,
    senha character varying NOT NULL,
    administrador boolean NOT NULL,
    email character varying NOT NULL,
    endereco character varying
);

CREATE TABLE public.venda (
    id integer NOT NULL,
    data_hora timestamp,
    usuario_id integer NOT NULL
);

CREATE TABLE public.venda_card (
    id integer NOT NULL,
    card_id integer NOT NULL,
    venda_id integer NOT NULL,
    preco numeric(12,2),
    quantidade integer
);

-- ============================================================
-- SEQUENCES
-- ============================================================

CREATE SEQUENCE public.card_id_seq
    AS integer START WITH 1 INCREMENT BY 1
    NO MINVALUE NO MAXVALUE CACHE 1;

CREATE SEQUENCE public.cardset_id_seq
    AS integer START WITH 1 INCREMENT BY 1
    NO MINVALUE NO MAXVALUE CACHE 1;

CREATE SEQUENCE public.card_cardset_id_seq
    AS integer START WITH 1 INCREMENT BY 1
    NO MINVALUE NO MAXVALUE CACHE 1;

CREATE SEQUENCE public.monstro_id_seq
    AS integer START WITH 1 INCREMENT BY 1
    NO MINVALUE NO MAXVALUE CACHE 1;

CREATE SEQUENCE public.usuario_id_seq
    AS integer START WITH 1 INCREMENT BY 1
    NO MINVALUE NO MAXVALUE CACHE 1;

CREATE SEQUENCE public.venda_id_seq
    AS integer START WITH 1 INCREMENT BY 1
    NO MINVALUE NO MAXVALUE CACHE 1;

CREATE SEQUENCE public.venda_card_id_seq
    AS integer START WITH 1 INCREMENT BY 1
    NO MINVALUE NO MAXVALUE CACHE 1;

-- ============================================================
-- SEQUENCE OWNERSHIP
-- ============================================================

ALTER SEQUENCE public.card_id_seq
    OWNED BY public.card.id;

ALTER SEQUENCE public.cardset_id_seq
    OWNED BY public.cardset.id;

ALTER SEQUENCE public.card_cardset_id_seq
    OWNED BY public.card_cardset.id;

ALTER SEQUENCE public.monstro_id_seq
    OWNED BY public.monstro.id;

ALTER SEQUENCE public.usuario_id_seq
    OWNED BY public.usuario.id;

ALTER SEQUENCE public.venda_id_seq
    OWNED BY public.venda.id;

ALTER SEQUENCE public.venda_card_id_seq
    OWNED BY public.venda_card.id;

-- ============================================================
-- DEFAULTS
-- ============================================================

ALTER TABLE ONLY public.card
    ALTER COLUMN id SET DEFAULT nextval('public.card_id_seq'::regclass);

ALTER TABLE ONLY public.cardset
    ALTER COLUMN id SET DEFAULT nextval('public.cardset_id_seq'::regclass);

ALTER TABLE ONLY public.card_cardset
    ALTER COLUMN id SET DEFAULT nextval('public.card_cardset_id_seq'::regclass);

ALTER TABLE ONLY public.monstro
    ALTER COLUMN id SET DEFAULT nextval('public.monstro_id_seq'::regclass);

ALTER TABLE ONLY public.usuario
    ALTER COLUMN id SET DEFAULT nextval('public.usuario_id_seq'::regclass);

ALTER TABLE ONLY public.venda
    ALTER COLUMN id SET DEFAULT nextval('public.venda_id_seq'::regclass);

ALTER TABLE ONLY public.venda_card
    ALTER COLUMN id SET DEFAULT nextval('public.venda_card_id_seq'::regclass);

-- ============================================================
-- PRIMARY KEYS
-- ============================================================

ALTER TABLE ONLY public.card
    ADD CONSTRAINT card_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.cardset
    ADD CONSTRAINT cardset_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.card_cardset
    ADD CONSTRAINT card_cardset_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.monstro
    ADD CONSTRAINT monstro_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.venda
    ADD CONSTRAINT venda_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.venda_card
    ADD CONSTRAINT venda_card_pkey PRIMARY KEY (id);

-- ============================================================
-- UNIQUE CONSTRAINTS
-- ============================================================

ALTER TABLE ONLY public.card_cardset
    ADD CONSTRAINT uk_card_cardset
    UNIQUE (card_id, cardset_id);

ALTER TABLE ONLY public.venda_card
    ADD CONSTRAINT uk_venda_card
    UNIQUE (card_id, venda_id);

-- ============================================================
-- FOREIGN KEYS
-- ============================================================

ALTER TABLE ONLY public.card_cardset
    ADD CONSTRAINT fk_card_cardset_card
    FOREIGN KEY (card_id) REFERENCES public.card(id);

ALTER TABLE ONLY public.card_cardset
    ADD CONSTRAINT fk_card_cardset_cardset
    FOREIGN KEY (cardset_id) REFERENCES public.cardset(id);

ALTER TABLE ONLY public.monstro
    ADD CONSTRAINT fk_monstro_card
    FOREIGN KEY (card_id) REFERENCES public.card(id);

ALTER TABLE ONLY public.venda
    ADD CONSTRAINT fk_venda_usuario
    FOREIGN KEY (usuario_id) REFERENCES public.usuario(id);

ALTER TABLE ONLY public.venda_card
    ADD CONSTRAINT fk_venda_card_card
    FOREIGN KEY (card_id) REFERENCES public.card(id);

ALTER TABLE ONLY public.venda_card
    ADD CONSTRAINT fk_venda_card_venda
    FOREIGN KEY (venda_id) REFERENCES public.venda(id);

COMMIT;
