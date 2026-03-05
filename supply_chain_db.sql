--
-- PostgreSQL database dump
--

\restrict JbfwfD7Wqurr2n5aqG4g7Otmj3fcBRo5oKgxneperwWaWRRj4tQ0SkyJIgRLhce

-- Dumped from database version 18.3 (Postgres.app)
-- Dumped by pg_dump version 18.3 (Postgres.app)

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
-- Name: capture_monthly_kpi(date); Type: PROCEDURE; Schema: public; Owner: melodyborg
--

CREATE PROCEDURE public.capture_monthly_kpi(IN snapshot_dt date)
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO monthly_kpi_snapshots (
        snapshot_date,
        region,
        total_shipments,
        total_spend_usd,
        avg_delivery_days,
        delayed_count
    )
    SELECT
        snapshot_dt,
        co.region,
        COUNT(sh.shipment_id),
        ROUND(SUM(sh.actual_cost_usd), 2),
        ROUND(AVG(
            CASE WHEN sh.arrival_date IS NOT NULL
            THEN sh.arrival_date - sh.shipment_date
            END
        ), 1),
        COUNT(CASE WHEN sh.status = 'Delayed' THEN 1 END)
    FROM shipments sh
    JOIN contracts c  ON sh.contract_id = c.contract_id
    JOIN suppliers s  ON c.supplier_id  = s.supplier_id
    JOIN countries co ON s.country_id   = co.country_id
    GROUP BY co.region;

    RAISE NOTICE 'KPI snapshot captured for %', snapshot_dt;
END;
$$;


ALTER PROCEDURE public.capture_monthly_kpi(IN snapshot_dt date) OWNER TO melodyborg;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: contracts; Type: TABLE; Schema: public; Owner: melodyborg
--

CREATE TABLE public.contracts (
    contract_id integer NOT NULL,
    supplier_id integer NOT NULL,
    product_id integer NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    agreed_price_usd numeric(10,2) NOT NULL,
    min_order_qty integer NOT NULL,
    status character varying(20) DEFAULT 'Active'::character varying,
    CONSTRAINT contracts_status_check CHECK (((status)::text = ANY ((ARRAY['Active'::character varying, 'Expired'::character varying, 'Terminated'::character varying])::text[])))
);


ALTER TABLE public.contracts OWNER TO melodyborg;

--
-- Name: contracts_contract_id_seq; Type: SEQUENCE; Schema: public; Owner: melodyborg
--

CREATE SEQUENCE public.contracts_contract_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.contracts_contract_id_seq OWNER TO melodyborg;

--
-- Name: contracts_contract_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: melodyborg
--

ALTER SEQUENCE public.contracts_contract_id_seq OWNED BY public.contracts.contract_id;


--
-- Name: countries; Type: TABLE; Schema: public; Owner: melodyborg
--

CREATE TABLE public.countries (
    country_id integer NOT NULL,
    country_name character varying(100) NOT NULL,
    region character varying(50) NOT NULL,
    currency_code character(3) NOT NULL,
    is_active boolean DEFAULT true
);


ALTER TABLE public.countries OWNER TO melodyborg;

--
-- Name: countries_country_id_seq; Type: SEQUENCE; Schema: public; Owner: melodyborg
--

CREATE SEQUENCE public.countries_country_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.countries_country_id_seq OWNER TO melodyborg;

--
-- Name: countries_country_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: melodyborg
--

ALTER SEQUENCE public.countries_country_id_seq OWNED BY public.countries.country_id;


--
-- Name: exchange_rates; Type: TABLE; Schema: public; Owner: melodyborg
--

CREATE TABLE public.exchange_rates (
    rate_id integer NOT NULL,
    currency_code character(3) NOT NULL,
    rate_date date NOT NULL,
    rate_to_usd numeric(10,6) NOT NULL
);


ALTER TABLE public.exchange_rates OWNER TO melodyborg;

--
-- Name: exchange_rates_rate_id_seq; Type: SEQUENCE; Schema: public; Owner: melodyborg
--

