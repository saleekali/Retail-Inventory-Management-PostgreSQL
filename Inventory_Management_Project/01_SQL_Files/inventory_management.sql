--
-- PostgreSQL database dump
--

\restrict uL29PrhqhghZWJY48ZFaUZv1nJdcUawPZCQJahtntxFEctnbhdwkTjt04DTAUal

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-10-23 22:55:31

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
-- TOC entry 242 (class 1255 OID 16581)
-- Name: update_stock_after_sale(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_stock_after_sale() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE inventory
    SET quantity = quantity - NEW.quantity
    WHERE product_id = NEW.product_id
      AND branch_id = (
          SELECT branch_id
          FROM sales_transactions
          WHERE sale_id = NEW.sale_id
      );

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'No matching inventory record found for this sale';
    END IF;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.update_stock_after_sale() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 222 (class 1259 OID 16404)
-- Name: categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categories (
    category_id integer NOT NULL,
    category_name character varying(50) NOT NULL
);


ALTER TABLE public.categories OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16403)
-- Name: categories_category_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.categories ALTER COLUMN category_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.categories_category_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 230 (class 1259 OID 16438)
-- Name: employees; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employees (
    employee_id integer NOT NULL,
    employee_name character varying(100) NOT NULL,
    role character varying(30) NOT NULL,
    branch_id integer
);


ALTER TABLE public.employees OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16437)
-- Name: employees_employee_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.employees ALTER COLUMN employee_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.employees_employee_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 232 (class 1259 OID 16460)
-- Name: inventory; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.inventory (
    inventory_id integer NOT NULL,
    product_id integer NOT NULL,
    warehouse_id integer,
    branch_id integer,
    quantity integer DEFAULT 0 NOT NULL,
    CONSTRAINT inventory_check CHECK ((((warehouse_id IS NOT NULL) AND (branch_id IS NULL)) OR ((warehouse_id IS NULL) AND (branch_id IS NOT NULL)))),
    CONSTRAINT inventory_quantity_check CHECK ((quantity >= 0))
);


ALTER TABLE public.inventory OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16459)
-- Name: inventory_inventory_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.inventory ALTER COLUMN inventory_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.inventory_inventory_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 220 (class 1259 OID 16390)
-- Name: products; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.products (
    product_id integer NOT NULL,
    product_name character varying(100) NOT NULL,
    price numeric(10,2) NOT NULL,
    quantity integer DEFAULT 0 NOT NULL,
    category_id integer,
    unit character varying(20) DEFAULT 'piece'::character varying,
    reorder_level integer DEFAULT 10 NOT NULL,
    CONSTRAINT products_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT products_quantity_check CHECK ((quantity >= 0))
);


ALTER TABLE public.products OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 16430)
-- Name: store_branches; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.store_branches (
    branch_id integer NOT NULL,
    branch_name character varying(100) NOT NULL,
    location character varying(150)
);


ALTER TABLE public.store_branches OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 16577)
-- Name: product_stock_view; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.product_stock_view AS
 SELECT b.branch_name,
    p.product_name,
    i.quantity AS stock_quantity
   FROM ((public.inventory i
     JOIN public.products p ON ((p.product_id = i.product_id)))
     JOIN public.store_branches b ON ((b.branch_id = i.branch_id)));


ALTER VIEW public.product_stock_view OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16389)
-- Name: products_product_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.products ALTER COLUMN product_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.products_product_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 236 (class 1259 OID 16512)
-- Name: purchase_order_lines; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_order_lines (
    purchase_order_line_id integer NOT NULL,
    purchase_order_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity integer NOT NULL,
    unit_cost numeric(10,2) NOT NULL,
    CONSTRAINT purchase_order_lines_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT purchase_order_lines_unit_cost_check CHECK ((unit_cost >= (0)::numeric))
);


