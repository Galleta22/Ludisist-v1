--
-- PostgreSQL database dump
--

\restrict de8czANQ66d4wnySUt351uatjzyggMbYzQpOZyh7ZER0xtuadFZ4oUEmMOhF0yH

-- Dumped from database version 18.0
-- Dumped by pg_dump version 18.0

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
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ai_interactions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ai_interactions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    session_id uuid,
    user_id uuid NOT NULL,
    game_id uuid,
    query text NOT NULL,
    response text NOT NULL,
    context jsonb DEFAULT '{}'::jsonb,
    response_time_ms integer,
    was_helpful boolean,
    feedback text,
    model_used character varying(50) DEFAULT 'deepseek-r1'::character varying,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.ai_interactions OWNER TO postgres;

--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: ludisist_user
--

CREATE TABLE public.audit_logs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    "timestamp" timestamp without time zone DEFAULT now(),
    user_id uuid,
    username character varying(100),
    action character varying(50) NOT NULL,
    entity_type character varying(50) NOT NULL,
    entity_id character varying(100),
    entity_name character varying(200),
    details json DEFAULT '{}'::json,
    ip_address character varying(50)
);


ALTER TABLE public.audit_logs OWNER TO ludisist_user;

--
-- Name: cafe_inventory; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cafe_inventory (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    game_id uuid NOT NULL,
    copies_available integer DEFAULT 1,
    copies_total integer DEFAULT 1,
    condition character varying(20) DEFAULT 'excellent'::character varying,
    location character varying(100),
    last_played timestamp without time zone,
    total_plays integer DEFAULT 0,
    maintenance_notes text,
    purchase_date date,
    purchase_price numeric(10,2),
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.cafe_inventory OWNER TO postgres;

--
-- Name: game_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.game_categories (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    slug character varying(100) NOT NULL,
    description text,
    icon_url character varying(255),
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.game_categories OWNER TO postgres;

--
-- Name: game_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.game_categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.game_categories_id_seq OWNER TO postgres;

--
-- Name: game_categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.game_categories_id_seq OWNED BY public.game_categories.id;


--
-- Name: game_category_mapping; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.game_category_mapping (
    game_id uuid NOT NULL,
    category_id integer NOT NULL
);


ALTER TABLE public.game_category_mapping OWNER TO postgres;

--
-- Name: game_rules; Type: TABLE; Schema: public; Owner: ludisist_user
--

CREATE TABLE public.game_rules (
    id uuid NOT NULL,
    game_id uuid NOT NULL,
    rule_type character varying(50) NOT NULL,
    title character varying(255) NOT NULL,
    content text NOT NULL,
    ai_processed_content text,
    keywords json,
    difficulty_level integer,
    "order" integer,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.game_rules OWNER TO ludisist_user;

--
-- Name: game_sessions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.game_sessions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    game_id uuid NOT NULL,
    table_id integer,
    cafe_location character varying(100) DEFAULT 'Monster Dojo'::character varying,
    players jsonb,
    facilitator_id uuid,
    start_time timestamp without time zone DEFAULT now() NOT NULL,
    end_time timestamp without time zone,
    rating integer,
    feedback text,
    table_number integer,
    facilitator_notes text,
    is_completed boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.game_sessions OWNER TO postgres;

--
-- Name: games; Type: TABLE; Schema: public; Owner: ludisist_user
--

CREATE TABLE public.games (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    description text,
    bgg_id integer,
    min_players integer,
    max_players integer,
    min_age integer,
    playing_time integer,
    complexity_rating double precision,
    image_url text,
    game_metadata json,
    is_active boolean,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.games OWNER TO ludisist_user;

--
-- Name: tables; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tables (
    id integer NOT NULL,
    table_number integer NOT NULL,
    capacity integer NOT NULL,
    is_available boolean DEFAULT true,
    current_session_id uuid,
    reserved_until timestamp without time zone,
    location character varying(100),
    amenities jsonb DEFAULT '[]'::jsonb,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.tables OWNER TO postgres;

--
-- Name: tables_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tables_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tables_id_seq OWNER TO postgres;

--
-- Name: tables_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tables_id_seq OWNED BY public.tables.id;


--
-- Name: user_game_session; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_game_session (
    user_id uuid NOT NULL,
    session_id uuid NOT NULL
);


ALTER TABLE public.user_game_session OWNER TO postgres;

--
-- Name: user_recommendations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_recommendations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    game_id uuid NOT NULL,
    recommendation_type character varying(50) NOT NULL,
    score double precision NOT NULL,
    reason text,
    generated_at timestamp without time zone DEFAULT now(),
    was_accepted boolean
);


ALTER TABLE public.user_recommendations OWNER TO postgres;

--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    username character varying(100) NOT NULL,
    email character varying(100) NOT NULL,
    password character varying(255) NOT NULL,
    role character varying(20) DEFAULT 'player'::character varying NOT NULL,
    experience_level character varying(20) DEFAULT 'beginner'::character varying,
    preferences jsonb DEFAULT '{}'::jsonb,
    stats jsonb DEFAULT '{}'::jsonb,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now(),
    last_active timestamp without time zone DEFAULT now()
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: game_categories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.game_categories ALTER COLUMN id SET DEFAULT nextval('public.game_categories_id_seq'::regclass);


--
-- Name: tables id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tables ALTER COLUMN id SET DEFAULT nextval('public.tables_id_seq'::regclass);


--
-- Data for Name: ai_interactions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ai_interactions (id, session_id, user_id, game_id, query, response, context, response_time_ms, was_helpful, feedback, model_used, created_at) FROM stdin;
\.


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: ludisist_user
--

COPY public.audit_logs (id, "timestamp", user_id, username, action, entity_type, entity_id, entity_name, details, ip_address) FROM stdin;
f5b378a4-fcad-4e3d-8131-56102883b355	2025-12-14 20:19:47.619683	c05fc492-35c3-46b5-9329-31a2748625bc	admin	LOGIN	User	c05fc492-35c3-46b5-9329-31a2748625bc	admin	{"role": "admin"}	\N
68279108-539c-4d54-89fd-92fdb3f5e970	2025-12-14 20:20:08.382736	c05fc492-35c3-46b5-9329-31a2748625bc	admin	LOGIN	User	c05fc492-35c3-46b5-9329-31a2748625bc	admin	{"role": "admin"}	\N
92eac711-f384-4523-b03b-dc44fc8c23da	2025-12-14 20:30:10.517636	c05fc492-35c3-46b5-9329-31a2748625bc	admin	LOGIN	User	c05fc492-35c3-46b5-9329-31a2748625bc	admin	{"role": "admin"}	\N
48d37fde-815e-40be-b37b-d90cb9553846	2025-12-14 22:46:01.33303	c05fc492-35c3-46b5-9329-31a2748625bc	admin	LOGIN	User	c05fc492-35c3-46b5-9329-31a2748625bc	admin	{"role": "admin"}	\N
ecd14f3a-c47c-4683-b3f2-8b67c7b980df	2025-12-14 23:35:11.204381	c05fc492-35c3-46b5-9329-31a2748625bc	admin	UPDATE	Rule	caef8b4e-1834-4a41-bd9f-38dd7025970f	Regla 1	{"old_values": {"title": "Regla 1", "content": "Distribuye tus ej\\u00e9rcitos en tus territorios al inicio.", "rule_type": "gameplay"}, "new_values": {"title": "Regla 1", "content": "Distribuye tus ej\\u00e9rcitos en tus territorios al inicio.,", "rule_type": "gameplay"}}	\N
7c06247f-d63c-4b15-a4c6-88be5f2681a3	2025-12-14 23:35:19.693947	c05fc492-35c3-46b5-9329-31a2748625bc	admin	UPDATE	Rule	caef8b4e-1834-4a41-bd9f-38dd7025970f	Regla 1	{"old_values": {"title": "Regla 1", "content": "Distribuye tus ej\\u00e9rcitos en tus territorios al inicio.,", "rule_type": "gameplay"}, "new_values": {"title": "Regla 1", "content": "Distribuye tus ej\\u00e9rcitos en tus territorios al inicio.", "rule_type": "gameplay"}}	\N
242b7089-5320-48f8-a42b-c3c1ca3fd20d	2025-12-14 23:35:27.857059	c05fc492-35c3-46b5-9329-31a2748625bc	admin	UPDATE	Rule	0e2bd3f6-fc05-4cac-a498-66636bfcae7a	Regla 2	{"old_values": {"title": "Regla 2", "content": "En tu turno, recibe nuevas tropas seg\\u00fan el n\\u00famero de territorios.", "rule_type": "gameplay"}, "new_values": {"title": "Regla 2", "content": "En tu turno, recibe nuevas tropas seg\\u00fan el n\\u00famero de territorios.,", "rule_type": "gameplay"}}	\N
3c271ec2-ddc1-439a-8f43-2f6a6982627d	2025-12-14 23:35:33.565558	c05fc492-35c3-46b5-9329-31a2748625bc	admin	UPDATE	Rule	0e2bd3f6-fc05-4cac-a498-66636bfcae7a	Regla 2	{"old_values": {"title": "Regla 2", "content": "En tu turno, recibe nuevas tropas seg\\u00fan el n\\u00famero de territorios.,", "rule_type": "gameplay"}, "new_values": {"title": "Regla 2", "content": "En tu turno, recibe nuevas tropas seg\\u00fan el n\\u00famero de territorios.", "rule_type": "gameplay"}}	\N
e147c6f3-3130-4e5d-b64e-589fe2668e70	2025-12-14 23:35:40.401744	c05fc492-35c3-46b5-9329-31a2748625bc	admin	UPDATE	Rule	b178a67d-36be-44a9-896d-067da1a0c9ce	Regla 3	{"old_values": {"title": "Regla 3", "content": "Ataca territorios enemigos lanzando dados. El n\\u00famero m\\u00e1s alto gana.", "rule_type": "gameplay"}, "new_values": {"title": "Regla 3", "content": "Ataca territorios enemigos lanzando dados. El n\\u00famero m\\u00e1s alto gana.,", "rule_type": "gameplay"}}	\N
1ea71e64-9476-4d02-a530-d0b6ca148913	2025-12-14 23:35:45.792717	c05fc492-35c3-46b5-9329-31a2748625bc	admin	UPDATE	Rule	b178a67d-36be-44a9-896d-067da1a0c9ce	Regla 3	{"old_values": {"title": "Regla 3", "content": "Ataca territorios enemigos lanzando dados. El n\\u00famero m\\u00e1s alto gana.,", "rule_type": "gameplay"}, "new_values": {"title": "Regla 3", "content": "Ataca territorios enemigos lanzando dados. El n\\u00famero m\\u00e1s alto gana.", "rule_type": "gameplay"}}	\N
69df2779-778f-4e69-8f1e-f6d7064580b0	2025-12-14 23:35:51.568951	c05fc492-35c3-46b5-9329-31a2748625bc	admin	UPDATE	Rule	deac7e96-7dcd-4153-acc7-b809f7cd7f6e	Regla 4	{"old_values": {"title": "Regla 4", "content": "Si conquistas un territorio, debes mover tropas a \\u00e9l.", "rule_type": "gameplay"}, "new_values": {"title": "Regla 4", "content": "Si conquistas un territorio, debes mover tropas a \\u00e9l..", "rule_type": "gameplay"}}	\N
1fdf5a76-9b80-4cea-930f-ff56a7691913	2025-12-14 23:35:56.733875	c05fc492-35c3-46b5-9329-31a2748625bc	admin	UPDATE	Rule	deac7e96-7dcd-4153-acc7-b809f7cd7f6e	Regla 4	{"old_values": {"title": "Regla 4", "content": "Si conquistas un territorio, debes mover tropas a \\u00e9l..", "rule_type": "gameplay"}, "new_values": {"title": "Regla 4", "content": "Si conquistas un territorio, debes mover tropas a \\u00e9l.", "rule_type": "gameplay"}}	\N
d82bc654-9aee-48c8-873a-66f1eeddfba5	2025-12-14 23:41:35.197445	c05fc492-35c3-46b5-9329-31a2748625bc	admin	LOGIN	User	c05fc492-35c3-46b5-9329-31a2748625bc	admin	{"role": "admin"}	\N
5aee8294-c496-48a4-a3d3-d915dc50dc46	2025-12-14 23:41:36.267288	c05fc492-35c3-46b5-9329-31a2748625bc	admin	CREATE	Game	f9d3e9f0-d19b-4f5a-b640-121ac0ef2a9a	Juego Test Large Image	{"min_players": 2, "max_players": 4, "playing_time": 0}	\N
f61275e3-4062-4664-9ec5-40a8710da551	2025-12-14 23:42:14.772939	c05fc492-35c3-46b5-9329-31a2748625bc	admin	CREATE	Game	8640288e-7784-488e-8ddc-8cf208cfe687	cats	{"min_players": 2, "max_players": 10, "playing_time": 60}	\N
1f16afa1-8d91-4e54-a150-73f5f32ada6a	2025-12-14 23:42:57.990671	c05fc492-35c3-46b5-9329-31a2748625bc	admin	CREATE	Rule	679d5355-4881-4cbd-b809-51f2539b6d1e	regla 1	{"game_id": "8640288e-7784-488e-8ddc-8cf208cfe687", "rule_type": "gameplay"}	\N
18f0bd92-b1e8-4657-89ec-2a94a0dea8b8	2025-12-14 23:43:46.504571	c05fc492-35c3-46b5-9329-31a2748625bc	admin	DELETE	Game	f9d3e9f0-d19b-4f5a-b640-121ac0ef2a9a	Juego Test Large Image	{"sessions_deleted": 0}	\N
3f3eb64d-6cd9-4bc4-87dc-f5cf0db5537d	2025-12-14 23:46:24.412978	c05fc492-35c3-46b5-9329-31a2748625bc	admin	LOGIN	User	c05fc492-35c3-46b5-9329-31a2748625bc	admin	{"role": "admin"}	\N
014a9c46-4d5b-4ab5-90f2-70e50df31c26	2025-12-14 23:49:51.098369	c05fc492-35c3-46b5-9329-31a2748625bc	admin	LOGIN	User	c05fc492-35c3-46b5-9329-31a2748625bc	admin	{"role": "admin"}	\N
8e3c9d96-5dfb-4e2b-af10-8b27e4c84ac5	2025-12-14 23:51:32.971844	c05fc492-35c3-46b5-9329-31a2748625bc	admin	LOGIN	User	c05fc492-35c3-46b5-9329-31a2748625bc	admin	{"role": "admin"}	\N
c5697d76-bc36-4a6a-a4eb-af8832388d51	2025-12-14 23:52:09.627578	c05fc492-35c3-46b5-9329-31a2748625bc	admin_updated	LOGIN	User	c05fc492-35c3-46b5-9329-31a2748625bc	admin_updated	{"role": "admin"}	\N
027c3142-54ec-4ca4-a632-e9973ecb5500	2025-12-15 00:23:27.765311	19b4fb1a-2377-45c2-b0b4-5eb4a4c00540	jorge	LOGIN	User	19b4fb1a-2377-45c2-b0b4-5eb4a4c00540	jorge	{"role": "player"}	\N
453ae135-f932-4c9e-afff-fbb6943eb7da	2025-12-15 00:24:33.438639	8934440b-d17f-4575-b0da-3f7ba8d9586b	pedro	LOGIN	User	8934440b-d17f-4575-b0da-3f7ba8d9586b	pedro	{"role": "facilitador"}	\N
bbb86290-02f1-4646-93da-bcc54ec167a1	2025-12-15 00:24:44.009149	8934440b-d17f-4575-b0da-3f7ba8d9586b	pedro	UPDATE	Game	8640288e-7784-488e-8ddc-8cf208cfe687	cats	{"old_values": {"name": "cats", "description": "juego para gatos", "min_players": 2, "max_players": 10, "playing_time": 60, "complexity_rating": 1.0, "image_url": "data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wCEAAkGBxESEhUTEhMWExMVFxkYGBcYFxcbGBgXGRUYGBUVGhoYHSggGBolGxUYITEhJSorLi4uFx8zODMsNygvLisBCgoKDg0OGxAQGi0fIB8tLS0tKy0tLS0tLS0tLS0rLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLf/AABEIAKgBLAMBIgACEQEDEQH/xAAcAAEAAgMBAQEAAAAAAAAAAAAABAUDBgcCAQj/xAA+EAABAwIDBQUGAwgBBQEAAAABAAIRAyEEEjEFQVFhcQYigZGhBxMysdHwQlLBFCNicoKi4fEzFVOSstJD/8QAGQEBAAMBAQAAAAAAAAAAAAAAAAECAwQF/8QAHxEBAQACAwADAQEAAAAAAAAAAAECEQMhMRITQTJR/9oADAMBAAIRAxEAPwDhqIiAiIgIiICIiAiIgIiICIiAiIgIiICyUKLnuDWgucdANVjXafZJ2RFKl+2Vm/vHj92D+FnHqfkq5ZaWxx245i8M+m8seC1zTBB1CwrffbLhQ3GtqtH/ADUWuceLmudTP9rWrQlMu4izVERFKBERAREQEREBERAREQEREBERAREQEREBERAREQFkw9Fz3BrRLnGAOaxrefZjs4OdVrkSaeVjOTn5iT1Ab6quWWptbHH5XSsxPYjGNEhgJj4cwnwWu4ig9ji17S1w1BEFd6wwkx9VX9qOzVHE0znADo7tQC7TxPFvEb1jOXKetrxS+OIopO0cDUoVHUqghzTB4HgRxBUZdEu3PZoREQERScBg3VXZRYASTuAS3RO1r2L2GcZiqdOO5IL/AOUbvHRfpDEgU6YY0WAiy0L2TbGbSpmtHxGG8SBv+fot8r3K5/l8rt0zHU04v7Z3j3+HE6USfOo7w3LnS6l7Ztnk1GVLWptG+YBcTbq5cxZRJE6Dif04+C2x8YZ+saLIco0v6BeCVZV8REQEREBERAREQEREBERAREQEREBERAREQEREBdK9lh/cV+dVn/o5c1XQfZXix+/ok37tQDkJa8/3MWfJ/LTi/pv+BbDiTpy+qtvjEBu7fp5KjfULXACb8FbYPEmLud4NMrndVmmjduuzPvmg02/vWfBNs7bzTJ4zdviN65VUplpLSIIJBB4gwV+ge0bZYTw32nwWhY3CUq8vexvvd50ziSJP8XPercefx6/GfJx/Ltz2nRc74Wk9AszdnViY927yW/7MDQ1wptykfhi7uc8fopGKe5oJzWIIPdu1/wCUjcY3rT7L+RnOKf61nY/Y8vAdWdkE/CPiP03KwxGFp04p0m5GkgE6mJ1PFTgyrkbUAsRMbxpM+oncsj3RVDXNim8CB+V0X11/xuVbcr6vJjPHRuy9Vopim2AAABHAAADrZXzmHzWk9lg1joAdEkidIF2+OvkFtuHqNd32mZ08VSddNPXKPbJiaArtbkzVWsaJOgu4iRFzB471zB7y4yTJXafa72da+mMWB36eVjwLAsJMHkQT5LjbsQ4WHc5C3nvPiujC9OXkmsngUXflPkV8fTI1EL46oTqSfFeVdQREQEREBERAREQEREBERAREQEREBERAREQEREBXfY3G+5xlB+7OGu5tf3XDyKpFK2YXe9p5dczfnyUZdxON1Y7njmZXS2C03H+IWBmPqsBc4tY3cIAnzuVJDwyi941JtyGUGPVa3+zvrVgfibeQN4I+i4cLt6Wa2xOO96IbUDidw59bFQK+w3EXGSBE6i8XjgrHDbHZT74eZG5wIdI62PpqvWNcXi9hlPnHkCreeMr2qKOEyOcWRmEET8IMkEzvsfNR6+CnEsk2MZhM53DL3jygq2xuVzXU3EkEjQXFpEcRoI5cQotSsyniKbXCCW6gy13eBdB3aGJ4K8qliw2Zs2WmmRlcS6ODs0ktHIwo3/S20muNZpdTazMQbw4Oy5m7xYytj2PgHtqTJfSfD/4qb73H8JBv1VltnZXvmubucC09CQT8vVNo01/BOdSc2SMri7IY1GUls9YHjK2TDhvdnumLHc6LfMqo2vstzqBZcuYA5p3y0QNNxE+a84X3owlAG78pnzAkyoSsu0TPeUHtNxabaxMjlpqvzhtbD+7qubzJ8zuix8LddV+j8HXOXK8SIvfS17a71xv2l7DfSrl4b+7fcET5dVrx38Z8k/WkIiLZgIiICIiAiIgIiICIiAiIgIiICIiAiIgIiICIiAtz9nfZ19asKrmkMpmQb3PBYuyPYfEYtwJZFPe4yBHguy7L2O3D0hTYLDfxWHNyamo34ePd3Wp9pa76WYNdbhHiN/Mr52SxLjL3scI1MQesHUKx20Jqm2gEW0sPVRXZmsOpJ0E/d1z4+OjL1YPxTXgm+XcBPh4rydHOgC1iqzDv4jTpAnQT9B4qzo3ESPX5T81JtR1sS4aNJcBq0br24aKRj9nOxFIQAHtLXNJsbRI05eip+023HUzloNAiW+84kROXpYT81VbN7UY1jhNT3jT+FwEHlIAI9VpMbrcZXKb0612WxbxTYKo74aASdTbU84jyWwO/MPELUdgbVbiGB4EOEhzTqHDUH74LYcNiLaqqy6Zhg9sxw+ei5l7Ue1D6VYYTDENLWj3rh8XeEtpNjTukEkX7wXU9lutC4T7TNl127SrvaxxzOa5rgCZmmwRPKI8FrjGdq+7DkNZ795cA/WXEgHMAfiuDefA8Fm9pGBe7C1Q9tgM7HAk/D8QIi1ieK17Zb6po08E0TXqPLnxcMYSZcY07r3eMLce2GNnC12tvlpuFhJk5W8De/BResukzvF+eyvi9PEE2jlwXldDmEREBERAREQEREBERAREQEREBERAREQF9AU3ZOyauIflptni4/C0cSVuux+z9DDkOcfe1eYGVu+QI15qmXJMV8eO5NV2b2ZxNa4YWN/M8EA9N5XTexns6osipVcajuQIHTVe9j0H1nxNpvZdGwWFFNoAsAsMuTKt5x4xIw2Haxoa1oA4BY6zQpBKiVXLKtI1jb2GGeY3cFR4x/eiNBpu9Pu62vatOWzvWm7VxOUEDUyN6jFN8ecbtFtGmHObfgDBOskeKx9nqj8Q8lwbSad0y4zvsICrjgnuIc4zHlHKVIrVDTu06bo/RaKbVnafCvA921t6RcHAa5S5zmv5gh3mCqbY1Kq6KYEMDs5cRESACZ6NW8Ox1LEZW16ZD2/BUa4teN5E/os9Ls/Qq2/aKxH5SQPGzQVpM9Ttncd3pTbC2qKeNMWpvgO66A9dF0phWuUex9FpblBEa87K/pNi06W8NypbtpIvNk4uI4zCh9qOzDMVVFR2bKWBpDHFp1cZka6gQseGrhvRbNhKmZtladzSMuu3Pv+mMw/7rDUsk/E7eerjcrB2srDDbPq3Ac5obckXO5pF5ME+FtV0xmHaTdo8lwn277Ud+0NwrSMjBmIBuXOH4h05KccO1Ms+nLKlYnWPBoHyCxqQMG/UjKOLiGjwza+C8Oawb83Sw8zf0XQ52OF8Xpz/AcAvKAiIgIiICIiAiIgIiICIiApGFwdSo4NY0knkVtWxezzKXer5Xu/7eo/2rynhXu+Fpa3gBaPDdyWOXNJ42x4bfWls7OVYklo9SOv3uWaj2c/M6eQB+a3TD7MkWEETrFucH71Uo4FrWkEgO8T6xoQqfbWn1RUYCp7tgYxopjkJkjUuJN/8AK9CrUNzBPMHj1ViQDIIAFrg8d08oXksa06yRuvH3v8FTa73ge0lenGVrY5WP3ZbhsPtPn+Ly3/JaFVcZEfc8V5p1zIMmeI1UaNuyMxQcLFYqrwtE2J2gLDkfdumbhbetrGIDmhzSDzVamMWLfMjcqOvhGl4cfGyt6rgeqiOaDbiqrImIotEbxKrcdSpv/F1P38laVMMbgmAeCwPwbQZIV4rVJlbIBcXzoAL+I3T1Wz7AwV5cB04eCiU2tabBXWAIa2ylXS0MKHVYsuc8D5LDVrcbKRVnajS6A6YO66vtgbXJdC1bF9mmPl1BxY6c0AwCforjsq1zajw8RlInrlFvVJvbpl4/ru/XQA+0riftdoMpYs1A0gvaHPqObXDJ0Dc9OzrDwgarsH7QIXHfaRtuq+u59HLXoUgQ4Mc9lWnHxvD2OBLZgHUCLgarePPvjmtSpUnuCiZ3N9ySZ6tzOPWSsDnYu/8AzAb8uYD+2yssRXo1QXZPejUloa2q3jIZlt/Ec4vqFXvwFB//AA1oP5KlvAOA73kPpozQjhKm9jh1BHzWJ7YMW8LrPicDVp/EwjnqD0IsVGUoEREBERAREQEREBERAREQdVIo0+845uW+QpGExhecx7rRMNjvHh4KGymNQcjQ0Tw11vpuWL3rpLaQbk+EudmEkkHkSdbLi07trBpq5i42jTLAO+Lfeqyy+4bEnUugaSI6wPVRX0g0g+86g7jqLbiToFLxDwWXvLbxEiCLADQnjZBgFCoZBa3Id4JvE6W1R2QHLcZgCHSQN8624qZhWMGUkjjD3DXz5cCseMfmlhb07tpHME8YRCuq4UgzYjceUSDy4KM+nexiOO/QHw+it6rw0wBZgb8RsRr4j1WBzARY3mA2LcZHJShAD4n16q42XtR1I905mzdpPryKqatOBoRqfvf/AKXzDOg38fqlht0Wm5tVgezy+YKxVKci2qpdgY803Xu06/VbdWw0gPbcR5hUsW2qmP3OC816QIVg6gCo/uDKQqodSIOkqRQrOBA1/TorWnhw6baKxw2zW8PvirztS1WVKwNsxNtyw1KRPwieZ5LZaex6cRCgdo2UsLQdUc4hoHH09FaYo+UV2GhliZPAcVKw9H3YfWqHKDczyC02p20wlFpdcnMQATrEST5rUe1XbutixkH7umBOVpjMNTf82Ug8oV8carc5Fvt72jVqji2nDaYGa0y4DKTJ1FifFq1valUgMxWGOUuGa2/JZ9MjiyZEfhLgLMC1vEPh0i4cPObO89Y3Sp3Z/GmH0DfN36c6Cswd1uuj25qZG/MFrrTHe3vLTxBDsOPcYka0wYY8/mpH8Dv4NOHBQH4hrjFZkO3ubDXc8zfhJ8jxKw4unkecpMWc078pAc3xgjxVo2uzFNDagiuNHD/9OR4v+fXWUMGHqubanVbUb/2392eUExP8rpXitTLvhkP1NN4k/wBJI7w5a9dVEq4Vw0hw4i/mNy8iuYg3A05HiDuUoYyZXxSfeh/x2d+fj/N/9a8ZWGrSLTB/wRxB3hB4REQEREBERAREQEREHRX1DlZmEhsQB+MmSHOO8T6BZG1ZbmHwNdAJM3JBJA8dViqPzgaSbA/lgEwPCVOw9RgYQWgNEA8TAj76hcjseKpYDb4tNC4W1ItxU0YR4pNLW5Mx7pJ70QbkaDjvPRQsH3CXPjvA9A0CRPOL+MLPjse92Qi7QNSL6d7wg71A+4fZjM25zojMdxny3dVKNM90tJO6LnXTrMeihtwgIz1Cf4WiwYJ4byQFPw+K7psRHwi4gbhxKJRXVntnuyHSTYmZg799/JKtQOMgZCRrukxB+XovrsU94FpkxEaXMr5iaQ0AkzqbNEifnZEPJpnQ3J38D+o5rC6iRcXB+akgPpCLOvc6mLwB4XXinYZhpA/0pHvDVckbpvv6reOy+1Gke7cel/RaGSJET8t27zUulXc1pymCGyCdTH3ooHRcThsskXBusQboVR9lO0ecijWNySAd08FtVXCkXHFRcdI284aiNFYspcFEwpHRWlEWV8YrlXpgXM/bDtJuQUhVyOjQ/CSdBO4908oN9xXRsdXyMc78rSfIL869v9pPrOcHOJLiXZTeC0Nd3Twio7/xHRayM7WoY+tmMcC71e4/qFGc8/fQD9F5KLVkL1TqFpDmmCCCDwIuCvKILrb9FtnsENzOECwALi4ADhm95H8OVUqt82YPp/wMcOTm02Zj17sf1FVJQTPee91MVdzpjPycdzue/fxUao90w7UayL/VY1IFUOEP1Gjt45HiPUeiCOstOsQIN28D8xwK81KZbr4HcehXhBkqMGrTI56jr9VjREBERAREQEREBERB0DFOdDBNmgm24k/oNFlwbrAvmJkaDu8fEx5KBhX5pJ3DMZ5E29ZUqtlDHOBJIBLOpjzXLp17ZqtcPfkEuY4iSOREx5FXOzKIymoQSQ0gNjjOsaD6qswWHyljc0GADrImznSdd6tGVA1hHEy1u9zg0wDy3/6UVMY8VhnOzOJGUOy93UzBcBOgANis1HDtuLnWJ43NxyXvCV4B3u3QLWAlx5AR5QvtCoDndmbac3Q5oA5mTPhzVUp9KixjAIJeDrz0PWNVCflzEOjvQCI1OYkfTwXyjizDhEAkmHDVsTfrmF+SxurggwbzxmwbI14z9wiXp2Gc1sggumSLeAkWA/wlNgiCN2Ujdu4cVkY8ODnEDjvuJuAJ+Sh4upTke6nKdReQYvPLoiGLENIuGmNDGmkC6yU4I5jf+vqpeHxD5LS2Wmx3/SYn1WDH4Oo0ZqZB4jLB9FO0K3B1XUqtgRlcHagwBeR4LtWxcU2tTa6PiEwdbrigfI7zQZsZvHH76rduwe38jBTfNiAJjeQAFeKWN8fhoKkUrLFTx9Mn4gfFSC4blaRW1QducaaeEqEAEm0HgdV+cNqV8wL2/hdImdxh2puIfSH9PK/cPa1i4w7WjU5nW17on5SPFcCwdUOc5hNqnH814njqepjRaYs8kOoBNtDp9F4X1wIsdy+K6gvVNskDiYXlEEj9pIqGo38xInmV4xLA1xA01H8pEj0KxLMe8wcWW/pJkeRJ/wDIIMKIiD2yoRbUcDp/g819LQdLHgf0Kxog+kL4iICIiAiIgIiICIiDdmuDWkgWtJk3HD1WfBPzE20Fh/T3fGYRFzV0xIFVxqS4QbjlqL+Z9FJpVzmBIy3i+oERfpbzRFCzJhMYKckEwwQYm/EAcP8ACy4dx90wgQ92aRuEEwP7ib8URQPlPFuNQOIkAfDyI3boBUnZ4uTNg0F2lidR009ERKRPq12XptEjWOcm48D6L5QYBfuyRoRBBBsQfFEVVjBYgSJjXXqL26hTnVALBtifLf8AfVEU6Ih4jZ1OsS5pAcbW4gLHTwBaIiHi4jWOIK+okK2Ls7UpPGWCHC0k97cdeq2qnVLREyiK+LPJy32obbY52SSMoIa6xGeNDw3eV9y4/XbBDm/C645cW9Qf0O9EW+PjDL16xRzQ/ebO/mGp8dfPgo6IrKiIiAvdJ0G+hsen3fwREHx7YMLyiICIiAiIgIiICIiAiIgIiIP/2Q==", "game_metadata": {}}, "new_values": {"name": "cats", "description": "juego para gatos.", "min_players": 2, "max_players": 10, "playing_time": 60, "complexity_rating": 1.0, "image_url": "data:image/jpeg;base64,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", "game_metadata": {}}}	\N
32abef30-6eda-4dbe-9e90-b2e99dc3e882	2025-12-15 00:24:54.96304	8934440b-d17f-4575-b0da-3f7ba8d9586b	pedro	UPDATE	Rule	679d5355-4881-4cbd-b809-51f2539b6d1e	regla 1	{"old_values": {"title": "regla 1", "content": "se juega por derecha", "rule_type": "gameplay"}, "new_values": {"title": "regla 1", "content": "se juega por derecha.", "rule_type": "gameplay"}}	\N
120e1795-dcb6-4042-8943-6bdf4ee31108	2025-12-15 00:25:14.079972	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	LOGIN	User	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	{"role": "admin"}	\N
cf0367bf-a21d-4875-bfbf-17498241cbc2	2025-12-15 00:32:57.006105	19b4fb1a-2377-45c2-b0b4-5eb4a4c00540	jorge	LOGIN	User	19b4fb1a-2377-45c2-b0b4-5eb4a4c00540	jorge	{"role": "player"}	\N
7e361736-59c0-4dda-9313-f3e82bcd72d1	2025-12-15 01:04:45.824391	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	LOGIN	User	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	{"role": "admin"}	\N
a3b9b218-c882-42aa-8e45-481b61d9f676	2025-12-15 00:35:15.925021	\N	System (Seed)	CREATE	Game	dfdf6600-a4a1-4e07-a829-7c5f8d4f8471	Splendor	{"source": "seed_script"}	\N
56c6457e-7b99-4ee3-98da-750a63fdf310	2025-12-15 00:42:19.171985	\N	System (Asset)	UPDATE	Game	dfdf6600-a4a1-4e07-a829-7c5f8d4f8471	Splendor	{"field": "image_url", "value": "/assets/splendor.png"}	\N
87719621-0a2b-4bc6-9558-c2474baf7795	2025-12-15 00:35:15.573052	\N	System (Seed)	CREATE	Game	e2103c0a-1676-459b-9d64-8b4d0f3e8439	Ticket to Ride	{"source": "seed_script"}	\N
38eafb9e-a35e-449c-9249-4579595dd222	2025-12-15 00:42:19.171985	\N	System (Asset)	UPDATE	Game	e2103c0a-1676-459b-9d64-8b4d0f3e8439	Ticket to Ride	{"field": "image_url", "value": "/assets/ticket_to_ride.png"}	\N
49a2b15a-a9f7-4fb4-89c8-9b52b646fef8	2025-12-15 00:35:15.863222	\N	System (Seed)	CREATE	Game	fa478982-b152-40f6-b6c7-ce79deed42d6	Codenames	{"source": "seed_script"}	\N
e4eef2fa-5b38-40b4-99a9-7cf135933ee1	2025-12-15 00:42:19.171985	\N	System (Asset)	UPDATE	Game	fa478982-b152-40f6-b6c7-ce79deed42d6	Codenames	{"field": "image_url", "value": "/assets/codenames.png"}	\N
f0e4264a-12c4-4a8a-9b52-8c615d9f7147	2025-12-12 16:30:01.203246	\N	System (Seed)	CREATE	Game	18f11902-516a-494b-a0b5-b5d174d8c5f8	Uno	{"source": "seed_script"}	\N
96a0852f-e03f-4ea3-b91f-bc08518322af	2025-12-15 00:53:21.868853	\N	System (Asset)	UPDATE	Game	18f11902-516a-494b-a0b5-b5d174d8c5f8	Uno	{"field": "image_url", "value": "/assets/game_uno_art_1765570714379.png"}	\N
9f6615f9-abbc-45e3-bd4b-8ccbd981824f	2025-12-12 16:30:01.130939	\N	System (Seed)	CREATE	Game	901987de-e7d3-441f-9f16-091064df2c2d	Catan	{"source": "seed_script"}	\N
1d38b2ee-a022-4b38-a6f5-a9d24a141fbd	2025-12-15 00:53:21.868853	\N	System (Asset)	UPDATE	Game	901987de-e7d3-441f-9f16-091064df2c2d	Catan	{"field": "image_url", "value": "/assets/game_catan_art_1765570289538.png"}	\N
164a445a-9a37-4a6e-a597-af0225810964	2025-12-12 16:30:01.16835	\N	System (Seed)	CREATE	Game	acac7552-7e5b-453c-b776-18e20f6ff271	Risk	{"source": "seed_script"}	\N
f6483d2c-ea11-4a18-9835-afd186392f1c	2025-12-15 00:53:21.868853	\N	System (Asset)	UPDATE	Game	acac7552-7e5b-453c-b776-18e20f6ff271	Risk	{"field": "image_url", "value": "/assets/game_risk_art_1765570307155.png"}	\N
de8ec96c-2a65-492d-9956-6ba9440d0e34	2025-12-15 00:24:43.994606	\N	System (Asset)	UPDATE	Game	8640288e-7784-488e-8ddc-8cf208cfe687	cats	{"field": "image_url", "value": "data:image/jpeg;base64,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"}	\N
36cd1caf-b4a7-4bde-b5ae-7bd16cd87c6c	2025-12-15 00:35:15.769559	\N	System (Seed)	CREATE	Game	3689c6d3-bbd3-43ee-bc0e-b2a881d3951c	7 Wonders	{"source": "seed_script"}	\N
f6cd12ca-93fc-415b-a348-2d3741b1fe26	2025-12-15 00:42:19.171985	\N	System (Asset)	UPDATE	Game	3689c6d3-bbd3-43ee-bc0e-b2a881d3951c	7 Wonders	{"field": "image_url", "value": "/assets/7_wonders.png"}	\N
95454a50-fc00-41a7-b6d5-d7c6d13ede52	2025-12-15 00:35:15.708926	\N	System (Seed)	CREATE	Game	4c9234c8-4262-4b29-9c00-d698eee8e8b3	Pandemic	{"source": "seed_script"}	\N
40881e50-efbc-4281-beda-2471dfb1c848	2025-12-15 00:42:19.171985	\N	System (Asset)	UPDATE	Game	4c9234c8-4262-4b29-9c00-d698eee8e8b3	Pandemic	{"field": "image_url", "value": "/assets/pandemic.png"}	\N
e1986e0c-08a6-457b-925e-62e2ea73747f	2025-12-15 00:35:15.850347	\N	System (Seed)	CREATE	Game	6f722bf0-4ccf-42c8-aff7-ceba946be46a	Dominion	{"source": "seed_script"}	\N
263b8850-87c3-4679-a124-e8a0ce1eda33	2025-12-15 00:42:19.171985	\N	System (Asset)	UPDATE	Game	6f722bf0-4ccf-42c8-aff7-ceba946be46a	Dominion	{"field": "image_url", "value": "/assets/dominion.png"}	\N
26507ea3-7ef5-4d40-b196-7724efade764	2025-12-15 00:35:15.978986	\N	System (Seed)	CREATE	Game	781fa282-8882-4690-9d8e-bd3f22829182	King of Tokyo	{"source": "seed_script"}	\N
a2f46d87-e3b6-415d-9e6f-97a43bf24f3a	2025-12-15 00:42:19.171985	\N	System (Asset)	UPDATE	Game	781fa282-8882-4690-9d8e-bd3f22829182	King of Tokyo	{"field": "image_url", "value": "/assets/king_of_tokyo.png"}	\N
83759141-b268-45cd-81d4-779b07fa847f	2025-12-15 00:35:15.966083	\N	System (Seed)	CREATE	Game	99fc9c7b-0eb8-4c48-98d1-25246d579d14	Dixit	{"source": "seed_script"}	\N
c2f475fa-8356-4493-8abb-550eeaca2bb7	2025-12-15 00:42:19.171985	\N	System (Asset)	UPDATE	Game	99fc9c7b-0eb8-4c48-98d1-25246d579d14	Dixit	{"field": "image_url", "value": "/assets/dixit.png"}	\N
e467c300-29d2-4de7-b8b8-70748cb3b2f0	2025-12-15 00:35:15.746168	\N	System (Seed)	CREATE	Game	a42198ff-ca4c-4392-8fb8-9d6301fb2757	Carcassonne	{"source": "seed_script"}	\N
1aae1385-b6f7-46e5-b69c-a388d5225a44	2025-12-15 00:42:19.171985	\N	System (Asset)	UPDATE	Game	a42198ff-ca4c-4392-8fb8-9d6301fb2757	Carcassonne	{"field": "image_url", "value": "/assets/carcassonne.png"}	\N
3b458bf9-5a7f-4a43-82d0-061cc486f3b9	2025-12-15 00:35:15.886286	\N	System (Seed)	CREATE	Game	af296310-6b16-40e2-9085-3ad811eb813b	Azul	{"source": "seed_script"}	\N
40c57e3d-0507-4bc2-be7e-7514ef3abcf9	2025-12-15 00:42:19.171985	\N	System (Asset)	UPDATE	Game	af296310-6b16-40e2-9085-3ad811eb813b	Azul	{"field": "image_url", "value": "/assets/azul.png"}	\N
58ce34c9-a032-4096-8ac1-9d469b7ecf31	2025-12-12 16:30:01.191763	\N	System (Seed)	CREATE	Game	ce68ec8a-44c5-48a3-a8ba-83eba9892f1c	Clue	{"source": "seed_script"}	\N
e70e8726-5b29-43f0-9fe6-fab7c9522284	2025-12-15 00:53:21.868853	\N	System (Asset)	UPDATE	Game	ce68ec8a-44c5-48a3-a8ba-83eba9892f1c	Clue	{"field": "image_url", "value": "/assets/game_clue_art_1765570698978.png"}	\N
92a0348b-b10a-417c-a3b9-c57408ed81e4	2025-12-12 16:30:01.180689	\N	System (Seed)	CREATE	Game	f92c509b-4f76-4e24-b746-957943c2455f	Monopoly	{"source": "seed_script"}	\N
ea600d3b-673f-421b-8152-5021f501ad14	2025-12-15 00:53:21.868853	\N	System (Asset)	UPDATE	Game	f92c509b-4f76-4e24-b746-957943c2455f	Monopoly	{"field": "image_url", "value": "/assets/game_monopoly_art_1765570685368.png"}	\N
f1fe896d-cf0b-4db3-85dc-52d7c01409dd	2025-12-15 01:37:41.673233	\N	System (Seed)	CREATE	Game	0799d3d8-e505-4b3f-9679-51546f941330	Sushi Go!	{"source": "seed_script"}	\N
1f3148d1-4fcd-4596-9b64-201582367fbf	2025-12-15 01:42:42.517444	\N	System (Asset)	UPDATE	Game	0799d3d8-e505-4b3f-9679-51546f941330	Sushi Go!	{"field": "image_url", "value": "/assets/sushi_go.png"}	\N
af00edc8-f94d-4739-8e09-895d88bfc79f	2025-12-15 01:37:41.548815	\N	System (Seed)	CREATE	Game	24de9ee2-a519-44f8-8ff9-488972e96f54	Dobble	{"source": "seed_script"}	\N
c50ff6f4-2383-468d-98b8-ff2ba6f030d7	2025-12-15 01:42:42.517444	\N	System (Asset)	UPDATE	Game	24de9ee2-a519-44f8-8ff9-488972e96f54	Dobble	{"field": "image_url", "value": "/assets/dobble.png"}	\N
65b8bbab-bb0e-4371-9819-6ba268dc4879	2025-12-15 01:37:41.697778	\N	System (Seed)	CREATE	Game	3c273b92-2f7f-46e8-b120-fa076974d0bc	Hanabi	{"source": "seed_script"}	\N
c70e0407-dc40-4618-8ae3-e1757f2261b4	2025-12-15 01:42:42.517444	\N	System (Asset)	UPDATE	Game	3c273b92-2f7f-46e8-b120-fa076974d0bc	Hanabi	{"field": "image_url", "value": "/assets/hanabi.png"}	\N
16971ee3-d138-441f-93dc-e50ef0b45617	2025-12-15 01:37:41.629578	\N	System (Seed)	CREATE	Game	433c0315-af62-44b3-abad-77917c631c5f	The Mind	{"source": "seed_script"}	\N
061f8ede-7877-4a48-832c-11f0c2633e53	2025-12-15 01:42:42.517444	\N	System (Asset)	UPDATE	Game	433c0315-af62-44b3-abad-77917c631c5f	The Mind	{"field": "image_url", "value": "/assets/the_mind.png"}	\N
aea1fa09-c559-43b0-ba61-e5dab68a113a	2025-12-15 01:37:41.617951	\N	System (Seed)	CREATE	Game	49c0d7c3-132f-49df-a1e7-d2fc8e2ecfb6	Exploding Kittens	{"source": "seed_script"}	\N
67756399-16d0-4899-9d21-36eefec35f8f	2025-12-15 01:42:42.517444	\N	System (Asset)	UPDATE	Game	49c0d7c3-132f-49df-a1e7-d2fc8e2ecfb6	Exploding Kittens	{"field": "image_url", "value": "/assets/exploding_kittens.png"}	\N
25973354-c91a-46ad-869c-6404433c9f97	2025-12-15 01:37:41.590121	\N	System (Seed)	CREATE	Game	6c59f4bc-d273-413a-bd82-a4413f9dfe12	Sí, Señor Oscuro	{"source": "seed_script"}	\N
e8bd6735-3dee-4dd6-b46b-16ac583e637e	2025-12-15 01:44:35.811686	\N	System (Asset)	UPDATE	Game	6c59f4bc-d273-413a-bd82-a4413f9dfe12	Sí, Señor Oscuro	{"field": "image_url", "value": "/assets/aye_dark_overlord.png"}	\N
d09844d7-83f5-4b93-b5e9-b531375eb233	2025-12-15 01:37:41.604755	\N	System (Seed)	CREATE	Game	e8d6b4af-fdbb-46e4-a683-65bcf3567935	Jungle Speed	{"source": "seed_script"}	\N
284f57a7-4190-4f02-a240-47ecb804dfbf	2025-12-15 01:44:35.811686	\N	System (Asset)	UPDATE	Game	e8d6b4af-fdbb-46e4-a683-65bcf3567935	Jungle Speed	{"field": "image_url", "value": "/assets/jungle_speed.png"}	\N
e92945b9-6366-446a-9ebc-9f867e49d7a6	2025-12-15 01:37:41.642367	\N	System (Seed)	CREATE	Game	79982171-cae2-49e9-99a4-c01640b03329	Love Letter	{"source": "seed_script"}	\N
4a4f0621-98f1-4c6c-8c75-7d236505b370	2025-12-15 01:42:42.517444	\N	System (Asset)	UPDATE	Game	79982171-cae2-49e9-99a4-c01640b03329	Love Letter	{"field": "image_url", "value": "/assets/love_letter.png"}	\N
8088f94c-1f62-4c4e-b869-87220a7f7026	2025-12-15 01:37:41.685055	\N	System (Seed)	CREATE	Game	9485cd2d-3c39-41b2-bc9a-3959f0e8efc7	Bang!	{"source": "seed_script"}	\N
26aa2158-c21e-4a5f-a851-e1e1964f374a	2025-12-15 01:42:42.517444	\N	System (Asset)	UPDATE	Game	9485cd2d-3c39-41b2-bc9a-3959f0e8efc7	Bang!	{"field": "image_url", "value": "/assets/bang.png"}	\N
5fe94faa-ff39-4064-a803-290e462c965e	2025-12-15 01:37:41.656505	\N	System (Seed)	CREATE	Game	eb7cf32f-44eb-4bdc-8e1a-5b7fceb8ec29	Coup	{"source": "seed_script"}	\N
136b801a-ae4f-481b-999d-31d4db357eea	2025-12-15 01:42:42.517444	\N	System (Asset)	UPDATE	Game	eb7cf32f-44eb-4bdc-8e1a-5b7fceb8ec29	Coup	{"field": "image_url", "value": "/assets/coup.png"}	\N
c4c8bd05-2b16-4cb7-b6da-ad82e0303387	2025-12-15 02:13:33.625197	\N	System (Seed)	CREATE	Game	c0ab63f3-9a22-4a83-87ee-3b917c410e1d	Terraforming Mars	{"source": "seed_script"}	\N
8efd32be-7651-4a0b-b64c-ee1ef6b276ad	2025-12-15 02:13:33.725187	\N	System (Seed)	CREATE	Game	46e2ecdb-ec8a-4ff1-a140-ef583e8db87a	Scythe	{"source": "seed_script"}	\N
27b1a85b-298a-4833-a0c9-d1d119ca7ba6	2025-12-15 02:13:33.746089	\N	System (Seed)	CREATE	Game	6018ad32-ef62-434d-91af-d5b99bd57586	Root	{"source": "seed_script"}	\N
09f4ac57-3ad8-4a52-864e-55dcaac9c59f	2025-12-15 02:13:33.762318	\N	System (Seed)	CREATE	Game	773f8225-99d8-42ee-b182-eb55d547fff6	Everdell	{"source": "seed_script"}	\N
a92a5313-58b4-4a62-a03e-b817e572212f	2025-12-15 02:13:33.774047	\N	System (Seed)	CREATE	Game	003836e4-ddf0-4c14-9a8d-5471ab191822	The Crew	{"source": "seed_script"}	\N
4b0e4eec-bd76-4ccd-b091-be8d3f7431fc	2025-12-15 02:13:33.811464	\N	System (Seed)	CREATE	Game	3a0368b3-aa33-4650-8ab4-241b3da6ed2c	Decrypto	{"source": "seed_script"}	\N
883a4d63-917b-420a-8bcc-47d9d49c8f2e	2025-12-15 02:13:33.880569	\N	System (Seed)	CREATE	Game	6580f50c-2937-4f3b-9474-99a77aff7fb5	Skull	{"source": "seed_script"}	\N
160beb32-a256-40e1-8b1f-96ab082d928d	2025-12-15 02:13:33.892273	\N	System (Seed)	CREATE	Game	dbf41a08-d180-430b-9fe6-30a285fd8c21	Secret Hitler	{"source": "seed_script"}	\N
0f0dc23f-c52b-4ddf-befc-26f1ec4bfc60	2025-12-15 02:13:33.904983	\N	System (Seed)	CREATE	Game	51004bb3-e8f2-45ff-9537-88a3cbbf52ec	Blood Rage	{"source": "seed_script"}	\N
da499755-842f-454f-8e1a-1bd2b4052126	2025-12-15 02:13:33.915758	\N	System (Seed)	CREATE	Game	9acd1b11-cbdb-49ce-96b8-8c4c13b39ed3	Takenoko	{"source": "seed_script"}	\N
17d080ad-31a7-4140-b4da-434e531a1cb3	2025-12-12 14:19:11.940594	\N	System (Seed)	CREATE	User	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	{"role": "admin"}	\N
db835481-cda3-4798-86c2-67051d043e71	2025-12-14 23:48:07.552239	\N	System (Seed)	CREATE	User	19b4fb1a-2377-45c2-b0b4-5eb4a4c00540	jorge	{"role": "player"}	\N
d501e4e8-481b-4524-b5a1-e12a56907397	2025-12-12 12:08:04.870407	\N	System (Seed)	CREATE	User	c05fc492-35c3-46b5-9329-31a2748625bc	admin	{"role": "admin"}	\N
bec818de-4a5d-4110-9cd9-dd461f5dcfad	2025-12-15 00:22:26.301627	\N	System (Seed)	CREATE	User	8934440b-d17f-4575-b0da-3f7ba8d9586b	pedro	{"role": "facilitador"}	\N
04ec07b2-f1b7-44e4-8cfb-1060cbd94044	2025-12-15 03:38:00.300927	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	LOGIN	User	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	{"role": "admin"}	\N
afb07e79-6d17-40e7-93cd-ec9008f24078	2025-12-15 04:39:07.670216	05960edb-2c1a-409e-a370-88c42aa29a17	juan	LOGIN	User	05960edb-2c1a-409e-a370-88c42aa29a17	juan	{"role": "player"}	\N
df43c426-dcd4-46c4-afd2-3b0fcc541966	2025-12-15 05:02:00.699476	05960edb-2c1a-409e-a370-88c42aa29a17	juan	LOGIN	User	05960edb-2c1a-409e-a370-88c42aa29a17	juan	{"role": "player"}	\N
cbc79c37-95d6-4244-9d3f-c8c747aeedba	2025-12-15 05:31:30.995528	05960edb-2c1a-409e-a370-88c42aa29a17	juan	DEACTIVATE_ACCOUNT	User	05960edb-2c1a-409e-a370-88c42aa29a17	juan	{"reason": "User requested account deletion (Confirmed via Password)"}	\N
e3f795f7-0ff8-48d1-b5c2-e06162ac67e1	2025-12-15 05:31:55.108188	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	LOGIN	User	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	{"role": "admin"}	\N
53168396-c8ca-4f98-b7fc-2b5e7fefe8e0	2025-12-15 05:34:02.758545	05960edb-2c1a-409e-a370-88c42aa29a17	juan	LOGIN_FAILED	User	05960edb-2c1a-409e-a370-88c42aa29a17	juan	{"reason": "Account inactive"}	\N
9ab9cb3e-9b0d-4b96-acc5-54eda8dfe830	2025-12-15 05:36:18.798892	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	LOGIN	User	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	{"role": "admin"}	\N
19b7c216-1c69-441c-a717-2af508eafc8b	2025-12-15 06:31:24.456486	8934440b-d17f-4575-b0da-3f7ba8d9586b	pedro	LOGIN	User	8934440b-d17f-4575-b0da-3f7ba8d9586b	pedro	{"role": "facilitador"}	\N
a8053778-fed5-4f27-8baa-7d2c5162745c	2025-12-15 06:33:33.337286	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	LOGIN	User	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	{"role": "admin"}	\N
3c326f35-aa23-4a3e-b431-bcf6ffd1db93	2025-12-15 06:39:34.295873	05960edb-2c1a-409e-a370-88c42aa29a17	juan	LOGIN	User	05960edb-2c1a-409e-a370-88c42aa29a17	juan	{"role": "player"}	\N
ae8438d1-28ac-429b-8087-898b695c99d4	2025-12-15 06:40:06.083691	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	LOGIN	User	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	{"role": "admin"}	\N
d038169a-b5f2-48d1-9502-356ef151f045	2025-12-15 06:49:15.834443	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	REACTIVATE_ACCOUNT	User	05960edb-2c1a-409e-a370-88c42aa29a17	Reactivated juan	{"reason": "Admin action via control panel"}	\N
87655d4e-7ae9-4b93-97da-239ff3dd970e	2025-12-15 06:49:37.633471	05960edb-2c1a-409e-a370-88c42aa29a17	juan	LOGIN	User	05960edb-2c1a-409e-a370-88c42aa29a17	juan	{"role": "player"}	\N
2c99a775-5f7e-4569-a1da-2097aaac60c5	2025-12-15 06:49:59.60395	05960edb-2c1a-409e-a370-88c42aa29a17	juan	DEACTIVATE_ACCOUNT	User	05960edb-2c1a-409e-a370-88c42aa29a17	juan	{"reason": "User requested account deletion (Confirmed via Password)"}	\N
4f52734b-f1ef-4f30-b121-44d7bf485618	2025-12-15 06:50:12.855059	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	LOGIN	User	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	{"role": "admin"}	\N
3849a556-4640-4264-b743-f04ba1780866	2025-12-15 08:25:17.866308	05960edb-2c1a-409e-a370-88c42aa29a17	juan	LOGIN_FAILED	User	05960edb-2c1a-409e-a370-88c42aa29a17	juan	{"reason": "Account inactive"}	\N
a4c59934-21dd-4db3-8e85-14abef6d8d0f	2025-12-15 08:26:10.402122	848a7252-5024-469f-b5ae-df98c6d13486	rita	LOGIN	User	848a7252-5024-469f-b5ae-df98c6d13486	rita	{"role": "player"}	\N
7fea9368-33d5-47f0-985a-c93fc623710e	2025-12-15 08:29:25.061932	19b4fb1a-2377-45c2-b0b4-5eb4a4c00540	jorge	LOGIN	User	19b4fb1a-2377-45c2-b0b4-5eb4a4c00540	jorge	{"role": "player"}	\N
7dc5373e-100d-4c69-9013-f664779d3f3a	2025-12-15 08:29:54.560506	8934440b-d17f-4575-b0da-3f7ba8d9586b	pedro	LOGIN	User	8934440b-d17f-4575-b0da-3f7ba8d9586b	pedro	{"role": "facilitador"}	\N
0ffa0264-4423-40fc-9d21-126a7c4a61ac	2025-12-15 08:31:08.06664	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	LOGIN	User	b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	{"role": "admin"}	\N
\.


--
-- Data for Name: cafe_inventory; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cafe_inventory (id, game_id, copies_available, copies_total, condition, location, last_played, total_plays, maintenance_notes, purchase_date, purchase_price, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: game_categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.game_categories (id, name, slug, description, icon_url, created_at) FROM stdin;
\.


--
-- Data for Name: game_category_mapping; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.game_category_mapping (game_id, category_id) FROM stdin;
\.


--
-- Data for Name: game_rules; Type: TABLE DATA; Schema: public; Owner: ludisist_user
--

COPY public.game_rules (id, game_id, rule_type, title, content, ai_processed_content, keywords, difficulty_level, "order", created_at, updated_at) FROM stdin;
a47fc3f1-32c9-4c39-b402-6c50d258182d	901987de-e7d3-441f-9f16-091064df2c2d	gameplay	Regla 1	Cada jugador comienza con 2 asentamientos y 2 carreteras.	\N	[]	1	0	2025-12-12 16:30:01.151046	2025-12-12 16:30:01.151046
c3242580-9590-4d2c-9356-6a7e451857cb	901987de-e7d3-441f-9f16-091064df2c2d	gameplay	Regla 2	En tu turno, lanza los dados para producir recursos.	\N	[]	1	1	2025-12-12 16:30:01.151046	2025-12-12 16:30:01.151046
b6bc6106-7998-4153-955c-14c42a9e49a9	901987de-e7d3-441f-9f16-091064df2c2d	gameplay	Regla 3	Usa recursos (madera, ladrillo, trigo, oveja, piedra) para construir.	\N	[]	1	2	2025-12-12 16:30:01.151046	2025-12-12 16:30:01.151046
f9ba49f8-6f11-4441-9230-4f9e5318a695	901987de-e7d3-441f-9f16-091064df2c2d	gameplay	Regla 4	1 punto por asentamiento, 2 por ciudad. Gana quien llegue a 10 puntos.	\N	[]	1	3	2025-12-12 16:30:01.151046	2025-12-12 16:30:01.151046
fc7b88b4-2467-4f06-a89b-473b4fbf7030	f92c509b-4f76-4e24-b746-957943c2455f	gameplay	Regla 1	Lanza los dados y mueve tu ficha.	\N	[]	1	0	2025-12-12 16:30:01.184545	2025-12-12 16:30:01.184545
c42484ce-2081-4a40-b546-3b9692fb1c56	f92c509b-4f76-4e24-b746-957943c2455f	gameplay	Regla 2	Si caes en una propiedad sin dueño, puedes comprarla.	\N	[]	1	1	2025-12-12 16:30:01.184545	2025-12-12 16:30:01.184545
878c26a6-b708-4f16-acdd-774168234432	f92c509b-4f76-4e24-b746-957943c2455f	gameplay	Regla 3	Si caes en una propiedad ajena, pagas alquiler.	\N	[]	1	2	2025-12-12 16:30:01.184545	2025-12-12 16:30:01.184545
95f04fee-ab65-4161-b067-c0b684b6e20a	f92c509b-4f76-4e24-b746-957943c2455f	gameplay	Regla 4	Recolecta $200 cada vez que pases por la salida (GO).	\N	[]	1	3	2025-12-12 16:30:01.184545	2025-12-12 16:30:01.184545
dade5490-54b7-46df-be45-770fe8052f65	ce68ec8a-44c5-48a3-a8ba-83eba9892f1c	gameplay	Regla 1	Muévete por a mansión lanzando dados.	\N	[]	1	0	2025-12-12 16:30:01.195166	2025-12-12 16:30:01.195166
810b038a-c453-4c0b-9e0d-c1e74f56a4d6	ce68ec8a-44c5-48a3-a8ba-83eba9892f1c	gameplay	Regla 2	Haz una sugerencia al entrar a una habitación (Personaje + Arma + Habitación).	\N	[]	1	1	2025-12-12 16:30:01.195166	2025-12-12 16:30:01.195166
d15defc5-6ed3-4934-a061-fa5ac9eb9ad8	ce68ec8a-44c5-48a3-a8ba-83eba9892f1c	gameplay	Regla 3	Los otros jugadores deben refutar tu sugerencia si tienen una carta que coincida.	\N	[]	1	2	2025-12-12 16:30:01.195166	2025-12-12 16:30:01.195166
552fcfcb-24a3-4924-a8e9-cbe959c6d79e	ce68ec8a-44c5-48a3-a8ba-83eba9892f1c	gameplay	Regla 4	Gana quien haga la acusación correcta final.	\N	[]	1	3	2025-12-12 16:30:01.195166	2025-12-12 16:30:01.195166
d5f7a1d3-9c79-40ba-ae6a-f10bc03e30de	18f11902-516a-494b-a0b5-b5d174d8c5f8	gameplay	Regla 1	Juega una carta que coincida en color o número con la del centro.	\N	[]	1	0	2025-12-12 16:30:01.206892	2025-12-12 16:30:01.206892
5542ae9f-84e4-4ea3-a664-4ec2cfe392c5	18f11902-516a-494b-a0b5-b5d174d8c5f8	gameplay	Regla 2	Usa cartas de acción (Salta, Reversa, Roba 2) para molestar.	\N	[]	1	1	2025-12-12 16:30:01.206892	2025-12-12 16:30:01.206892
75eaeae6-dfbe-4dca-8df0-72661964b2df	18f11902-516a-494b-a0b5-b5d174d8c5f8	gameplay	Regla 3	Debes gritar '¡Uno!' cuando te quede una sola carta.	\N	[]	1	2	2025-12-12 16:30:01.206892	2025-12-12 16:30:01.206892
6aa7d0ba-f70d-440b-bd94-fc6891528660	18f11902-516a-494b-a0b5-b5d174d8c5f8	gameplay	Regla 4	Si no tienes carta para jugar, roba una del mazo.	\N	[]	1	3	2025-12-12 16:30:01.206892	2025-12-12 18:43:28.934764
caef8b4e-1834-4a41-bd9f-38dd7025970f	acac7552-7e5b-453c-b776-18e20f6ff271	gameplay	Regla 1	Distribuye tus ejércitos en tus territorios al inicio.	\N	[]	1	0	2025-12-12 16:30:01.172066	2025-12-14 23:35:19.67392
0e2bd3f6-fc05-4cac-a498-66636bfcae7a	acac7552-7e5b-453c-b776-18e20f6ff271	gameplay	Regla 2	En tu turno, recibe nuevas tropas según el número de territorios.	\N	[]	1	1	2025-12-12 16:30:01.172066	2025-12-14 23:35:33.548809
b178a67d-36be-44a9-896d-067da1a0c9ce	acac7552-7e5b-453c-b776-18e20f6ff271	gameplay	Regla 3	Ataca territorios enemigos lanzando dados. El número más alto gana.	\N	[]	1	2	2025-12-12 16:30:01.172066	2025-12-14 23:35:45.772579
deac7e96-7dcd-4153-acc7-b809f7cd7f6e	acac7552-7e5b-453c-b776-18e20f6ff271	gameplay	Regla 4	Si conquistas un territorio, debes mover tropas a él.	\N	[]	1	3	2025-12-12 16:30:01.172066	2025-12-14 23:35:56.60809
679d5355-4881-4cbd-b809-51f2539b6d1e	8640288e-7784-488e-8ddc-8cf208cfe687	gameplay	regla 1	se juega por derecha.	\N	[]	1	0	2025-12-14 23:42:57.968553	2025-12-15 00:24:54.934551
103e4815-f0a2-4e9b-8780-3619f0a9e21f	e2103c0a-1676-459b-9d64-8b4d0f3e8439	Turno	Robar Cartas	Puedes robar 2 cartas de vagón del mazo o de las visibles.	\N	[]	1	0	2025-12-15 00:35:15.692001	2025-12-15 00:35:15.692001
3dce9508-f432-41f9-ad37-458060472d90	e2103c0a-1676-459b-9d64-8b4d0f3e8439	Acción	Cubrir Ruta	Entrega cartas del mismo color para cubrir una ruta y puntuar.	\N	[]	1	0	2025-12-15 00:35:15.692001	2025-12-15 00:35:15.692001
8e105e93-6881-4cb6-8746-95dfff28a0f6	e2103c0a-1676-459b-9d64-8b4d0f3e8439	Especial	Locomotoras	Las locomotoras son comodines y sirven para cualquier color.	\N	[]	1	0	2025-12-15 00:35:15.692001	2025-12-15 00:35:15.692001
56b44678-3609-442a-b012-807a615d6e22	e2103c0a-1676-459b-9d64-8b4d0f3e8439	Especial	Túneles	Pagar túneles puede requerir cartas extra aleatorias.	\N	[]	1	0	2025-12-15 00:35:15.692001	2025-12-15 00:35:15.692001
ceef08d4-6c46-4889-8531-d571804b2b16	4c9234c8-4262-4b29-9c00-d698eee8e8b3	Turno	Acciones	Tienes 4 acciones: mover, tratar enfermedad, intercambiar carta o construir centro.	\N	[]	1	0	2025-12-15 00:35:15.714654	2025-12-15 00:35:15.714654
1abf3239-f335-4c08-a38c-1c538993813c	4c9234c8-4262-4b29-9c00-d698eee8e8b3	Evento	Epidemia	Al robar carta Epidemia: aumenta infección y vuelve a infectar ciudad descartada.	\N	[]	1	0	2025-12-15 00:35:15.714654	2025-12-15 00:35:15.714654
0e23ef60-c15f-4130-bbf8-f97268c55f04	4c9234c8-4262-4b29-9c00-d698eee8e8b3	Objetivo	Cura	Descarta 5 cartas del mismo color en un centro de investigación para hallar una cura.	\N	[]	1	0	2025-12-15 00:35:15.714654	2025-12-15 00:35:15.714654
2bcfb328-4cf9-4a3b-99b1-b2f530498510	4c9234c8-4262-4b29-9c00-d698eee8e8b3	Final	Derrota	Pierden si se agotan los cubos, el mazo de jugadores o hay 8 brotes.	\N	[]	1	0	2025-12-15 00:35:15.714654	2025-12-15 00:35:15.714654
e37de165-9d36-4db6-8a17-2f896c078c42	a42198ff-ca4c-4392-8fb8-9d6301fb2757	Turno	Colocar Loseta	Debes conectar la loseta nueva coherentemente (camino con camino, etc).	\N	[]	1	0	2025-12-15 00:35:15.758269	2025-12-15 00:35:15.758269
9482fabc-4d82-4bc8-9178-ed8b6812bb92	a42198ff-ca4c-4392-8fb8-9d6301fb2757	Acción	Seguidor	Puedes poner un meeple en la loseta que acabas de jugar.	\N	[]	1	0	2025-12-15 00:35:15.758269	2025-12-15 00:35:15.758269
6f57ae62-94b6-4953-92a4-7e8ed46c66cd	a42198ff-ca4c-4392-8fb8-9d6301fb2757	Mecánica	Puntar	Si cierras una ciudad o camino, recuperas tu meeple y sumas puntos.	\N	[]	1	0	2025-12-15 00:35:15.758269	2025-12-15 00:35:15.758269
e14c7a3b-0935-4cb4-9351-488e2bceffd5	a42198ff-ca4c-4392-8fb8-9d6301fb2757	Especial	Granjeros	Los granjeros se acuestan en el campo y puntúan al final del juego.	\N	[]	1	0	2025-12-15 00:35:15.758269	2025-12-15 00:35:15.758269
4df3cf6c-14bd-4aae-ac07-b77cff874af6	3689c6d3-bbd3-43ee-bc0e-b2a881d3951c	Mecánica	Draft	Elige una carta de tu mano y pasa el resto al vecino.	\N	[]	1	0	2025-12-15 00:35:15.800763	2025-12-15 00:35:15.800763
7fa2e21b-36fd-4d33-a19d-bbc61bda05c8	3689c6d3-bbd3-43ee-bc0e-b2a881d3951c	Economía	Recursos	Algunas cartas dan recursos (madera, piedra) para construir otras gratis.	\N	[]	1	0	2025-12-15 00:35:15.800763	2025-12-15 00:35:15.800763
64d8e020-1166-48ef-996d-6cc5a0204c3f	3689c6d3-bbd3-43ee-bc0e-b2a881d3951c	Objetivo	Maravilla	Puedes sepultar una carta para construir una etapa de tu Maravilla.	\N	[]	1	0	2025-12-15 00:35:15.800763	2025-12-15 00:35:15.800763
d8fd6558-d0fa-4267-8a73-0cc5959a3054	3689c6d3-bbd3-43ee-bc0e-b2a881d3951c	Fase	Guerra	Al final de cada era, comparas escudos militares con tus vecinos.	\N	[]	1	0	2025-12-15 00:35:15.800763	2025-12-15 00:35:15.800763
d5af52e8-2aef-4a38-bb8f-e1f85e4fdda0	6f722bf0-4ccf-42c8-aff7-ceba946be46a	Fase	Acción	Juega una carta de Acción de tu mano para obtener beneficios o más acciones.	\N	[]	1	0	2025-12-15 00:35:15.855675	2025-12-15 00:35:15.855675
9f191db6-2ff2-46b9-84a8-c4afda2e2abc	6f722bf0-4ccf-42c8-aff7-ceba946be46a	Fase	Compra	Usa cartas de Tesoro para comprar nuevas cartas del suministro.	\N	[]	1	0	2025-12-15 00:35:15.855675	2025-12-15 00:35:15.855675
f600f0ca-f711-41f5-917b-656a98dd1e63	6f722bf0-4ccf-42c8-aff7-ceba946be46a	Fase	Limpieza	Descarta tu mano y las cartas jugadas, y roba 5 nuevas.	\N	[]	1	0	2025-12-15 00:35:15.855675	2025-12-15 00:35:15.855675
e6811078-7a81-48a5-94ac-f2251da90207	6f722bf0-4ccf-42c8-aff7-ceba946be46a	Objetivo	Victoria	Las cartas de Finca/Ducado/Provincia dan puntos pero no hacen nada en mano.	\N	[]	1	0	2025-12-15 00:35:15.855675	2025-12-15 00:35:15.855675
5ce9bb3d-91d5-4a91-acb9-49d9e0654457	fa478982-b152-40f6-b6c7-ce79deed42d6	Turno	Pista	El espía maestro dice UNA palabra y un NÚMERO (ej: 'Nanimales 3').	\N	[]	1	0	2025-12-15 00:35:15.868315	2025-12-15 00:35:15.868315
23613085-6322-4ec2-9e5c-f7d683ba42d4	fa478982-b152-40f6-b6c7-ce79deed42d6	Acción	Adivinar	El equipo toca las cartas que cree relacionadas. Si fallan, acaba el turno.	\N	[]	1	0	2025-12-15 00:35:15.868315	2025-12-15 00:35:15.868315
19e78764-082e-40b9-a90e-18008de807c1	fa478982-b152-40f6-b6c7-ce79deed42d6	Peligro	Asesino	Si el equipo toca la carta del Asesino (negra), pierden inmediatamente.	\N	[]	1	0	2025-12-15 00:35:15.868315	2025-12-15 00:35:15.868315
18baf10e-912c-4fa7-993a-da848a8bc05c	fa478982-b152-40f6-b6c7-ce79deed42d6	Efecto	Neutral	Si tocan un inocente, acaba el turno.	\N	[]	1	0	2025-12-15 00:35:15.868315	2025-12-15 00:35:15.868315
c6ef2c59-e612-4d49-8d2b-6238b6fc76b4	af296310-6b16-40e2-9085-3ad811eb813b	Turno	Oferta de Fábrica	Toma todos los azulejos de un color de una fábrica, el resto va al centro.	\N	[]	1	0	2025-12-15 00:35:15.908421	2025-12-15 00:35:15.908421
645be0a7-985e-42ce-af43-8c8168efca44	af296310-6b16-40e2-9085-3ad811eb813b	Mecánica	Muro	Debes llenar filas de izquierda a derecha. Si sobra, rompes azulejos (puntos negativos).	\N	[]	1	0	2025-12-15 00:35:15.908421	2025-12-15 00:35:15.908421
e9441dd9-d597-456c-9e3d-9a6959b48b87	af296310-6b16-40e2-9085-3ad811eb813b	Fase	Alicatado	Al final de ronda, mueve azulejos completos a tu pared y puntúa.	\N	[]	1	0	2025-12-15 00:35:15.908421	2025-12-15 00:35:15.908421
07b5be3b-a85c-4f8c-97eb-4574633e5324	af296310-6b16-40e2-9085-3ad811eb813b	Bonus	Primer Jugador	Quien toma primero del centro recibe la ficha de -1 punto pero empieza la siguiente ronda.	\N	[]	1	0	2025-12-15 00:35:15.908421	2025-12-15 00:35:15.908421
48c50212-42b3-413e-8e73-62c622705da4	dfdf6600-a4a1-4e07-a829-7c5f8d4f8471	Acción	Fichas	Toma 3 fichas de distinto color o 2 del mismo (si hay 4+).	\N	[]	1	0	2025-12-15 00:35:15.934865	2025-12-15 00:35:15.934865
254ee53d-05a3-40b6-83a6-42100515a724	dfdf6600-a4a1-4e07-a829-7c5f8d4f8471	Acción	Comprar	Paga fichas para adquirir una carta del centro. La carta da descuento permanente.	\N	[]	1	0	2025-12-15 00:35:15.934865	2025-12-15 00:35:15.934865
aa147d05-227b-4a75-b97d-ff226a13e7f8	dfdf6600-a4a1-4e07-a829-7c5f8d4f8471	Acción	Reservar	Reserva una carta en tu mano y gana una ficha de oro (comodín).	\N	[]	1	0	2025-12-15 00:35:15.934865	2025-12-15 00:35:15.934865
4f55cf29-1192-4917-a3d5-bca0beb10e5a	dfdf6600-a4a1-4e07-a829-7c5f8d4f8471	Bonus	Nobles	Si tienes suficientes cartas de ciertos colores, un Noble te visita (3 puntos).	\N	[]	1	0	2025-12-15 00:35:15.934865	2025-12-15 00:35:15.934865
991a1798-c727-45c6-bed4-8f5038ebd37d	99fc9c7b-0eb8-4c48-98d1-25246d579d14	Turno	Cuentacuentos	El turno activo dice una frase sobre su carta y la pone boca abajo.	\N	[]	1	0	2025-12-15 00:35:15.97121	2025-12-15 00:35:15.97121
726e2414-2088-484a-8fd8-c8085ffe4f07	99fc9c7b-0eb8-4c48-98d1-25246d579d14	Mecánica	Engaño	Los otros jugadores ponen una carta suya que pegue con la frase.	\N	[]	1	0	2025-12-15 00:35:15.97121	2025-12-15 00:35:15.97121
ffe2f553-3066-4bcf-a392-0b7b84c62e5b	99fc9c7b-0eb8-4c48-98d1-25246d579d14	Fase	Votación	Se revelan todas y se vota cuál es la del cuentacuentos.	\N	[]	1	0	2025-12-15 00:35:15.97121	2025-12-15 00:35:15.97121
050da74b-0c88-4faf-95be-0acbfb50b3d2	99fc9c7b-0eb8-4c48-98d1-25246d579d14	Sistema	Puntuación	Si todos o ninguno aciertan, el cuentacuentos gana 0. Si solo algunos, gana puntos.	\N	[]	1	0	2025-12-15 00:35:15.97121	2025-12-15 00:35:15.97121
3ed2155f-926b-4a95-8d46-23cad4d79fe6	781fa282-8882-4690-9d8e-bd3f22829182	Turno	Dados	Tienes 3 lanzamientos para buscar Ataque, Energía, Cura o Puntos.	\N	[]	1	0	2025-12-15 00:35:15.983733	2025-12-15 00:35:15.983733
29557fff-739c-40b5-9e2f-ff9fbd7cbee1	781fa282-8882-4690-9d8e-bd3f22829182	Posición	Tokio	Si atacas y Tokio está vacío, entras. Si estás dentro, atacas a TODOS los de fuera.	\N	[]	1	0	2025-12-15 00:35:15.983733	2025-12-15 00:35:15.983733
a73cace7-b05f-4691-a8b8-a3288a707bce	781fa282-8882-4690-9d8e-bd3f22829182	Restricción	Curación	No puedes curarte (corazones) si estás dentro de Tokio.	\N	[]	1	0	2025-12-15 00:35:15.983733	2025-12-15 00:35:15.983733
acf8438a-955e-47e8-8602-90153bc28bbf	781fa282-8882-4690-9d8e-bd3f22829182	Opción	Poderes	Gasta cubos de energía para comprar cartas de evolución permanente.	\N	[]	1	0	2025-12-15 00:35:15.983733	2025-12-15 00:35:15.983733
1ee2fb7b-9831-4280-b069-1322fba2326a	24de9ee2-a519-44f8-8ff9-488972e96f54	Mecánica	Coincidencia	Siempre hay UN solo símbolo igual entre cualquier par de cartas.	\N	[]	1	0	2025-12-15 01:37:41.573367	2025-12-15 01:37:41.573367
4e7b4704-83b8-4796-8bae-347f008f971d	24de9ee2-a519-44f8-8ff9-488972e96f54	Modo	Torre Infernal	Roba cartas del mazo central si encuentras tu coincidencia. Gana quien tenga más.	\N	[]	1	0	2025-12-15 01:37:41.573367	2025-12-15 01:37:41.573367
b4cf68cf-b60d-4a6f-99f8-caa027076c75	24de9ee2-a519-44f8-8ff9-488972e96f54	Modo	El Foso	Descarta tus cartas al centro coincidiendo con la carta superior.	\N	[]	1	0	2025-12-15 01:37:41.573367	2025-12-15 01:37:41.573367
dfe5af7c-1814-4dcd-bc44-984c22970be4	24de9ee2-a519-44f8-8ff9-488972e96f54	Modo	Patata Caliente	Pasa tu carta al vecino si coincide con la suya. Gana quien no tenga cartas.	\N	[]	1	0	2025-12-15 01:37:41.573367	2025-12-15 01:37:41.573367
0fd6ee65-2aa4-4a2c-8201-4265f34b9066	6c59f4bc-d273-413a-bd82-a4413f9dfe12	Acción	Excusa	Juega una carta de excusa para inventar una historia y salvar tu pellejo.	\N	[]	1	0	2025-12-15 01:37:41.597072	2025-12-15 01:37:41.597072
e083318a-f199-4ecd-b9f4-ee13f8ed43c5	6c59f4bc-d273-413a-bd82-a4413f9dfe12	Acción	Culpar	Usa cartas de acción para pasar el turno (y la culpa) a otro jugador.	\N	[]	1	0	2025-12-15 01:37:41.597072	2025-12-15 01:37:41.597072
2e17929a-ff59-4365-bede-b2db19d60ad1	6c59f4bc-d273-413a-bd82-a4413f9dfe12	Castigo	Mirada Fulminante	Si el Señor Oscuro no cree tu excusa o te quedas sin cartas, recibes una Mirada.	\N	[]	1	0	2025-12-15 01:37:41.597072	2025-12-15 01:37:41.597072
5baf9162-b219-486d-8220-a0a230f006d6	6c59f4bc-d273-413a-bd82-a4413f9dfe12	Final	Ruego	Con 3 Miradas estás muerto. Puedes suplicar por tu vida (pero morirás igual).	\N	[]	1	0	2025-12-15 01:37:41.597072	2025-12-15 01:37:41.597072
57d65a19-1eb5-4800-a827-b7fa626429e1	e8d6b4af-fdbb-46e4-a683-65bcf3567935	Turno	Revelar	Todos voltean una carta a la vez hacia afuera prestando atención.	\N	[]	1	0	2025-12-15 01:37:41.610222	2025-12-15 01:37:41.610222
c7b54a83-2f41-4509-ba83-86ff9e452300	e8d6b4af-fdbb-46e4-a683-65bcf3567935	Evento	Duelo	Si dos cartas tienen el mismo símbolo (el color no importa), duelo por el tótem.	\N	[]	1	0	2025-12-15 01:37:41.610222	2025-12-15 01:37:41.610222
bb02f30c-275f-46f2-a2e7-0c3236e7f86c	e8d6b4af-fdbb-46e4-a683-65bcf3567935	Castigo	Error	Si agarras el tótem cuando no toca o se cae, te llevas todas las cartas descartadas.	\N	[]	1	0	2025-12-15 01:37:41.610222	2025-12-15 01:37:41.610222
36646718-fccb-4ec9-a168-3f3bebdedfdb	e8d6b4af-fdbb-46e4-a683-65bcf3567935	Especial	Flechas	Flechas hacia dentro: todos a por el tótem. Flechas colores: duelo por colores.	\N	[]	1	0	2025-12-15 01:37:41.610222	2025-12-15 01:37:41.610222
aac54ed8-3f57-4caa-b913-d453c8658607	49c0d7c3-132f-49df-a1e7-d2fc8e2ecfb6	Turno	Robar	Terminas tu turno robando una carta. Si es un Exploding Kitten, mueres.	\N	[]	1	0	2025-12-15 01:37:41.622736	2025-12-15 01:37:41.622736
b1381eb3-6901-4215-ab1d-a7e85e858776	49c0d7c3-132f-49df-a1e7-d2fc8e2ecfb6	Defensa	Desactivar	Usa punteros láser o bocatas de hierba gatera para evitar explotar.	\N	[]	1	0	2025-12-15 01:37:41.622736	2025-12-15 01:37:41.622736
0623409e-f5c5-4793-96e8-723b1de6ede6	49c0d7c3-132f-49df-a1e7-d2fc8e2ecfb6	Acción	Ataque	Obliga al siguiente jugador a jugar dos turnos seguidos.	\N	[]	1	0	2025-12-15 01:37:41.622736	2025-12-15 01:37:41.622736
6604dc6f-95eb-4818-9336-555209aecad6	49c0d7c3-132f-49df-a1e7-d2fc8e2ecfb6	Acción	Predicción	Mira las siguientes 3 cartas del mazo para ver si viene un gato.	\N	[]	1	0	2025-12-15 01:37:41.622736	2025-12-15 01:37:41.622736
a2d70716-ad9d-4ea7-a285-825aa721be9a	433c0315-af62-44b3-abad-77917c631c5f	Restricción	Silencio	Prohibido hablar, hacer gestos o señas secretas sobre tus cartas.	\N	[]	1	0	2025-12-15 01:37:41.634723	2025-12-15 01:37:41.634723
090e6ad0-ccd1-4d90-9b1f-d724c46fd2a6	433c0315-af62-44b3-abad-77917c631c5f	Acción	Jugar	Cualquiera puede jugar su carta más baja cuando CREA que es el momento.	\N	[]	1	0	2025-12-15 01:37:41.634723	2025-12-15 01:37:41.634723
84113738-5934-43e7-bf87-bb779d1e897c	433c0315-af62-44b3-abad-77917c631c5f	Castigo	Fallo	Si alguien juega una carta menor a la tuya, pierden una vida.	\N	[]	1	0	2025-12-15 01:37:41.634723	2025-12-15 01:37:41.634723
d4c5839f-4c2f-45fe-b8f2-490eb2ff2986	433c0315-af62-44b3-abad-77917c631c5f	Ayuda	Ninja	Gasta una estrella ninja para que todos descarten su carta más baja.	\N	[]	1	0	2025-12-15 01:37:41.634723	2025-12-15 01:37:41.634723
16f19781-5739-4c61-9d10-09e1164b8b94	79982171-cae2-49e9-99a4-c01640b03329	Mecánica	Mano	Solo tienes una carta en mano. Roba una, juega una.	\N	[]	1	0	2025-12-15 01:37:41.649129	2025-12-15 01:37:41.649129
15215ca7-37ae-4c05-92e0-eab96e9e36ec	79982171-cae2-49e9-99a4-c01640b03329	Efecto	Guardia	Nombra un número (no guardia) y un jugador. Si tiene esa carta, queda eliminado.	\N	[]	1	0	2025-12-15 01:37:41.649129	2025-12-15 01:37:41.649129
03afe63e-114a-4e16-a84c-3526ec12d895	79982171-cae2-49e9-99a4-c01640b03329	Restricción	Princesa	Si descartas a la Princesa (valor 8), quedas eliminado.	\N	[]	1	0	2025-12-15 01:37:41.649129	2025-12-15 01:37:41.649129
1a175071-3300-4aac-a466-7feb588fd449	79982171-cae2-49e9-99a4-c01640b03329	Efecto	Barón	Compara cartas con otro jugador. El número más bajo queda eliminado.	\N	[]	1	0	2025-12-15 01:37:41.649129	2025-12-15 01:37:41.649129
b65ced51-1b23-413a-b583-f0bd6eb3fd09	eb7cf32f-44eb-4bdc-8e1a-5b7fceb8ec29	Recurso	Influencia	Tus 2 cartas boca abajo son tus vidas. Si pierdes un desafío, volteas una.	\N	[]	1	0	2025-12-15 01:37:41.665243	2025-12-15 01:37:41.665243
a537c4c1-3091-4474-9ae1-f909d0eed55f	eb7cf32f-44eb-4bdc-8e1a-5b7fceb8ec29	Turno	Acción	Toma monedas o usa poderes de personajes (aunque no los tengas).	\N	[]	1	0	2025-12-15 01:37:41.665243	2025-12-15 01:37:41.665243
19629c72-cd7b-4ba5-8830-2feefe8413bb	eb7cf32f-44eb-4bdc-8e1a-5b7fceb8ec29	Mecánica	Desafío	Si crees que alguien miente sobre su personaje, desafíalo. El perdedor pierde una carta.	\N	[]	1	0	2025-12-15 01:37:41.665243	2025-12-15 01:37:41.665243
74bad420-1b6b-46fc-84ab-e8d477b88dcd	eb7cf32f-44eb-4bdc-8e1a-5b7fceb8ec29	Acción	Golpe de Estado	Paga 7 monedas para eliminar irrevocablemente la influencia de un rival.	\N	[]	1	0	2025-12-15 01:37:41.665243	2025-12-15 01:37:41.665243
5a059003-8cde-4cb6-a103-8de04bf24665	0799d3d8-e505-4b3f-9679-51546f941330	Mecánica	Draft	Elige una carta, pásale el resto al vecino. Repite hasta que no queden.	\N	[]	1	0	2025-12-15 01:37:41.678549	2025-12-15 01:37:41.678549
7719dd17-3e18-48a8-821d-068b6804f4a2	0799d3d8-e505-4b3f-9679-51546f941330	Puntuación	Maki	Quien tenga más rollitos de Maki al final de ronda gana puntos extra.	\N	[]	1	0	2025-12-15 01:37:41.678549	2025-12-15 01:37:41.678549
6ddfcd0d-03ef-4bc4-90a6-faac04c1592c	0799d3d8-e505-4b3f-9679-51546f941330	Set	Sashimi	Necesitas 3 cartas de Sashimi para ganar 10 puntos. 1 o 2 no valen nada.	\N	[]	1	0	2025-12-15 01:37:41.678549	2025-12-15 01:37:41.678549
e2f65712-9bee-4365-9670-5366ed1a163b	0799d3d8-e505-4b3f-9679-51546f941330	Especial	Postre	El pudin se guarda hasta el final de la partida (3 rondas).	\N	[]	1	0	2025-12-15 01:37:41.678549	2025-12-15 01:37:41.678549
cae53dc5-ca41-4837-9c00-38466fb72f6f	9485cd2d-3c39-41b2-bc9a-3959f0e8efc7	Inicio	Roles	Solo el Sheriff se revela. Los demás (Alguacil, Forajido, Renegado) son secretos.	\N	[]	1	0	2025-12-15 01:37:41.690134	2025-12-15 01:37:41.690134
3d94ecd0-571a-47e8-9813-43a9620aa779	9485cd2d-3c39-41b2-bc9a-3959f0e8efc7	Acción	Bang!	Usa cartas Bang! para disparar a jugadores a tu alcance (distancia).	\N	[]	1	0	2025-12-15 01:37:41.690134	2025-12-15 01:37:41.690134
659212ff-c770-481b-a3e2-69d23c21f6d3	9485cd2d-3c39-41b2-bc9a-3959f0e8efc7	Defensa	Esquivar	Usa cartas 'Fallaste' para evitar perder vidas.	\N	[]	1	0	2025-12-15 01:37:41.690134	2025-12-15 01:37:41.690134
8a025eab-9e4d-45ff-9451-dd12e3746c51	9485cd2d-3c39-41b2-bc9a-3959f0e8efc7	Final	Muerte	Si pierdes todas tus vidas, revelas tu rol y sales del juego.	\N	[]	1	0	2025-12-15 01:37:41.690134	2025-12-15 01:37:41.690134
c49b8a26-976e-4ff0-9459-d0dc2ad14cd7	3c273b92-2f7f-46e8-b120-fa076974d0bc	Restricción	Ceguera	Sujeta tus cartas al revés. No puedes mirarlas.	\N	[]	1	0	2025-12-15 01:37:41.70255	2025-12-15 01:37:41.70255
dd4239c4-07c4-4396-baeb-f085cb218d25	3c273b92-2f7f-46e8-b120-fa076974d0bc	Acción	Pista	Gasta una ficha azul para decir a otro qué cartas tiene de un color O número.	\N	[]	1	0	2025-12-15 01:37:41.70255	2025-12-15 01:37:41.70255
ca3194d0-b282-49e8-9613-b2cd597261c1	3c273b92-2f7f-46e8-b120-fa076974d0bc	Acción	Jugar	Juega una carta a las pilas centrales. Si falla (orden incorrecto), explota una mecha.	\N	[]	1	0	2025-12-15 01:37:41.70255	2025-12-15 01:37:41.70255
46f30c13-c6c1-46a8-a539-005d57a9b23b	3c273b92-2f7f-46e8-b120-fa076974d0bc	Acción	Descarte	Descarta una carta para recuperar una ficha de pista azul.	\N	[]	1	0	2025-12-15 01:37:41.70255	2025-12-15 01:37:41.70255
02bfec44-8b26-4540-9cdd-fd11e01a3623	c0ab63f3-9a22-4a83-87ee-3b917c410e1d	Turno	Generación	Cada ronda produce recursos según tu nivel de terraformación y producción.	\N	[]	1	0	2025-12-15 02:13:33.691277	2025-12-15 02:13:33.691277
87376f88-55c7-40b3-86cc-8ed0f7c9ce05	c0ab63f3-9a22-4a83-87ee-3b917c410e1d	Acción	Proyectos	Compra y juega cartas de proyecto para obtener ventajas o aumentar parámetros globales.	\N	[]	1	0	2025-12-15 02:13:33.691277	2025-12-15 02:13:33.691277
5ba31603-4ed6-4508-af0e-ff19f8f4e1ce	c0ab63f3-9a22-4a83-87ee-3b917c410e1d	Puntuación	Hitos	Reclama hitos y recompensas por lograr objetivos específicos antes que otros.	\N	[]	1	0	2025-12-15 02:13:33.691277	2025-12-15 02:13:33.691277
b2f93548-67f8-4dd6-a9b2-1722647d7b22	c0ab63f3-9a22-4a83-87ee-3b917c410e1d	Condición	Final	El juego termina cuando los 3 parámetros globales (Oxígeno, Temperatura, Océanos) están al máximo.	\N	[]	1	0	2025-12-15 02:13:33.691277	2025-12-15 02:13:33.691277
3896e0b0-afae-4a3d-97d2-a021653d0434	46e2ecdb-ec8a-4ff1-a140-ef583e8db87a	Mecánica	Tablero	Elige una acción de tu tablero de jugador (mover, producir, etc.) y ejecútala.	\N	[]	1	0	2025-12-15 02:13:33.732479	2025-12-15 02:13:33.732479
3ce94d4f-51e3-40f4-8d5a-7aa43e904775	46e2ecdb-ec8a-4ff1-a140-ef583e8db87a	Economía	Recursos	Los trabajadores producen recursos (madera, comida, metal, petróleo) en el mapa.	\N	[]	1	0	2025-12-15 02:13:33.732479	2025-12-15 02:13:33.732479
4001d7d9-234b-4a42-ae51-24d173e3dfa4	46e2ecdb-ec8a-4ff1-a140-ef583e8db87a	Interacción	Combate	Usa cartas de combate y poder militar para expulsar a oponentes de territorios.	\N	[]	1	0	2025-12-15 02:13:33.732479	2025-12-15 02:13:33.732479
7b092402-3e18-41d4-a9d4-d4c2c7318b53	46e2ecdb-ec8a-4ff1-a140-ef583e8db87a	Objetivo	Estrellas	Coloca tus 6 estrellas completando logros para detonar el final del juego.	\N	[]	1	0	2025-12-15 02:13:33.732479	2025-12-15 02:13:33.732479
9f7e1048-fbe6-4265-8879-b32873a12da0	6018ad32-ef62-434d-91af-d5b99bd57586	Regla	Asimetría	Cada facción tiene reglas de movimiento, combate y puntuación completamente diferentes.	\N	[]	1	0	2025-12-15 02:13:33.755676	2025-12-15 02:13:33.755676
5d9d683d-bfaa-4197-893b-5e664af8c67c	6018ad32-ef62-434d-91af-d5b99bd57586	Victoria	Dominio	Gana llegando a 30 puntos o jugando una carta de Dominio si controlas los claros requeridos.	\N	[]	1	0	2025-12-15 02:13:33.755676	2025-12-15 02:13:33.755676
380d1161-9c29-4993-8025-74a41b5bdc0f	6018ad32-ef62-434d-91af-d5b99bd57586	Uso	Cartas	Las cartas sirven para fabricar objetos, realizar acciones especiales o pagar costes.	\N	[]	1	0	2025-12-15 02:13:33.755676	2025-12-15 02:13:33.755676
c3a85749-5a39-4a47-9e83-a611523a8d63	6018ad32-ef62-434d-91af-d5b99bd57586	Mecánica	Combate	Lanza dos dados: el atacante toma el mayor, el defensor el menor. Causa bajas.	\N	[]	1	0	2025-12-15 02:13:33.755676	2025-12-15 02:13:33.755676
ea29ea73-61ee-4dba-a984-ceab9a754af8	773f8225-99d8-42ee-b182-eb55d547fff6	Acción	Colocación	Envía trabajadores a recolectar recursos (bayas, madera, resina, guijarros).	\N	[]	1	0	2025-12-15 02:13:33.767091	2025-12-15 02:13:33.767091
4e7d7bb1-e920-4933-854c-f1e47ae13288	773f8225-99d8-42ee-b182-eb55d547fff6	Acción	Jugar Carta	Paga recursos para añadir edificios o criaturas a tu ciudad (máximo 15 cartas).	\N	[]	1	0	2025-12-15 02:13:33.767091	2025-12-15 02:13:33.767091
ca3f5ccb-5620-44e5-a16b-e410822bc081	773f8225-99d8-42ee-b182-eb55d547fff6	Ronda	Estaciones	Recupera trabajadores al cambiar de estación (primavera, verano, otoño).	\N	[]	1	0	2025-12-15 02:13:33.767091	2025-12-15 02:13:33.767091
38ee40b7-1477-4821-918f-422bd76f0807	773f8225-99d8-42ee-b182-eb55d547fff6	Puntuación	Eventos	Cumple requisitos específicos para reclamar eventos especiales y ganar puntos.	\N	[]	1	0	2025-12-15 02:13:33.767091	2025-12-15 02:13:33.767091
96671f5d-1de0-4cff-b0fa-0902e9686f1c	003836e4-ddf0-4c14-9a8d-5471ab191822	Objetivo	Misión	Cada jugador debe ganar ciertas cartas específicas según la misión actual.	\N	[]	1	0	2025-12-15 02:13:33.779499	2025-12-15 02:13:33.779499
758e1f5c-c69d-43de-89e9-6ba0d370e006	003836e4-ddf0-4c14-9a8d-5471ab191822	Restricción	Comunicación	Silencio total. Solo puedes dar una pista por misión usando tu ficha de radio.	\N	[]	1	0	2025-12-15 02:13:33.779499	2025-12-15 02:13:33.779499
28f2fd33-330b-405d-ba39-f8afbbc18b75	003836e4-ddf0-4c14-9a8d-5471ab191822	Mecánica	Bazas	Sigue el palo del líder. El triunfo (cohetes) gana a cualquier palo.	\N	[]	1	0	2025-12-15 02:13:33.779499	2025-12-15 02:13:33.779499
c02b7f62-92c3-4b55-86a1-1556b81820d8	003836e4-ddf0-4c14-9a8d-5471ab191822	Derrota	Fallo	Si alguien gana una carta que no debía, la misión falla inmediatamente.	\N	[]	1	0	2025-12-15 02:13:33.779499	2025-12-15 02:13:33.779499
3f065414-0c4e-426c-86ab-28f633508111	3a0368b3-aa33-4650-8ab4-241b3da6ed2c	Mecánica	Código	Recibes un código (ej. 1-4-2) y debes dar pistas para tus palabras clave 1, 4 y 2.	\N	[]	1	0	2025-12-15 02:13:33.844297	2025-12-15 02:13:33.844297
b5e9391b-d3a5-4e0e-ae44-d35c4c1d52f1	3a0368b3-aa33-4650-8ab4-241b3da6ed2c	Acción	Interceptar	El equipo rival escucha tus pistas e intenta adivinar tu código numérico.	\N	[]	1	0	2025-12-15 02:13:33.844297	2025-12-15 02:13:33.844297
f20d100c-89d8-4ed9-89a1-c7a9da87b506	3a0368b3-aa33-4650-8ab4-241b3da6ed2c	Victoria	Ficha Blanca	Gana 2 fichas de intercepción adivinando el código rival.	\N	[]	1	0	2025-12-15 02:13:33.844297	2025-12-15 02:13:33.844297
9b474793-9c53-4a93-8dc8-eda509e37a32	3a0368b3-aa33-4650-8ab4-241b3da6ed2c	Derrota	Ficha Negra	Si tu propio equipo no adivina tu código, recibes una ficha de fracaso.	\N	[]	1	0	2025-12-15 02:13:33.844297	2025-12-15 02:13:33.844297
281fb380-b76a-4c7a-a142-8c0c11621be4	6580f50c-2937-4f3b-9474-99a77aff7fb5	Turno	Colocar	Pon una carta (flor o calavera) boca abajo en tu pila.	\N	[]	1	0	2025-12-15 02:13:33.885511	2025-12-15 02:13:33.885511
c122cf52-c2bf-4b15-bbd8-98fcce346a76	6580f50c-2937-4f3b-9474-99a77aff7fb5	Apuesta	Desafío	En lugar de colocar, apuesta cuántas cartas puedes voltear sin ver una calavera.	\N	[]	1	0	2025-12-15 02:13:33.885511	2025-12-15 02:13:33.885511
9636a8a0-05c9-445d-b5fa-9d5b58d0e2b8	6580f50c-2937-4f3b-9474-99a77aff7fb5	Acción	Voltear	Si ganas la apuesta, voltea cartas (empezando por las tuyas).	\N	[]	1	0	2025-12-15 02:13:33.885511	2025-12-15 02:13:33.885511
6897c63d-776d-4d62-a31b-62eb0269e664	6580f50c-2937-4f3b-9474-99a77aff7fb5	Castigo	Calavera	Si revelas una calavera, pierdes una de tus cartas al azar.	\N	[]	1	0	2025-12-15 02:13:33.885511	2025-12-15 02:13:33.885511
09a86bbe-13cd-4d46-a63d-065c1a4e430a	dbf41a08-d180-430b-9fe6-30a285fd8c21	Oculto	Roles	Los fascistas se conocen entre sí (menos Hitler en juegos grandes). Los liberales no saben nada.	\N	[]	1	0	2025-12-15 02:13:33.897771	2025-12-15 02:13:33.897771
88668b6b-8293-4d5e-9025-86297a92e734	dbf41a08-d180-430b-9fe6-30a285fd8c21	Fase	Elección	El Presidente nomina un Canciller. Todos votan Ja! o Nein!	\N	[]	1	0	2025-12-15 02:13:33.897771	2025-12-15 02:13:33.897771
4c41b24d-6298-4aa0-988f-2a9bab76b6ba	dbf41a08-d180-430b-9fe6-30a285fd8c21	Acción	Legislación	Presidente y Canciller aprueban una ley (Liberal o Fascista) del mazo.	\N	[]	1	0	2025-12-15 02:13:33.897771	2025-12-15 02:13:33.897771
a0d541dd-b668-4116-9fe1-bb92d29352c3	dbf41a08-d180-430b-9fe6-30a285fd8c21	Efecto	Poderes	A medida que avanza el fascismo, el Presidente gana poderes (investigar, ejecutar).	\N	[]	1	0	2025-12-15 02:13:33.897771	2025-12-15 02:13:33.897771
f94eac65-5bfd-4007-97f9-cfe305ea6c99	51004bb3-e8f2-45ff-9537-88a3cbbf52ec	Fase	Draft	Elige cartas de regalos de los dioses (mejoras, combates, misiones).	\N	[]	1	0	2025-12-15 02:13:33.909677	2025-12-15 02:13:33.909677
ec12ff55-d43b-4ad8-8a8d-c7ddc5a392e6	51004bb3-e8f2-45ff-9537-88a3cbbf52ec	Acción	Invasión	Coloca figuras en el tablero pagando furia.	\N	[]	1	0	2025-12-15 02:13:33.909677	2025-12-15 02:13:33.909677
21088dc5-c3be-4cda-8910-56ebaffb32fb	51004bb3-e8f2-45ff-9537-88a3cbbf52ec	Combate	Saqueo	Inicia saqueos para mejorar estadísticas. Los demás pueden unirse a la pelea.	\N	[]	1	0	2025-12-15 02:13:33.909677	2025-12-15 02:13:33.909677
1101c941-0b35-4951-9055-16772f1f5612	51004bb3-e8f2-45ff-9537-88a3cbbf52ec	Muerte	Ragnarök	Una provincia es destruida cada ronda. Las figuras que mueren ahí van al Valhalla con gloria.	\N	[]	1	0	2025-12-15 02:13:33.909677	2025-12-15 02:13:33.909677
217425d8-fd34-4865-b3d6-49d3244efc47	9acd1b11-cbdb-49ce-96b8-8c4c13b39ed3	Dado	Clima	Lanza el dado del clima para obtener bonificaciones (sol, lluvia, viento...).	\N	[]	1	0	2025-12-15 02:13:33.920501	2025-12-15 02:13:33.920501
55325338-f18a-4ce6-8563-3798e8133168	9acd1b11-cbdb-49ce-96b8-8c4c13b39ed3	Acción	Cultivar	El jardinero hace crecer bambú en la parcela donde está y adyacentes.	\N	[]	1	0	2025-12-15 02:13:33.920501	2025-12-15 02:13:33.920501
f0d998b8-80e5-409f-8cbf-10e16682cfd2	9acd1b11-cbdb-49ce-96b8-8c4c13b39ed3	Acción	Comer	El panda se come el bambú donde está y te da los trozos.	\N	[]	1	0	2025-12-15 02:13:33.920501	2025-12-15 02:13:33.920501
992152e9-1e55-416b-b97d-f801d57dee47	9acd1b11-cbdb-49ce-96b8-8c4c13b39ed3	Puntuación	Objetivos	Completa cartas de objetivo (parcelas, bambú comido, altura de bambú).	\N	[]	1	0	2025-12-15 02:13:33.920501	2025-12-15 02:13:33.920501
\.


--
-- Data for Name: game_sessions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.game_sessions (id, game_id, table_id, cafe_location, players, facilitator_id, start_time, end_time, rating, feedback, table_number, facilitator_notes, is_completed, created_at) FROM stdin;
\.


--
-- Data for Name: games; Type: TABLE DATA; Schema: public; Owner: ludisist_user
--

COPY public.games (id, name, slug, description, bgg_id, min_players, max_players, min_age, playing_time, complexity_rating, image_url, game_metadata, is_active, created_at, updated_at) FROM stdin;
dfdf6600-a4a1-4e07-a829-7c5f8d4f8471	Splendor	splendor	Eres un rico comerciante del renacimiento. Adquiere minas, barcos y caravanas para ganar prestigio.	\N	2	4	\N	30	1.8	/assets/splendor.png	{}	t	2025-12-15 00:35:15.925021	2025-12-15 00:42:19.171985
e2103c0a-1676-459b-9d64-8b4d0f3e8439	Ticket to Ride	ticket-to-ride	Una aventura en tren a través de Norteamérica. Los jugadores acumulan cartas de vagones para cubrir rutas ferroviarias entre ciudades.	\N	2	5	\N	60	1.8	/assets/ticket_to_ride.png	{}	t	2025-12-15 00:35:15.573052	2025-12-15 00:42:19.171985
fa478982-b152-40f6-b6c7-ce79deed42d6	Codenames	codenames	Juego de palabras por equipos. Los espías maestros dan pistas de una palabra para que su equipo adivine sus agentes.	\N	4	8	\N	15	1.3	/assets/codenames.png	{}	t	2025-12-15 00:35:15.863222	2025-12-15 00:42:19.171985
18f11902-516a-494b-a0b5-b5d174d8c5f8	Uno	uno	Juego de cartas rápido y divertido. El objetivo es ser el primero en quedarse sin cartas.	\N	2	10	\N	20	1	/assets/game_uno_art_1765570714379.png	{"complexity_label": "Baja"}	t	2025-12-12 16:30:01.203246	2025-12-15 00:53:21.868853
901987de-e7d3-441f-9f16-091064df2c2d	Catan	catan	Juego de estrategia donte los jugadores recolectan recursos y los usan para construir carreteras, asentamientos y ciudades.	\N	3	4	\N	60	2.5	/assets/game_catan_art_1765570289538.png	{"complexity_label": "Media"}	t	2025-12-12 16:30:01.130939	2025-12-15 00:53:21.868853
acac7552-7e5b-453c-b776-18e20f6ff271	Risk	risk	Juego de tablero de estrategia, diplomacia y conflicto. El objetivo es conquistar el mundo ocupando cada territorio.	\N	2	6	\N	120	2.5	/assets/game_risk_art_1765570307155.png	{"complexity_label": "Media"}	t	2025-12-12 16:30:01.16835	2025-12-15 00:53:21.868853
8640288e-7784-488e-8ddc-8cf208cfe687	cats	cats	juego para gatos.	\N	2	10	\N	60	1	data:image/jpeg;base64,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	{}	t	2025-12-14 23:42:14.761409	2025-12-15 00:24:43.994606
3689c6d3-bbd3-43ee-bc0e-b2a881d3951c	7 Wonders	7-wonders	Lidera una de las 7 grandes ciudades del mundo antiguo. Desarrolla tu civilización militar, científica y culturalmente.	\N	3	7	\N	30	2.3	/assets/7_wonders.png	{}	t	2025-12-15 00:35:15.769559	2025-12-15 00:42:19.171985
4c9234c8-4262-4b29-9c00-d698eee8e8b3	Pandemic	pandemic	Juego cooperativo donde los jugadores son especialistas tratando de detener 4 plagas mortales antes de que acaben con la humanidad.	\N	2	4	\N	45	2.4	/assets/pandemic.png	{}	t	2025-12-15 00:35:15.708926	2025-12-15 00:42:19.171985
6f722bf0-4ccf-42c8-aff7-ceba946be46a	Dominion	dominion	El padre de los juegos de construcción de mazos. Empiezas con poco dinero y tierras, y compras cartas para mejorar tu reino.	\N	2	4	\N	30	2.1	/assets/dominion.png	{}	t	2025-12-15 00:35:15.850347	2025-12-15 00:42:19.171985
781fa282-8882-4690-9d8e-bd3f22829182	King of Tokyo	king-of-tokyo	Monstruos gigantes se pegan en Tokio. Lanza dados, compra poderes y sé el último en pie o el primero en 20 estrellas.	\N	2	6	\N	30	1.5	/assets/king_of_tokyo.png	{}	t	2025-12-15 00:35:15.978986	2025-12-15 00:42:19.171985
99fc9c7b-0eb8-4c48-98d1-25246d579d14	Dixit	dixit	Juego de narración con cartas ilustradas oníricas. Da una pista sutil para que algunos (pero no todos) adivinen tu carta.	\N	3	6	\N	30	1.2	/assets/dixit.png	{}	t	2025-12-15 00:35:15.966083	2025-12-15 00:42:19.171985
a42198ff-ca4c-4392-8fb8-9d6301fb2757	Carcassonne	carcassonne	Juego de colocación de losetas donde construyes ciudades, caminos y monasterios en la campiña francesa medieval.	\N	2	5	\N	35	1.9	/assets/carcassonne.png	{}	t	2025-12-15 00:35:15.746168	2025-12-15 00:42:19.171985
af296310-6b16-40e2-9085-3ad811eb813b	Azul	azul	Eres un artista decorando el Palacio Real de Évora. Selecciona azulejos de colores y completa patrones.	\N	2	4	\N	45	1.8	/assets/azul.png	{}	t	2025-12-15 00:35:15.886286	2025-12-15 00:42:19.171985
ce68ec8a-44c5-48a3-a8ba-83eba9892f1c	Clue	clue	Juego de misterio y deducción. Debes descubrir quién cometió el asesinato, con qué arma y en qué habitación.	\N	3	6	\N	45	1	/assets/game_clue_art_1765570698978.png	{"complexity_label": "Baja"}	t	2025-12-12 16:30:01.191763	2025-12-15 00:53:21.868853
f92c509b-4f76-4e24-b746-957943c2455f	Monopoly	monopoly	Juego clásico de bienes raíces. Compra, vende e intercambia propiedades y lleva a tus oponentes a la bancarrota.	\N	2	8	\N	90	1	/assets/game_monopoly_art_1765570685368.png	{"complexity_label": "Baja"}	t	2025-12-12 16:30:01.180689	2025-12-15 00:53:21.868853
0799d3d8-e505-4b3f-9679-51546f941330	Sushi Go!	sushi-go!	Juego rápido de cartas (draft). Pásate cartas de sushi para crear el menú más delicioso y puntuar.	\N	2	5	\N	15	1.1	/assets/sushi_go.png	{}	t	2025-12-15 01:37:41.673233	2025-12-15 01:42:42.517444
24de9ee2-a519-44f8-8ff9-488972e96f54	Dobble	dobble	Juego de agudeza visual y velocidad. Encuentra el único símbolo idéntico entre dos cartas antes que tus oponentes.	\N	2	8	\N	15	1	/assets/dobble.png	{}	t	2025-12-15 01:37:41.548815	2025-12-15 01:42:42.517444
3c273b92-2f7f-46e8-b120-fa076974d0bc	Hanabi	hanabi	Cooperativo donde todos ven tus cartas menos tú. Intenten lanzar los fuegos artificiales en orden correcto.	\N	2	5	\N	25	1.7	/assets/hanabi.png	{}	t	2025-12-15 01:37:41.697778	2025-12-15 01:42:42.517444
433c0315-af62-44b3-abad-77917c631c5f	The Mind	the-mind	Juego cooperativo de telepatía limitada. Deben jugar cartas del 1 al 100 en orden ascendente sin hablar ni hacerse señas.	\N	2	4	\N	20	1.1	/assets/the_mind.png	{}	t	2025-12-15 01:37:41.629578	2025-12-15 01:42:42.517444
49c0d7c3-132f-49df-a1e7-d2fc8e2ecfb6	Exploding Kittens	exploding-kittens	Una versión gatuna de la ruleta rusa. Roba cartas hasta que te salga un gato explosivo y pierdas, a menos que lo desactives.	\N	2	5	\N	15	1.1	/assets/exploding_kittens.png	{}	t	2025-12-15 01:37:41.617951	2025-12-15 01:42:42.517444
6c59f4bc-d273-413a-bd82-a4413f9dfe12	Sí, Señor Oscuro	sí,-señor-oscuro	Juego de improvisación y excusas. Los esbirros deben justificar ante los demás por qué falló la misión del Señor Oscuro, culpando a otros.	\N	4	6	\N	30	1.2	/assets/aye_dark_overlord.png	{}	t	2025-12-15 01:37:41.590121	2025-12-15 01:44:35.811686
e8d6b4af-fdbb-46e4-a683-65bcf3567935	Jungle Speed	jungle-speed	Juego de reflejos y observación. Deshazte de tus cartas agarrando el tótem cuando veas dos símbolos iguales.	\N	2	10	\N	15	1.2	/assets/jungle_speed.png	{}	t	2025-12-15 01:37:41.604755	2025-12-15 01:44:35.811686
79982171-cae2-49e9-99a4-c01640b03329	Love Letter	love-letter	Juego de riesgo y deducción. Intenta entregar tu carta de amor a la princesa eliminando a los rivales.	\N	2	4	\N	20	1.2	/assets/love_letter.png	{}	t	2025-12-15 01:37:41.642367	2025-12-15 01:42:42.517444
9485cd2d-3c39-41b2-bc9a-3959f0e8efc7	Bang!	bang!	Spaghetti Western de roles ocultos. El Sheriff debe sobrevivir, los Forajidos matarlo y el Renegado ser el último en pie.	\N	4	7	\N	30	1.6	/assets/bang.png	{}	t	2025-12-15 01:37:41.685055	2025-12-15 01:42:42.517444
eb7cf32f-44eb-4bdc-8e1a-5b7fceb8ec29	Coup	coup	Juego de identidades ocultas y faroles. Elimina la influencia de los demás siendo el último con cartas en mano.	\N	2	6	\N	15	1.4	/assets/coup.png	{}	t	2025-12-15 01:37:41.656505	2025-12-15 01:42:42.517444
003836e4-ddf0-4c14-9a8d-5471ab191822	The Crew	the-crew	Juego cooperativo de bazas en el espacio. Cumple misiones específicas ganando las cartas correctas en el orden correcto.	\N	2	5	\N	20	2	/game-images/game_the_crew_1765793297347.png	{}	t	2025-12-15 02:13:33.774047	2025-12-15 06:14:06.010689
3a0368b3-aa33-4650-8ab4-241b3da6ed2c	Decrypto	decrypto	Juego de comunicación en equipos. Transmite códigos a tus compañeros sin que el equipo rival intercepte tus palabras clave.	\N	3	8	\N	30	1.8	/game-images/game_decrypto_1765793437597.png	{}	t	2025-12-15 02:13:33.811464	2025-12-15 06:14:06.010689
46e2ecdb-ec8a-4ff1-a140-ef583e8db87a	Scythe	scythe	Juego de estrategia en una Europa distópica de 1920 con mechs gigantes. Conquista territorios, recluta reclutas y gestiona recursos.	\N	1	5	\N	115	3.4	/game-images/game_scythe_1765793383679.png	{}	t	2025-12-15 02:13:33.725187	2025-12-15 06:14:06.010689
51004bb3-e8f2-45ff-9537-88a3cbbf52ec	Blood Rage	blood-rage	Vikingos luchando por la gloria antes del Ragnarök. Saquea, lucha y cumple misiones divinas con miniaturas increíbles.	\N	2	4	\N	90	2.9	/game-images/game_blood_rage_1765792321664.png	{}	t	2025-12-15 02:13:33.904983	2025-12-15 06:14:06.010689
6018ad32-ef62-434d-91af-d5b99bd57586	Root	root	Guerra asimétrica en el bosque. Juega como el Marquesado (industrial), el Nido de Águilas (burocracia), la Alianza (guerrilla) o el Vagabundo (aventurero).	\N	2	4	\N	90	3.7	/game-images/game_root_1765793347687.png	{}	t	2025-12-15 02:13:33.746089	2025-12-15 06:14:06.010689
6580f50c-2937-4f3b-9474-99a77aff7fb5	Skull	skull	La quintaesencia del farol. Apuesta cuántas cartas puedes voltear sin encontrar una calavera.	\N	3	6	\N	30	1.1	/game-images/game_skull_1765792379331.png	{}	t	2025-12-15 02:13:33.880569	2025-12-15 06:14:06.010689
773f8225-99d8-42ee-b182-eb55d547fff6	Everdell	everdell	Construye una ciudad de criaturas del bosque bajo el Árbol Eterno. Coloca trabajadores y juega cartas para crear la mejor civilización.	\N	1	4	\N	60	2.8	/game-images/game_everdell_1765793314406.png	{}	t	2025-12-15 02:13:33.762318	2025-12-15 06:14:06.010689
9acd1b11-cbdb-49ce-96b8-8c4c13b39ed3	Takenoko	takenoko	Cuida del jardín del Emperador y alimenta a su oso panda gigante. Cultiva bambú y riega parcelas.	\N	2	4	\N	45	1.9	/game-images/game_takenoko_1765792293972.png	{}	t	2025-12-15 02:13:33.915758	2025-12-15 06:14:06.010689
c0ab63f3-9a22-4a83-87ee-3b917c410e1d	Terraforming Mars	terraforming-mars	Compite como una corporación para transformar Marte en un planeta habitable. Gestiona recursos, juega proyectos y eleva la temperatura, oxígeno y océanos.	\N	1	5	\N	120	3.2	/game-images/game_terraforming_mars_1765793420689.png	{}	t	2025-12-15 02:13:33.625197	2025-12-15 06:14:06.010689
dbf41a08-d180-430b-9fe6-30a285fd8c21	Secret Hitler	secret-hitler	Deducción social y política. Los liberales deben aprobar leyes sensatas o encontrar a Hitler. Los fascistas deben sembrar el caos.	\N	5	10	\N	45	1.7	/game-images/game_secret_hitler_1765792346217.png	{}	t	2025-12-15 02:13:33.892273	2025-12-15 06:14:06.010689
\.


--
-- Data for Name: tables; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tables (id, table_number, capacity, is_available, current_session_id, reserved_until, location, amenities, created_at) FROM stdin;
\.


--
-- Data for Name: user_game_session; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_game_session (user_id, session_id) FROM stdin;
\.


--
-- Data for Name: user_recommendations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_recommendations (id, user_id, game_id, recommendation_type, score, reason, generated_at, was_accepted) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, username, email, password, role, experience_level, preferences, stats, is_active, created_at, last_active) FROM stdin;
b2cc40e4-d6e7-407f-aac9-e2fd483d1731	alex	alex@mail.com	$2b$12$x2gBRcxApfO4jCoLVxVhh.yzFNNZIAPcoQ3P1q.eOu.jC.i4WSLYW	admin	beginner	{}	{}	t	2025-12-12 14:19:11.940594	2025-12-12 14:19:11.940594
19b4fb1a-2377-45c2-b0b4-5eb4a4c00540	jorge	jorge@mail.com	$2b$12$.is.JQiZ.nZobL7obQRalOxKHf47jlHXHoaLN7unsnCUg6Y.7VFai	player	beginner	{}	{}	t	2025-12-14 23:48:07.552239	2025-12-14 23:48:07.552239
c05fc492-35c3-46b5-9329-31a2748625bc	admin	admin@mail.com		admin	beginner	{}	{}	t	2025-12-12 12:08:04.870407	2025-12-15 00:20:32.037204
8934440b-d17f-4575-b0da-3f7ba8d9586b	pedro	pedro@mail.com	$2b$12$2WFm5KW81OwUzyZb9/xzsu.EHiYqJh3XA0TCQUPmrDTkOt6KY7Mu2	facilitador	beginner	{}	{}	t	2025-12-15 00:22:26.301627	2025-12-15 00:22:26.301627
05960edb-2c1a-409e-a370-88c42aa29a17	juan	juan@mail.com	$2b$12$xeda3dEmX1axOwHQvZbi/ec0LytJTb.NDT3FFBNn2ft4fm1c.XnYS	player	beginner	{}	{}	f	2025-12-15 04:38:53.432954	2025-12-15 06:49:59.60395
848a7252-5024-469f-b5ae-df98c6d13486	rita	rita@mail.com	$2b$12$p/I9BivKNdBXkTwEFoi7cOQrsP7RWOd6MNDN7mDxMu4yYtQNd9Vei	player	beginner	{}	{}	t	2025-12-15 08:25:59.092453	2025-12-15 08:25:59.092453
\.


--
-- Name: game_categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.game_categories_id_seq', 1, false);


--
-- Name: tables_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tables_id_seq', 1, false);


--
-- Name: ai_interactions ai_interactions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ai_interactions
    ADD CONSTRAINT ai_interactions_pkey PRIMARY KEY (id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: ludisist_user
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: cafe_inventory cafe_inventory_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cafe_inventory
    ADD CONSTRAINT cafe_inventory_pkey PRIMARY KEY (id);


--
-- Name: game_categories game_categories_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.game_categories
    ADD CONSTRAINT game_categories_name_key UNIQUE (name);


--
-- Name: game_categories game_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.game_categories
    ADD CONSTRAINT game_categories_pkey PRIMARY KEY (id);


--
-- Name: game_categories game_categories_slug_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.game_categories
    ADD CONSTRAINT game_categories_slug_key UNIQUE (slug);


--
-- Name: game_category_mapping game_category_mapping_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.game_category_mapping
    ADD CONSTRAINT game_category_mapping_pkey PRIMARY KEY (game_id, category_id);


--
-- Name: game_rules game_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: ludisist_user
--

ALTER TABLE ONLY public.game_rules
    ADD CONSTRAINT game_rules_pkey PRIMARY KEY (id);


--
-- Name: game_sessions game_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.game_sessions
    ADD CONSTRAINT game_sessions_pkey PRIMARY KEY (id);


--
-- Name: games games_bgg_id_key; Type: CONSTRAINT; Schema: public; Owner: ludisist_user
--

ALTER TABLE ONLY public.games
    ADD CONSTRAINT games_bgg_id_key UNIQUE (bgg_id);


--
-- Name: games games_pkey; Type: CONSTRAINT; Schema: public; Owner: ludisist_user
--

ALTER TABLE ONLY public.games
    ADD CONSTRAINT games_pkey PRIMARY KEY (id);


--
-- Name: tables tables_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tables
    ADD CONSTRAINT tables_pkey PRIMARY KEY (id);


--
-- Name: tables tables_table_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tables
    ADD CONSTRAINT tables_table_number_key UNIQUE (table_number);


--
-- Name: user_game_session user_game_session_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_game_session
    ADD CONSTRAINT user_game_session_pkey PRIMARY KEY (user_id, session_id);


--
-- Name: user_recommendations user_recommendations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_recommendations
    ADD CONSTRAINT user_recommendations_pkey PRIMARY KEY (id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: idx_ai_interactions_created_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ai_interactions_created_at ON public.ai_interactions USING btree (created_at);


--
-- Name: idx_ai_interactions_session_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ai_interactions_session_id ON public.ai_interactions USING btree (session_id);


--
-- Name: idx_ai_interactions_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ai_interactions_user_id ON public.ai_interactions USING btree (user_id);


--
-- Name: idx_cafe_inventory_game_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_cafe_inventory_game_id ON public.cafe_inventory USING btree (game_id);


--
-- Name: idx_game_sessions_created_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_game_sessions_created_at ON public.game_sessions USING btree (created_at);


--
-- Name: idx_game_sessions_game_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_game_sessions_game_id ON public.game_sessions USING btree (game_id);


--
-- Name: idx_user_recommendations_game_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_user_recommendations_game_id ON public.user_recommendations USING btree (game_id);


--
-- Name: idx_user_recommendations_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_user_recommendations_user_id ON public.user_recommendations USING btree (user_id);


--
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_email ON public.users USING btree (email);


--
-- Name: idx_users_username; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_username ON public.users USING btree (username);


--
-- Name: ix_audit_logs_action; Type: INDEX; Schema: public; Owner: ludisist_user
--

CREATE INDEX ix_audit_logs_action ON public.audit_logs USING btree (action);


--
-- Name: ix_audit_logs_entity_type; Type: INDEX; Schema: public; Owner: ludisist_user
--

CREATE INDEX ix_audit_logs_entity_type ON public.audit_logs USING btree (entity_type);


--
-- Name: ix_audit_logs_timestamp; Type: INDEX; Schema: public; Owner: ludisist_user
--

CREATE INDEX ix_audit_logs_timestamp ON public.audit_logs USING btree ("timestamp");


--
-- Name: ix_game_rules_game_id; Type: INDEX; Schema: public; Owner: ludisist_user
--

CREATE INDEX ix_game_rules_game_id ON public.game_rules USING btree (game_id);


--
-- Name: ix_games_name; Type: INDEX; Schema: public; Owner: ludisist_user
--

CREATE INDEX ix_games_name ON public.games USING btree (name);


--
-- Name: ix_games_slug; Type: INDEX; Schema: public; Owner: ludisist_user
--

CREATE UNIQUE INDEX ix_games_slug ON public.games USING btree (slug);


--
-- Name: ai_interactions ai_interactions_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ai_interactions
    ADD CONSTRAINT ai_interactions_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.game_sessions(id) ON DELETE SET NULL;


--
-- Name: ai_interactions ai_interactions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ai_interactions
    ADD CONSTRAINT ai_interactions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: audit_logs audit_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: ludisist_user
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: game_category_mapping game_category_mapping_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.game_category_mapping
    ADD CONSTRAINT game_category_mapping_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.game_categories(id) ON DELETE CASCADE;


--
-- Name: game_rules game_rules_game_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: ludisist_user
--

ALTER TABLE ONLY public.game_rules
    ADD CONSTRAINT game_rules_game_id_fkey FOREIGN KEY (game_id) REFERENCES public.games(id);


--
-- Name: game_sessions game_sessions_facilitator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.game_sessions
    ADD CONSTRAINT game_sessions_facilitator_id_fkey FOREIGN KEY (facilitator_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: game_sessions game_sessions_table_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.game_sessions
    ADD CONSTRAINT game_sessions_table_id_fkey FOREIGN KEY (table_id) REFERENCES public.tables(id) ON DELETE SET NULL;


--
-- Name: user_game_session user_game_session_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_game_session
    ADD CONSTRAINT user_game_session_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.game_sessions(id) ON DELETE CASCADE;


--
-- Name: user_game_session user_game_session_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_game_session
    ADD CONSTRAINT user_game_session_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_recommendations user_recommendations_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_recommendations
    ADD CONSTRAINT user_recommendations_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict de8czANQ66d4wnySUt351uatjzyggMbYzQpOZyh7ZER0xtuadFZ4oUEmMOhF0yH