CREATE SEQUENCE public.exchange_rates_rate_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.exchange_rates_rate_id_seq OWNER TO melodyborg;

--
-- Name: exchange_rates_rate_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: melodyborg
--

ALTER SEQUENCE public.exchange_rates_rate_id_seq OWNED BY public.exchange_rates.rate_id;


--
-- Name: monthly_kpi_snapshots; Type: TABLE; Schema: public; Owner: melodyborg
--

CREATE TABLE public.monthly_kpi_snapshots (
    snapshot_id integer NOT NULL,
    snapshot_date date NOT NULL,
    region character varying(50) NOT NULL,
    total_shipments integer,
    total_spend_usd numeric(10,2),
    avg_delivery_days numeric(5,1),
    delayed_count integer
);


ALTER TABLE public.monthly_kpi_snapshots OWNER TO melodyborg;

--
-- Name: monthly_kpi_snapshots_snapshot_id_seq; Type: SEQUENCE; Schema: public; Owner: melodyborg
--

CREATE SEQUENCE public.monthly_kpi_snapshots_snapshot_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.monthly_kpi_snapshots_snapshot_id_seq OWNER TO melodyborg;

--
-- Name: monthly_kpi_snapshots_snapshot_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: melodyborg
--

ALTER SEQUENCE public.monthly_kpi_snapshots_snapshot_id_seq OWNED BY public.monthly_kpi_snapshots.snapshot_id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: melodyborg
--

CREATE TABLE public.products (
    product_id integer NOT NULL,
    product_name character varying(150) NOT NULL,
    category character varying(50) NOT NULL,
    unit_of_measure character varying(20) NOT NULL,
    unit_cost_usd numeric(10,2) NOT NULL,
    is_active boolean DEFAULT true
);


ALTER TABLE public.products OWNER TO melodyborg;

--
-- Name: products_product_id_seq; Type: SEQUENCE; Schema: public; Owner: melodyborg
--

CREATE SEQUENCE public.products_product_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.products_product_id_seq OWNER TO melodyborg;

--
-- Name: products_product_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: melodyborg
--

ALTER SEQUENCE public.products_product_id_seq OWNED BY public.products.product_id;


--
-- Name: shipments; Type: TABLE; Schema: public; Owner: melodyborg
--

CREATE TABLE public.shipments (
    shipment_id integer NOT NULL,
    contract_id integer NOT NULL,
    warehouse_id integer NOT NULL,
    shipment_date date NOT NULL,
    arrival_date date,
    quantity integer NOT NULL,
    actual_cost_usd numeric(10,2),
    status character varying(20) DEFAULT 'In Transit'::character varying,
    CONSTRAINT shipments_status_check CHECK (((status)::text = ANY ((ARRAY['In Transit'::character varying, 'Delivered'::character varying, 'Delayed'::character varying, 'Cancelled'::character varying])::text[])))
);


ALTER TABLE public.shipments OWNER TO melodyborg;

--
-- Name: shipments_shipment_id_seq; Type: SEQUENCE; Schema: public; Owner: melodyborg
--

CREATE SEQUENCE public.shipments_shipment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.shipments_shipment_id_seq OWNER TO melodyborg;

--
-- Name: shipments_shipment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: melodyborg
--

ALTER SEQUENCE public.shipments_shipment_id_seq OWNED BY public.shipments.shipment_id;


--
-- Name: suppliers; Type: TABLE; Schema: public; Owner: melodyborg
--

CREATE TABLE public.suppliers (
    supplier_id integer NOT NULL,
    supplier_name character varying(150) NOT NULL,
    country_id integer NOT NULL,
    contact_email character varying(255),
    reliability_tier character varying(20),
    established_year integer,
    is_active boolean DEFAULT true,
    CONSTRAINT suppliers_reliability_tier_check CHECK (((reliability_tier)::text = ANY ((ARRAY['Gold'::character varying, 'Silver'::character varying, 'Bronze'::character varying])::text[])))
);


ALTER TABLE public.suppliers OWNER TO melodyborg;