ALTER TABLE public.purchase_order_lines OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16511)
-- Name: purchase_order_lines_purchase_order_line_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.purchase_order_lines ALTER COLUMN purchase_order_line_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.purchase_order_lines_purchase_order_line_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 234 (class 1259 OID 16491)
-- Name: purchase_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_orders (
    purchase_order_id integer NOT NULL,
    supplier_id integer NOT NULL,
    warehouse_id integer NOT NULL,
    order_date date DEFAULT CURRENT_DATE NOT NULL
);


ALTER TABLE public.purchase_orders OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 16490)
-- Name: purchase_orders_purchase_order_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.purchase_orders ALTER COLUMN purchase_order_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.purchase_orders_purchase_order_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 240 (class 1259 OID 16555)
-- Name: sales_transaction_lines; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sales_transaction_lines (
    sale_line_id integer NOT NULL,
    sale_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    CONSTRAINT sales_transaction_lines_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT sales_transaction_lines_unit_price_check CHECK ((unit_price >= (0)::numeric))
);


ALTER TABLE public.sales_transaction_lines OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 16554)
-- Name: sales_transaction_lines_sale_line_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.sales_transaction_lines ALTER COLUMN sale_line_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sales_transaction_lines_sale_line_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 238 (class 1259 OID 16535)
-- Name: sales_transactions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sales_transactions (
    sale_id integer NOT NULL,
    branch_id integer NOT NULL,
    employee_id integer,
    sale_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.sales_transactions OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 16534)
-- Name: sales_transactions_sale_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.sales_transactions ALTER COLUMN sale_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sales_transactions_sale_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 227 (class 1259 OID 16429)
-- Name: store_branches_branch_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.store_branches ALTER COLUMN branch_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.store_branches_branch_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 224 (class 1259 OID 16414)
-- Name: suppliers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.suppliers (
    supplier_id integer NOT NULL,
    supplier_name character varying(100) NOT NULL,
    contact_person character varying(100),
    phone character varying(20),
    email character varying(100)
);


ALTER TABLE public.suppliers OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16413)
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.suppliers ALTER COLUMN supplier_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.suppliers_supplier_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 226 (class 1259 OID 16422)
-- Name: warehouses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.warehouses (
    warehouse_id integer NOT NULL,
    warehouse_name character varying(100) NOT NULL,
    location character varying(150)
);


ALTER TABLE public.warehouses OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16421)
-- Name: warehouses_warehouse_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.warehouses ALTER COLUMN warehouse_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.warehouses_warehouse_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 5118 (class 0 OID 16404)
-- Dependencies: 222
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.categories (category_id, category_name) FROM stdin;
1	Dairy
2	Bakery
3	Produce
4	Frozen
5	Beverages
6	Household
\.


--
-- TOC entry 5126 (class 0 OID 16438)
-- Dependencies: 230
-- Data for Name: employees; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.employees (employee_id, employee_name, role, branch_id) FROM stdin;
1	Alice Johnson	Cashier	1
2	Bob Williams	Stock Manager	2
\.


--
-- TOC entry 5128 (class 0 OID 16460)
-- Dependencies: 232
-- Data for Name: inventory; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.inventory (inventory_id, product_id, warehouse_id, branch_id, quantity) FROM stdin;
1	18	\N	2	20
2	14	\N	1	25
3	19	\N	1	40
4	22	\N	2	25
5	15	\N	1	15
6	21	\N	1	100
7	17	\N	2	30
8	20	\N	1	50
9	16	\N	2	20
10	8	\N	1	20
11	13	\N	2	90
12	24	\N	2	15
13	9	\N	2	12
14	6	\N	2	15
15	1	\N	1	100
16	3	\N	2	65
17	4	\N	1	75
18	23	\N	2	35
19	7	\N	2	20
20	5	\N	2	30
21	26	\N	2	30
22	12	\N	1	80
23	2	\N	2	50
24	10	\N	1	60
25	25	\N	1	20
26	11	\N	1	100
27	7	\N	1	20
28	23	\N	1	35
29	4	\N	2	75
30	3	\N	1	65
31	12	\N	2	80
32	26	\N	1	30
33	5	\N	1	30
34	10	\N	2	60
35	2	\N	1	50
36	11	\N	2	100
37	25	\N	2	20
38	14	\N	2	25
39	19	\N	2	40
40	18	\N	1	20
41	20	\N	2	50
42	17	\N	1	30
43	22	\N	1	25
44	21	\N	2	100
45	15	\N	2	15
46	24	\N	1	15
47	8	\N	2	20
48	16	\N	1	20
49	13	\N	1	90
50	1	\N	2	100
51	6	\N	1	15
52	9	\N	1	12
\.