--
-- Name: supplier_scorecard; Type: VIEW; Schema: public; Owner: melodyborg
--

CREATE VIEW public.supplier_scorecard AS
 WITH shipment_stats AS (
         SELECT s.supplier_id,
            s.supplier_name,
            s.reliability_tier,
            co.country_name,
            count(sh.shipment_id) AS total_shipments,
            sum(sh.quantity) AS total_units,
            round(sum(sh.actual_cost_usd), 2) AS total_spend_usd,
            count(
                CASE
                    WHEN ((sh.status)::text = 'Delivered'::text) THEN 1
                    ELSE NULL::integer
                END) AS delivered_count,
            count(
                CASE
                    WHEN ((sh.status)::text = 'Delayed'::text) THEN 1
                    ELSE NULL::integer
                END) AS delayed_count,
            round(avg(
                CASE
                    WHEN (sh.arrival_date IS NOT NULL) THEN (sh.arrival_date - sh.shipment_date)
                    ELSE NULL::integer
                END), 1) AS avg_delivery_days
           FROM (((public.suppliers s
             JOIN public.countries co ON ((s.country_id = co.country_id)))
             JOIN public.contracts c ON ((s.supplier_id = c.supplier_id)))
             JOIN public.shipments sh ON ((c.contract_id = sh.contract_id)))
          GROUP BY s.supplier_id, s.supplier_name, s.reliability_tier, co.country_name
        ), scored AS (
         SELECT shipment_stats.supplier_id,
            shipment_stats.supplier_name,
            shipment_stats.reliability_tier,
            shipment_stats.country_name,
            shipment_stats.total_shipments,
            shipment_stats.total_units,
            shipment_stats.total_spend_usd,
            shipment_stats.delivered_count,
            shipment_stats.delayed_count,
            shipment_stats.avg_delivery_days,
            round((((shipment_stats.delivered_count)::numeric / (shipment_stats.total_shipments)::numeric) * (100)::numeric), 1) AS delivery_success_rate,
            rank() OVER (ORDER BY shipment_stats.total_spend_usd DESC) AS spend_rank,
            rank() OVER (ORDER BY shipment_stats.avg_delivery_days) AS speed_rank
           FROM shipment_stats
        )
 SELECT supplier_name,
    country_name,
    reliability_tier,
    total_shipments,
    total_spend_usd,
    delivery_success_rate,
    avg_delivery_days,
    spend_rank,
    speed_rank,
        CASE
            WHEN ((delivery_success_rate = (100)::numeric) AND (avg_delivery_days < (25)::numeric)) THEN '⭐ Elite'::text
            WHEN ((delivery_success_rate >= (80)::numeric) AND (avg_delivery_days < (30)::numeric)) THEN '✅ Strong'::text
            WHEN (delivery_success_rate >= (60)::numeric) THEN '⚠️ Average'::text
            ELSE '🔴 Underperforming'::text
        END AS performance_label
   FROM scored
  ORDER BY delivery_success_rate DESC, avg_delivery_days;


ALTER VIEW public.supplier_scorecard OWNER TO melodyborg;

--
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE; Schema: public; Owner: melodyborg
--

CREATE SEQUENCE public.suppliers_supplier_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.suppliers_supplier_id_seq OWNER TO melodyborg;

--
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: melodyborg
--

ALTER SEQUENCE public.suppliers_supplier_id_seq OWNED BY public.suppliers.supplier_id;


--
-- Name: supply_chain_tree; Type: TABLE; Schema: public; Owner: melodyborg
--

CREATE TABLE public.supply_chain_tree (
    node_id integer NOT NULL,
    node_name character varying(100) NOT NULL,
    parent_id integer,
    node_type character varying(50) NOT NULL
);


ALTER TABLE public.supply_chain_tree OWNER TO melodyborg;

--
-- Name: supply_chain_tree_node_id_seq; Type: SEQUENCE; Schema: public; Owner: melodyborg
--

CREATE SEQUENCE public.supply_chain_tree_node_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.supply_chain_tree_node_id_seq OWNER TO melodyborg;

--
-- Name: supply_chain_tree_node_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: melodyborg
--

ALTER SEQUENCE public.supply_chain_tree_node_id_seq OWNED BY public.supply_chain_tree.node_id;


--
-- Name: warehouses; Type: TABLE; Schema: public; Owner: melodyborg
--

CREATE TABLE public.warehouses (
    warehouse_id integer NOT NULL,
    warehouse_name character varying(100) NOT NULL,
    country_id integer NOT NULL,
    city character varying(100),
    capacity_units integer NOT NULL,
    is_active boolean DEFAULT true
);


ALTER TABLE public.warehouses OWNER TO melodyborg;

--
-- Name: warehouses_warehouse_id_seq; Type: SEQUENCE; Schema: public; Owner: melodyborg
--

CREATE SEQUENCE public.warehouses_warehouse_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.warehouses_warehouse_id_seq OWNER TO melodyborg;

--
-- Name: warehouses_warehouse_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: melodyborg
--

ALTER SEQUENCE public.warehouses_warehouse_id_seq OWNED BY public.warehouses.warehouse_id;


--
-- Name: contracts contract_id; Type: DEFAULT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.contracts ALTER COLUMN contract_id SET DEFAULT nextval('public.contracts_contract_id_seq'::regclass);


--
-- Name: countries country_id; Type: DEFAULT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.countries ALTER COLUMN country_id SET DEFAULT nextval('public.countries_country_id_seq'::regclass);


--
-- Name: exchange_rates rate_id; Type: DEFAULT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.exchange_rates ALTER COLUMN rate_id SET DEFAULT nextval('public.exchange_rates_rate_id_seq'::regclass);


--
-- Name: monthly_kpi_snapshots snapshot_id; Type: DEFAULT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.monthly_kpi_snapshots ALTER COLUMN snapshot_id SET DEFAULT nextval('public.monthly_kpi_snapshots_snapshot_id_seq'::regclass);


--
-- Name: products product_id; Type: DEFAULT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.products ALTER COLUMN product_id SET DEFAULT nextval('public.products_product_id_seq'::regclass);


--
-- Name: shipments shipment_id; Type: DEFAULT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.shipments ALTER COLUMN shipment_id SET DEFAULT nextval('public.shipments_shipment_id_seq'::regclass);


--
-- Name: suppliers supplier_id; Type: DEFAULT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.suppliers ALTER COLUMN supplier_id SET DEFAULT nextval('public.suppliers_supplier_id_seq'::regclass);


--
-- Name: supply_chain_tree node_id; Type: DEFAULT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.supply_chain_tree ALTER COLUMN node_id SET DEFAULT nextval('public.supply_chain_tree_node_id_seq'::regclass);


--
-- Name: warehouses warehouse_id; Type: DEFAULT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.warehouses ALTER COLUMN warehouse_id SET DEFAULT nextval('public.warehouses_warehouse_id_seq'::regclass);


--
-- Data for Name: contracts; Type: TABLE DATA; Schema: public; Owner: melodyborg
--

COPY public.contracts (contract_id, supplier_id, product_id, start_date, end_date, agreed_price_usd, min_order_qty, status) FROM stdin;
1	1	1	2023-01-01	2024-12-31	0.80	5000	Expired
2	1	8	2024-01-01	2025-12-31	2.00	3000	Active
3	2	6	2023-06-01	2024-06-01	8.50	1000	Expired
4	2	5	2024-03-01	2026-03-01	0.28	10000	Active
5	3	3	2024-01-01	2025-12-31	12.00	2000	Active
6	3	4	2024-06-01	2026-06-01	43.00	500	Active
7	4	2	2023-01-01	2024-01-01	6.00	2000	Expired
8	4	14	2024-04-01	2026-04-01	4.30	3000	Active
9	5	1	2024-01-01	2025-12-31	0.82	8000	Active
10	6	7	2024-01-01	2025-12-31	21.50	1000	Active
11	6	11	2023-06-01	2024-06-01	3.70	5000	Expired
12	7	9	2024-06-01	2026-06-01	1.45	8000	Active
13	8	15	2024-01-01	2025-12-31	0.19	20000	Active
14	9	10	2023-01-01	2024-12-31	310.00	100	Expired
15	10	12	2024-03-01	2026-03-01	92.00	200	Active
16	11	13	2024-01-01	2025-12-31	180.00	150	Active
17	12	2	2024-06-01	2026-06-01	6.10	1500	Active
18	13	3	2023-01-01	2024-01-01	11.50	3000	Expired
19	14	4	2024-01-01	2025-12-31	44.00	300	Active
20	15	9	2024-06-01	2026-06-01	1.48	6000	Active
\.