--
-- TOC entry 5116 (class 0 OID 16390)
-- Dependencies: 220
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.products (product_id, product_name, price, quantity, category_id, unit, reorder_level) FROM stdin;
2	Milk	30.00	50	1	piece	10
4	Sugar	45.00	75	3	piece	10
1	Rice	55.00	100	3	piece	10
3	Bread	25.00	65	2	piece	10
5	Yogurt	25.00	30	1	cup	10
6	Butter	45.00	15	1	pack	10
7	Cheese	80.00	20	1	pack	10
8	Croissant	35.00	20	2	piece	10
9	Cake	120.00	12	2	piece	10
10	Tomato	15.00	60	3	kg	10
11	Potato	12.00	100	3	kg	10
12	Apple	10.00	80	3	piece	10
13	Banana	8.00	90	3	piece	10
14	Frozen Peas	40.00	25	4	pack	10
15	Frozen Pizza	90.00	15	4	piece	10
16	Ice Cream	65.00	20	4	tub	10
17	Tea	60.00	30	5	pack	10
18	Coffee	150.00	20	5	pack	10
19	Orange Juice	35.00	40	5	litre	10
20	Cola	25.00	50	5	bottle	10
21	Water	10.00	100	5	bottle	10
22	Shampoo	75.00	25	6	bottle	10
23	Toothpaste	40.00	35	6	tube	10
24	Laundry Detergent	100.00	15	6	pack	10
25	Dish Soap	35.00	20	6	bottle	10
26	Tissue Paper	25.00	30	6	pack	10
\.


--
-- TOC entry 5132 (class 0 OID 16512)
-- Dependencies: 236
-- Data for Name: purchase_order_lines; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_order_lines (purchase_order_line_id, purchase_order_id, product_id, quantity, unit_cost) FROM stdin;
1	1	2	20	30.00
2	2	1	30	55.00
\.


--
-- TOC entry 5130 (class 0 OID 16491)
-- Dependencies: 234
-- Data for Name: purchase_orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_orders (purchase_order_id, supplier_id, warehouse_id, order_date) FROM stdin;
1	1	1	2026-10-21
2	2	2	2026-10-22
\.


--
-- TOC entry 5136 (class 0 OID 16555)
-- Dependencies: 240
-- Data for Name: sales_transaction_lines; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sales_transaction_lines (sale_line_id, sale_id, product_id, quantity, unit_price) FROM stdin;
1	7	3	2	25.00
2	3	3	2	25.00
3	1	3	2	25.00
4	5	3	2	25.00
5	4	3	2	25.00
6	6	3	2	25.00
7	2	3	2	25.00
8	6	2	1	30.00
9	2	2	1	30.00
10	5	2	1	30.00
11	1	2	1	30.00
12	4	2	1	30.00
13	7	2	1	30.00
14	3	2	1	30.00
\.


--
-- TOC entry 5134 (class 0 OID 16535)
-- Dependencies: 238
-- Data for Name: sales_transactions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sales_transactions (sale_id, branch_id, employee_id, sale_date) FROM stdin;
1	1	1	2026-10-22 12:00:00
2	1	1	2026-10-20 12:00:00
3	1	1	2026-10-18 12:00:00
4	1	1	2026-10-19 12:00:00
5	1	1	2026-10-23 12:00:00
6	1	1	2026-10-17 12:00:00
7	1	1	2026-10-21 12:00:00
\.


--
-- TOC entry 5124 (class 0 OID 16430)
-- Dependencies: 228
-- Data for Name: store_branches; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.store_branches (branch_id, branch_name, location) FROM stdin;
1	City Branch	Berlin
2	North Branch	Hamburg
\.