--
-- Data for Name: countries; Type: TABLE DATA; Schema: public; Owner: melodyborg
--

COPY public.countries (country_id, country_name, region, currency_code, is_active) FROM stdin;
1	United States	Americas	USD	t
2	Germany	EMEA	EUR	t
3	China	Asia-Pacific	CNY	t
4	Japan	Asia-Pacific	JPY	t
5	Brazil	Americas	BRL	t
6	India	Asia-Pacific	INR	t
7	United Kingdom	EMEA	GBP	t
8	Mexico	Americas	MXN	t
9	South Korea	Asia-Pacific	KRW	t
10	France	EMEA	EUR	t
11	Australia	Asia-Pacific	AUD	t
12	Canada	Americas	CAD	t
13	Vietnam	Asia-Pacific	VND	t
14	South Africa	EMEA	ZAR	t
15	UAE	EMEA	AED	t
\.


--
-- Data for Name: exchange_rates; Type: TABLE DATA; Schema: public; Owner: melodyborg
--

COPY public.exchange_rates (rate_id, currency_code, rate_date, rate_to_usd) FROM stdin;
1	EUR	2024-01-01	1.095000
2	EUR	2024-04-01	1.082000
3	EUR	2024-07-01	1.089000
4	EUR	2024-10-01	1.075000
5	CNY	2024-01-01	0.139000
6	CNY	2024-04-01	0.138000
7	CNY	2024-07-01	0.137500
8	CNY	2024-10-01	0.137000
9	JPY	2024-01-01	0.006700
10	JPY	2024-04-01	0.006400
11	JPY	2024-07-01	0.006300
12	JPY	2024-10-01	0.006500
13	INR	2024-01-01	0.012100
14	INR	2024-04-01	0.012000
15	INR	2024-07-01	0.011900
16	INR	2024-10-01	0.011800
17	BRL	2024-01-01	0.205000
18	BRL	2024-04-01	0.198000
19	BRL	2024-07-01	0.192000
20	BRL	2024-10-01	0.185000
21	GBP	2024-01-01	1.270000
22	GBP	2024-04-01	1.265000
23	GBP	2024-07-01	1.280000
24	GBP	2024-10-01	1.255000
25	AUD	2024-01-01	0.675000
26	AUD	2024-04-01	0.652000
27	AUD	2024-07-01	0.668000
28	AUD	2024-10-01	0.649000
29	CAD	2024-01-01	0.745000
30	CAD	2024-04-01	0.738000
31	CAD	2024-07-01	0.732000
32	CAD	2024-10-01	0.729000
\.


--
-- Data for Name: monthly_kpi_snapshots; Type: TABLE DATA; Schema: public; Owner: melodyborg
--

COPY public.monthly_kpi_snapshots (snapshot_id, snapshot_date, region, total_shipments, total_spend_usd, avg_delivery_days, delayed_count) FROM stdin;
1	2024-12-01	Americas	3	65100.00	25.5	0
2	2024-12-01	Asia-Pacific	13	193200.00	20.3	0
3	2024-12-01	EMEA	6	46950.00	19.2	1
4	2024-11-01	Americas	3	65100.00	25.5	0
5	2024-11-01	Asia-Pacific	13	193200.00	20.3	0
6	2024-11-01	EMEA	6	46950.00	19.2	1
7	2024-10-01	Americas	3	65100.00	25.5	0
8	2024-10-01	Asia-Pacific	13	193200.00	20.3	0
9	2024-10-01	EMEA	6	46950.00	19.2	1
10	2024-09-01	Americas	3	65100.00	25.5	0
11	2024-09-01	Asia-Pacific	13	193200.00	20.3	0
12	2024-09-01	EMEA	6	46950.00	19.2	1
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: melodyborg
--

COPY public.products (product_id, product_name, category, unit_of_measure, unit_cost_usd, is_active) FROM stdin;
1	Steel Rods	Raw Materials	kg	0.85	t
2	Copper Wire	Raw Materials	kg	6.20	t
3	Circuit Boards	Electronics	units	12.50	t
4	LCD Panels	Electronics	units	45.00	t
5	Rubber Seals	Components	units	0.30	t
6	Industrial Bearings	Components	units	8.75	t
7	Lithium Batteries	Electronics	units	22.00	t
8	Aluminium Sheets	Raw Materials	kg	2.10	t
9	Plastic Casings	Components	units	1.50	t
10	Hydraulic Pumps	Machinery	units	320.00	t
11	LED Strips	Electronics	units	3.80	t
12	Carbon Fiber Panels	Raw Materials	kg	95.00	t
13	Servo Motors	Machinery	units	185.00	t
14	Chemical Solvents	Raw Materials	liters	4.50	t
15	Packaging Materials	Logistics	units	0.20	t
\.


--
-- Data for Name: shipments; Type: TABLE DATA; Schema: public; Owner: melodyborg
--

COPY public.shipments (shipment_id, contract_id, warehouse_id, shipment_date, arrival_date, quantity, actual_cost_usd, status) FROM stdin;
1	1	4	2024-01-15	2024-02-01	5000	4100.00	Delivered
2	1	5	2024-03-10	2024-03-28	6000	4950.00	Delivered
3	2	4	2024-02-01	2024-02-20	3000	6100.00	Delivered
4	2	5	2024-05-15	2024-06-05	4000	8200.00	Delivered
5	3	3	2024-01-20	2024-02-10	1000	8600.00	Delivered
6	4	3	2024-04-01	2024-04-22	10000	2850.00	Delivered
7	5	3	2024-06-01	2024-06-18	2000	16200.00	Delivered
8	6	6	2024-07-01	2024-07-20	500	21800.00	Delivered
9	7	7	2024-08-01	2024-08-25	3000	13050.00	Delivered
10	8	7	2024-09-01	2024-09-20	5000	6200.00	Delivered
11	9	8	2024-03-15	2024-04-10	8000	6600.00	Delivered
12	10	6	2024-04-01	2024-04-30	1000	21600.00	Delivered
13	11	5	2024-05-01	2024-05-18	5000	18800.00	Delivered
14	12	1	2024-06-15	2024-07-05	8000	11700.00	Delivered
15	13	2	2024-07-01	2024-07-15	20000	3900.00	Delivered
16	14	1	2024-08-01	\N	100	31200.00	In Transit
17	15	10	2024-09-01	2024-09-25	200	18500.00	Delivered
18	16	11	2024-09-15	2024-10-10	150	27300.00	Delivered
19	17	9	2024-10-01	2024-10-22	1500	9200.00	Delivered
20	18	12	2024-10-15	\N	300	13500.00	Delayed
21	19	14	2024-11-01	2024-11-20	6000	8900.00	Delivered
22	20	2	2024-11-15	\N	500	42000.00	In Transit
\.


--
-- Data for Name: suppliers; Type: TABLE DATA; Schema: public; Owner: melodyborg
--