--
-- TOC entry 5120 (class 0 OID 16414)
-- Dependencies: 224
-- Data for Name: suppliers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.suppliers (supplier_id, supplier_name, contact_person, phone, email) FROM stdin;
1	Fresh Foods Ltd	John Smith	100001	fresh@example.com
2	Daily Supplies Ltd	Sarah Brown	100002	daily@example.com
3	Super Wholesale Ltd	David Jones	100003	super@example.com
\.


--
-- TOC entry 5122 (class 0 OID 16422)
-- Dependencies: 226
-- Data for Name: warehouses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.warehouses (warehouse_id, warehouse_name, location) FROM stdin;
1	Central Warehouse	Berlin
2	North Warehouse	Hamburg
\.


--
-- TOC entry 5142 (class 0 OID 0)
-- Dependencies: 221
-- Name: categories_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.categories_category_id_seq', 102, true);


--
-- TOC entry 5143 (class 0 OID 0)
-- Dependencies: 229
-- Name: employees_employee_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.employees_employee_id_seq', 2, true);


--
-- TOC entry 5144 (class 0 OID 0)
-- Dependencies: 231
-- Name: inventory_inventory_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.inventory_inventory_id_seq', 52, true);


--
-- TOC entry 5145 (class 0 OID 0)
-- Dependencies: 219
-- Name: products_product_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.products_product_id_seq', 26, true);


--
-- TOC entry 5146 (class 0 OID 0)
-- Dependencies: 235
-- Name: purchase_order_lines_purchase_order_line_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.purchase_order_lines_purchase_order_line_id_seq', 2, true);


--
-- TOC entry 5147 (class 0 OID 0)
-- Dependencies: 233
-- Name: purchase_orders_purchase_order_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.purchase_orders_purchase_order_id_seq', 2, true);


--
-- TOC entry 5148 (class 0 OID 0)
-- Dependencies: 239
-- Name: sales_transaction_lines_sale_line_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.sales_transaction_lines_sale_line_id_seq', 14, true);


--
-- TOC entry 5149 (class 0 OID 0)
-- Dependencies: 237
-- Name: sales_transactions_sale_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.sales_transactions_sale_id_seq', 7, true);


--
-- TOC entry 5150 (class 0 OID 0)
-- Dependencies: 227
-- Name: store_branches_branch_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.store_branches_branch_id_seq', 2, true);


--
-- TOC entry 5151 (class 0 OID 0)
-- Dependencies: 223
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.suppliers_supplier_id_seq', 3, true);


--
-- TOC entry 5152 (class 0 OID 0)
-- Dependencies: 225
-- Name: warehouses_warehouse_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.warehouses_warehouse_id_seq', 2, true);


--
-- TOC entry 4928 (class 2606 OID 16412)
-- Name: categories categories_category_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_category_name_key UNIQUE (category_name);


--
-- TOC entry 4930 (class 2606 OID 16410)
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (category_id);


--
-- TOC entry 4938 (class 2606 OID 16445)
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (employee_id);


--
-- TOC entry 4940 (class 2606 OID 16470)
-- Name: inventory inventory_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory
    ADD CONSTRAINT inventory_pkey PRIMARY KEY (inventory_id);


--
-- TOC entry 4942 (class 2606 OID 16474)
-- Name: inventory inventory_product_id_branch_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory
    ADD CONSTRAINT inventory_product_id_branch_id_key UNIQUE (product_id, branch_id);


--
-- TOC entry 4944 (class 2606 OID 16472)
-- Name: inventory inventory_product_id_warehouse_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory
    ADD CONSTRAINT inventory_product_id_warehouse_id_key UNIQUE (product_id, warehouse_id);


--
-- TOC entry 4926 (class 2606 OID 16401)
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (product_id);


--
-- TOC entry 4948 (class 2606 OID 16523)
-- Name: purchase_order_lines purchase_order_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_lines
    ADD CONSTRAINT purchase_order_lines_pkey PRIMARY KEY (purchase_order_line_id);


--
-- TOC entry 4946 (class 2606 OID 16500)
-- Name: purchase_orders purchase_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_pkey PRIMARY KEY (purchase_order_id);


--
-- TOC entry 4952 (class 2606 OID 16566)
-- Name: sales_transaction_lines sales_transaction_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales_transaction_lines
    ADD CONSTRAINT sales_transaction_lines_pkey PRIMARY KEY (sale_line_id);


--
-- TOC entry 4950 (class 2606 OID 16543)
-- Name: sales_transactions sales_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales_transactions
    ADD CONSTRAINT sales_transactions_pkey PRIMARY KEY (sale_id);


--
-- TOC entry 4936 (class 2606 OID 16436)
-- Name: store_branches store_branches_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.store_branches
    ADD CONSTRAINT store_branches_pkey PRIMARY KEY (branch_id);


--
-- TOC entry 4932 (class 2606 OID 16420)
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (supplier_id);


--
-- TOC entry 4934 (class 2606 OID 16428)
-- Name: warehouses warehouses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouses
    ADD CONSTRAINT warehouses_pkey PRIMARY KEY (warehouse_id);


--
-- TOC entry 4966 (class 2620 OID 16590)
-- Name: sales_transaction_lines trg_update_stock_after_sale; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_update_stock_after_sale AFTER INSERT ON public.sales_transaction_lines FOR EACH ROW EXECUTE FUNCTION public.update_stock_after_sale();


--
-- TOC entry 4954 (class 2606 OID 16446)
-- Name: employees employees_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.store_branches(branch_id);


--
-- TOC entry 4955 (class 2606 OID 16485)
-- Name: inventory inventory_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory
    ADD CONSTRAINT inventory_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.store_branches(branch_id);


--
-- TOC entry 4956 (class 2606 OID 16475)
-- Name: inventory inventory_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory
    ADD CONSTRAINT inventory_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);


--
-- TOC entry 4957 (class 2606 OID 16480)
-- Name: inventory inventory_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory
    ADD CONSTRAINT inventory_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(warehouse_id);


--
-- TOC entry 4953 (class 2606 OID 16451)
-- Name: products products_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(category_id);


--
-- TOC entry 4960 (class 2606 OID 16529)
-- Name: purchase_order_lines purchase_order_lines_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_lines
    ADD CONSTRAINT purchase_order_lines_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);


--
-- TOC entry 4961 (class 2606 OID 16524)
-- Name: purchase_order_lines purchase_order_lines_purchase_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_lines
    ADD CONSTRAINT purchase_order_lines_purchase_order_id_fkey FOREIGN KEY (purchase_order_id) REFERENCES public.purchase_orders(purchase_order_id);


--
-- TOC entry 4958 (class 2606 OID 16501)
-- Name: purchase_orders purchase_orders_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(supplier_id);


--
-- TOC entry 4959 (class 2606 OID 16506)
-- Name: purchase_orders purchase_orders_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(warehouse_id);


--
-- TOC entry 4964 (class 2606 OID 16572)
-- Name: sales_transaction_lines sales_transaction_lines_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales_transaction_lines
    ADD CONSTRAINT sales_transaction_lines_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);


--
-- TOC entry 4965 (class 2606 OID 16567)
-- Name: sales_transaction_lines sales_transaction_lines_sale_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales_transaction_lines
    ADD CONSTRAINT sales_transaction_lines_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES public.sales_transactions(sale_id);


--
-- TOC entry 4962 (class 2606 OID 16544)
-- Name: sales_transactions sales_transactions_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales_transactions
    ADD CONSTRAINT sales_transactions_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.store_branches(branch_id);


--
-- TOC entry 4963 (class 2606 OID 16549)
-- Name: sales_transactions sales_transactions_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales_transactions
    ADD CONSTRAINT sales_transactions_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id);


-- Completed on 2026-10-23 22:55:31

--
-- PostgreSQL database dump complete
--

\unrestrict uL29PrhqhghZWJY48ZFaUZv1nJdcUawPZCQJahtntxFEctnbhdwkTjt04DTAUal