COPY public.suppliers (supplier_id, supplier_name, country_id, contact_email, reliability_tier, established_year, is_active) FROM stdin;
1	Shanghai Industrial Co.	3	contact@shanghaiind.com	Gold	1998	t
2	Berlin Parts GmbH	2	info@berlinparts.de	Gold	2003	t
3	Tokyo Precision Ltd.	4	sales@tokyoprecision.jp	Gold	1995	t
4	Mumbai Supply Chain Pvt.	6	ops@mumbaisupply.in	Silver	2007	t
5	São Paulo Materials S.A.	5	contact@spmateria.br	Silver	2010	t
6	Seoul Electronics Co.	9	info@seouelec.kr	Gold	2001	t
7	Hanoi Manufacturing Ltd.	13	sales@hanoicraft.vn	Bronze	2015	t
8	Johannesburg Trade Co.	14	trade@joburgco.za	Bronze	2012	t
9	Mexico City Logistics S.A.	8	ops@mxlogistics.mx	Silver	2008	t
10	Sydney Raw Materials Pty.	11	info@sydneyraw.au	Silver	2005	t
11	Toronto Parts Inc.	12	sales@torontoparts.ca	Gold	1999	t
12	London Supply Ltd.	7	contact@londonsupply.co.uk	Gold	2000	t
13	Paris Components S.A.S.	10	info@pariscomp.fr	Silver	2006	t
14	Dubai Trade LLC	15	ops@dubaitrade.ae	Silver	2011	t
15	Ho Chi Minh Exports Ltd.	13	sales@hcmexports.vn	Bronze	2016	t
\.


--
-- Data for Name: supply_chain_tree; Type: TABLE DATA; Schema: public; Owner: melodyborg
--

COPY public.supply_chain_tree (node_id, node_name, parent_id, node_type) FROM stdin;
1	Global Supply Chain	\N	Root
2	Asia-Pacific	1	Region
3	EMEA	1	Region
4	Americas	1	Region
5	China Operations	2	Country Ops
6	Japan Operations	2	Country Ops
7	Germany Operations	3	Country Ops
8	UK Operations	3	Country Ops
9	US Operations	4	Country Ops
10	Shanghai Industrial	5	Supplier
11	Tokyo Precision	6	Supplier
12	Berlin Parts	7	Supplier
13	London Supply	8	Supplier
14	US East Hub	9	Warehouse
15	US West Hub	9	Warehouse
16	Steel Rods Contract	10	Contract
17	Circuit Boards Contract	11	Contract
18	Rubber Seals Contract	12	Contract
\.


--
-- Data for Name: warehouses; Type: TABLE DATA; Schema: public; Owner: melodyborg
--

COPY public.warehouses (warehouse_id, warehouse_name, country_id, city, capacity_units, is_active) FROM stdin;
1	US East Hub	1	New York	50000	t
2	US West Hub	1	Los Angeles	45000	t
3	Germany Central	2	Frankfurt	35000	t
4	China North	3	Beijing	60000	t
5	China South	3	Shenzhen	55000	t
6	Japan Tokyo	4	Tokyo	30000	t
7	India Mumbai	6	Mumbai	40000	t
8	Brazil São Paulo	5	São Paulo	35000	t
9	UK London	7	London	25000	t
10	Australia Sydney	11	Sydney	20000	t
11	Canada Toronto	12	Toronto	30000	t
12	UAE Dubai	15	Dubai	45000	t
13	South Korea Seoul	9	Seoul	35000	t
14	France Paris	10	Paris	25000	t
15	Mexico City Hub	8	Mexico City	30000	t
\.


--
-- Name: contracts_contract_id_seq; Type: SEQUENCE SET; Schema: public; Owner: melodyborg
--

SELECT pg_catalog.setval('public.contracts_contract_id_seq', 20, true);


--
-- Name: countries_country_id_seq; Type: SEQUENCE SET; Schema: public; Owner: melodyborg
--

SELECT pg_catalog.setval('public.countries_country_id_seq', 15, true);


--
-- Name: exchange_rates_rate_id_seq; Type: SEQUENCE SET; Schema: public; Owner: melodyborg
--

SELECT pg_catalog.setval('public.exchange_rates_rate_id_seq', 32, true);


--
-- Name: monthly_kpi_snapshots_snapshot_id_seq; Type: SEQUENCE SET; Schema: public; Owner: melodyborg
--

SELECT pg_catalog.setval('public.monthly_kpi_snapshots_snapshot_id_seq', 12, true);


--
-- Name: products_product_id_seq; Type: SEQUENCE SET; Schema: public; Owner: melodyborg
--

SELECT pg_catalog.setval('public.products_product_id_seq', 15, true);


--
-- Name: shipments_shipment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: melodyborg
--

SELECT pg_catalog.setval('public.shipments_shipment_id_seq', 22, true);


--
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE SET; Schema: public; Owner: melodyborg
--

SELECT pg_catalog.setval('public.suppliers_supplier_id_seq', 15, true);


--
-- Name: supply_chain_tree_node_id_seq; Type: SEQUENCE SET; Schema: public; Owner: melodyborg
--

SELECT pg_catalog.setval('public.supply_chain_tree_node_id_seq', 18, true);


--
-- Name: warehouses_warehouse_id_seq; Type: SEQUENCE SET; Schema: public; Owner: melodyborg
--

SELECT pg_catalog.setval('public.warehouses_warehouse_id_seq', 15, true);


--
-- Name: contracts contracts_pkey; Type: CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.contracts
    ADD CONSTRAINT contracts_pkey PRIMARY KEY (contract_id);


--
-- Name: countries countries_pkey; Type: CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.countries
    ADD CONSTRAINT countries_pkey PRIMARY KEY (country_id);


--
-- Name: exchange_rates exchange_rates_currency_code_rate_date_key; Type: CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.exchange_rates
    ADD CONSTRAINT exchange_rates_currency_code_rate_date_key UNIQUE (currency_code, rate_date);


--
-- Name: exchange_rates exchange_rates_pkey; Type: CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.exchange_rates
    ADD CONSTRAINT exchange_rates_pkey PRIMARY KEY (rate_id);


--
-- Name: monthly_kpi_snapshots monthly_kpi_snapshots_pkey; Type: CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.monthly_kpi_snapshots
    ADD CONSTRAINT monthly_kpi_snapshots_pkey PRIMARY KEY (snapshot_id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (product_id);


--
-- Name: shipments shipments_pkey; Type: CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.shipments
    ADD CONSTRAINT shipments_pkey PRIMARY KEY (shipment_id);


--
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (supplier_id);


--
-- Name: supply_chain_tree supply_chain_tree_pkey; Type: CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.supply_chain_tree
    ADD CONSTRAINT supply_chain_tree_pkey PRIMARY KEY (node_id);


--
-- Name: warehouses warehouses_pkey; Type: CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.warehouses
    ADD CONSTRAINT warehouses_pkey PRIMARY KEY (warehouse_id);


--
-- Name: contracts contracts_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.contracts
    ADD CONSTRAINT contracts_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);


--
-- Name: contracts contracts_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.contracts
    ADD CONSTRAINT contracts_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(supplier_id);


--
-- Name: shipments shipments_contract_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.shipments
    ADD CONSTRAINT shipments_contract_id_fkey FOREIGN KEY (contract_id) REFERENCES public.contracts(contract_id);


--
-- Name: shipments shipments_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.shipments
    ADD CONSTRAINT shipments_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(warehouse_id);


--
-- Name: suppliers suppliers_country_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_country_id_fkey FOREIGN KEY (country_id) REFERENCES public.countries(country_id);


--
-- Name: supply_chain_tree supply_chain_tree_parent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.supply_chain_tree
    ADD CONSTRAINT supply_chain_tree_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.supply_chain_tree(node_id);


--
-- Name: warehouses warehouses_country_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: melodyborg
--

ALTER TABLE ONLY public.warehouses
    ADD CONSTRAINT warehouses_country_id_fkey FOREIGN KEY (country_id) REFERENCES public.countries(country_id);


--
-- PostgreSQL database dump complete
--

\unrestrict JbfwfD7Wqurr2n5aqG4g7Otmj3fcBRo5oKgxneperwWaWRRj4tQ0SkyJIgRLhce

