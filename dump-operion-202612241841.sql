--
-- PostgreSQL database dump
--

\restrict o04p8AN1ZGmh0qYnDjJegh5LEXnamuxUCuzuv0czAz19URPj7jpxBOUNsh6j0Po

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
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: movement_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.movement_type_enum AS ENUM (
    'IN',
    'OUT',
    'TRANSFER'
);


ALTER TYPE public.movement_type_enum OWNER TO postgres;

--
-- Name: reference_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.reference_type_enum AS ENUM (
    'SERVICE',
    'PURCHASE',
    'TRANSFER'
);


ALTER TYPE public.reference_type_enum OWNER TO postgres;

--
-- Name: service_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.service_status_enum AS ENUM (
    'OPEN',
    'IN_PROGRESS',
    'DONE'
);


ALTER TYPE public.service_status_enum OWNER TO postgres;

--
-- Name: unit_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.unit_status_enum AS ENUM (
    'ACTIVE',
    'MAINTENANCE',
    'BROKEN'
);


ALTER TYPE public.unit_status_enum OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: airsoft_models; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.airsoft_models (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    brand text,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.airsoft_models OWNER TO postgres;

--
-- Name: airsoft_unit_parts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.airsoft_unit_parts (
    id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    installed_date date,
    notes text,
    removed_date date,
    status character varying(255),
    updated_at timestamp(6) without time zone,
    airsoft_unit_id uuid NOT NULL,
    part_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    condition character varying(255),
    technician_assessment text,
    CONSTRAINT airsoft_unit_parts_status_check CHECK (((status)::text = ANY (ARRAY[('INSTALLED'::character varying)::text, ('REMOVED'::character varying)::text, ('BROKEN'::character varying)::text])))
);


ALTER TABLE public.airsoft_unit_parts OWNER TO postgres;

--
-- Name: airsoft_units; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.airsoft_units (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    model_id uuid,
    serial_number character varying(255),
    status character varying(255) DEFAULT 'ACTIVE'::public.unit_status_enum,
    purchase_date date,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp(6) without time zone,
    brand character varying(255),
    model character varying(255),
    name character varying(255) NOT NULL,
    notes text,
    type character varying(255),
    health_score integer,
    operational_severity character varying(255),
    CONSTRAINT airsoft_units_operational_severity_check CHECK (((operational_severity)::text = ANY (ARRAY[('NORMAL'::character varying)::text, ('WARNING'::character varying)::text, ('CRITICAL'::character varying)::text])))
);


ALTER TABLE public.airsoft_units OWNER TO postgres;

--
-- Name: barcode_allocations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.barcode_allocations (
    id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    device_id character varying(255) NOT NULL,
    pad_width integer NOT NULL,
    prefix character varying(255) NOT NULL,
    range_end bigint NOT NULL,
    range_start bigint NOT NULL,
    issued_to uuid,
    tenant_id uuid NOT NULL
);


ALTER TABLE public.barcode_allocations OWNER TO postgres;

--
-- Name: barcode_counters; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.barcode_counters (
    id bigint NOT NULL,
    last_value bigint NOT NULL
);


ALTER TABLE public.barcode_counters OWNER TO postgres;

--
-- Name: expenses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.expenses (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    description character varying(255) NOT NULL,
    amount numeric(38,2) NOT NULL,
    expense_date date NOT NULL,
    category character varying(32) NOT NULL,
    paid_by character varying(32) NOT NULL,
    status character varying(32) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_by uuid NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    voided_by uuid,
    voided_at timestamp without time zone,
    void_reason text,
    reimbursement_status character varying(32) NOT NULL,
    reimbursed_by uuid,
    reimbursed_at timestamp without time zone,
    reimbursement_method character varying(20),
    reimbursement_reference character varying(255),
    reimbursement_undo_reason text,
    CONSTRAINT expenses_amount_positive CHECK ((amount > (0)::numeric))
);


ALTER TABLE public.expenses OWNER TO postgres;

--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.flyway_schema_history OWNER TO postgres;

--
-- Name: goods_receipt_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.goods_receipt_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    receipt_id uuid,
    part_id uuid,
    quantity integer,
    realisasi_item_id uuid
);


ALTER TABLE public.goods_receipt_items OWNER TO postgres;

--
-- Name: goods_receipts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.goods_receipts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    po_id uuid,
    received_by uuid,
    received_date timestamp without time zone,
    notes text,
    realisasi_id uuid,
    self_received boolean DEFAULT false NOT NULL
);


ALTER TABLE public.goods_receipts OWNER TO postgres;

--
-- Name: maintenance_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.maintenance_rule (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    health_threshold integer DEFAULT 50 NOT NULL,
    max_worn_parts integer DEFAULT 2 NOT NULL,
    max_refurbished_parts integer DEFAULT 3 NOT NULL,
    max_removed_parts integer DEFAULT 5 NOT NULL,
    maintenance_interval_days integer DEFAULT 90 NOT NULL,
    low_stock_multiplier numeric(5,2) DEFAULT 1.00 NOT NULL,
    part_end_of_life_warning_days integer DEFAULT 30 NOT NULL,
    minimum_health_for_operation integer DEFAULT 60 NOT NULL,
    auto_create_work_order boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    burn_rate_min_events integer,
    burn_rate_min_observation_days integer,
    burn_rate_window_days integer,
    days_of_cover_target integer
);


ALTER TABLE public.maintenance_rule OWNER TO postgres;

--
-- Name: maintenance_schedules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.maintenance_schedules (
    id uuid NOT NULL,
    active boolean,
    auto_generate_work_order boolean,
    created_at timestamp(6) without time zone,
    description text,
    interval_days integer,
    last_maintenance_date date,
    next_due_date date,
    title character varying(255),
    updated_at timestamp(6) without time zone,
    airsoft_unit_id uuid,
    tenant_id uuid
);


ALTER TABLE public.maintenance_schedules OWNER TO postgres;

--
-- Name: notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notifications (
    id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    message text,
    read boolean NOT NULL,
    read_at timestamp(6) without time zone,
    reference_id uuid,
    reference_type character varying(255),
    title character varying(255) NOT NULL,
    type character varying(255) NOT NULL,
    recipient_user_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    CONSTRAINT notifications_reference_type_check CHECK (((reference_type)::text = ANY (ARRAY['PURCHASE_REQUEST'::text, 'PART'::text, 'AIRSOFT_UNIT'::text, 'REALISASI'::text, 'PURCHASE_REQUEST_AUTHORIZATION'::text, 'EXPENSE'::text, 'STOCK_ADJUSTMENT'::text]))),
    CONSTRAINT notifications_type_check CHECK (((type)::text = ANY (ARRAY['NEW_PURCHASE_REQUEST'::text, 'PURCHASE_REQUEST_ORDERED'::text, 'PART_END_OF_LIFE'::text, 'LOW_STOCK'::text, 'REALISASI_ESCALATED'::text, 'PURCHASE_REQUEST_APPROVED'::text, 'PURCHASE_REQUEST_REJECTED'::text, 'PURCHASE_REQUEST_AUTHORIZED'::text, 'PURCHASE_AUTHORIZATION_CREATED'::text, 'PURCHASE_REQUEST_CANCELLED'::text, 'REIMBURSEMENT_PAID'::text, 'GOODS_SELF_RECEIVED'::text, 'STOCK_ADJUSTMENT_REQUESTED'::text])))
);


ALTER TABLE public.notifications OWNER TO postgres;

--
-- Name: part_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.part_categories (
    id uuid NOT NULL,
    description character varying(255),
    name character varying(255) NOT NULL,
    tenant_id uuid NOT NULL,
    is_consumable boolean
);


ALTER TABLE public.part_categories OWNER TO postgres;

--
-- Name: part_condition_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.part_condition_history (
    id uuid NOT NULL,
    changed_at timestamp(6) without time zone,
    new_condition character varying(255),
    previous_condition character varying(255),
    reason character varying(255),
    technician_assessment text,
    airsoft_unit_part_id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    CONSTRAINT part_condition_history_new_condition_check CHECK (((new_condition)::text = ANY (ARRAY[('NEW'::character varying)::text, ('GOOD'::character varying)::text, ('WORN'::character varying)::text, ('FAILED'::character varying)::text, ('RETIRED'::character varying)::text, ('DONOR'::character varying)::text, ('REFURBISHED'::character varying)::text]))),
    CONSTRAINT part_condition_history_previous_condition_check CHECK (((previous_condition)::text = ANY (ARRAY[('NEW'::character varying)::text, ('GOOD'::character varying)::text, ('WORN'::character varying)::text, ('FAILED'::character varying)::text, ('RETIRED'::character varying)::text, ('DONOR'::character varying)::text, ('REFURBISHED'::character varying)::text])))
);


ALTER TABLE public.part_condition_history OWNER TO postgres;

--
-- Name: part_instances; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.part_instances (
    id uuid NOT NULL,
    barcode character varying(255) NOT NULL,
    exhausted_at timestamp(6) without time zone,
    notes text,
    received_at timestamp(6) without time zone,
    status character varying(255) NOT NULL,
    taken_at timestamp(6) without time zone,
    installed_unit_part_id uuid,
    part_id uuid NOT NULL,
    taken_by uuid,
    tenant_id uuid NOT NULL,
    landed_cost numeric(38,2),
    CONSTRAINT part_instances_status_check CHECK (((status)::text = ANY (ARRAY[('IN_STOCK'::character varying)::text, ('TAKEN'::character varying)::text, ('INSTALLED'::character varying)::text, ('EXHAUSTED'::character varying)::text])))
);


ALTER TABLE public.part_instances OWNER TO postgres;

--
-- Name: part_type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.part_type (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    category_id uuid NOT NULL,
    name character varying(255) NOT NULL,
    description character varying(255),
    created_at timestamp without time zone
);


ALTER TABLE public.part_type OWNER TO postgres;

--
-- Name: parts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.parts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(255) NOT NULL,
    category character varying(255),
    unit text,
    created_at timestamp without time zone DEFAULT now(),
    brand character varying(255),
    expected_lifespan_days integer,
    notes text,
    updated_at timestamp(6) without time zone,
    tenant_id uuid NOT NULL,
    current_stock integer DEFAULT 0 NOT NULL,
    minimum_stock integer DEFAULT 0 NOT NULL,
    reorder_quantity integer,
    category_id uuid,
    part_type_id uuid,
    active boolean DEFAULT true NOT NULL,
    retired boolean DEFAULT false NOT NULL,
    retired_at timestamp without time zone,
    retirement_reason text,
    manual_daily_usage numeric(10,4),
    manual_reorder_point integer,
    catalog_part_id uuid,
    sold_by_hq boolean DEFAULT false NOT NULL,
    mandatory_from_hq boolean DEFAULT false NOT NULL,
    hq_price numeric(38,2),
    CONSTRAINT parts_hq_price_positive CHECK (((hq_price IS NULL) OR (hq_price > (0)::numeric))),
    CONSTRAINT parts_mandatory_implies_sold CHECK (((NOT mandatory_from_hq) OR sold_by_hq))
);


ALTER TABLE public.parts OWNER TO postgres;

--
-- Name: purchase_order_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_order_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    po_id uuid,
    part_id uuid,
    quantity integer,
    price numeric(38,2)
);


ALTER TABLE public.purchase_order_items OWNER TO postgres;

--
-- Name: purchase_order_status_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_order_status_history (
    id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    new_status character varying(255) NOT NULL,
    previous_status character varying(255),
    reason text,
    changed_by uuid,
    purchase_order_id uuid NOT NULL,
    automatic boolean DEFAULT false NOT NULL,
    triggered_by uuid,
    trigger_reference character varying(255),
    CONSTRAINT purchase_order_status_history_new_status_check CHECK (((new_status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('ORDERED'::character varying)::text, ('PARTIALLY_RECEIVED'::character varying)::text, ('RECEIVED'::character varying)::text, ('CANCELLED'::character varying)::text]))),
    CONSTRAINT purchase_order_status_history_previous_status_check CHECK (((previous_status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('ORDERED'::character varying)::text, ('PARTIALLY_RECEIVED'::character varying)::text, ('RECEIVED'::character varying)::text, ('CANCELLED'::character varying)::text])))
);


ALTER TABLE public.purchase_order_status_history OWNER TO postgres;

--
-- Name: purchase_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    supplier_id uuid,
    po_number character varying(255),
    order_date date,
    status character varying(255),
    total_amount numeric(38,2),
    created_at timestamp without time zone DEFAULT now(),
    created_by uuid
);


ALTER TABLE public.purchase_orders OWNER TO postgres;

--
-- Name: purchase_request_authorization_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_request_authorization_items (
    id uuid NOT NULL,
    authorized_qty integer,
    max_value numeric(38,2),
    part_id uuid,
    pra_id uuid
);


ALTER TABLE public.purchase_request_authorization_items OWNER TO postgres;

--
-- Name: purchase_request_authorization_status_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_request_authorization_status_history (
    id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    new_status character varying(255) CONSTRAINT purchase_request_authorization_status_histo_new_status_not_null NOT NULL,
    previous_status character varying(255),
    reason text,
    changed_by uuid,
    purchase_request_authorization_id uuid CONSTRAINT purchase_request_authorizat_purchase_request_authoriza_not_null NOT NULL,
    automatic boolean DEFAULT false CONSTRAINT purchase_request_authorization_status_histor_automatic_not_null NOT NULL,
    triggered_by uuid,
    trigger_reference character varying(255),
    CONSTRAINT purchase_request_authorization_status_his_previous_status_check CHECK (((previous_status)::text = ANY (ARRAY[('ACTIVE'::character varying)::text, ('PARTIALLY_FULFILLED'::character varying)::text, ('FULFILLED'::character varying)::text, ('CANCELLED'::character varying)::text]))),
    CONSTRAINT purchase_request_authorization_status_history_new_status_check CHECK (((new_status)::text = ANY (ARRAY[('ACTIVE'::character varying)::text, ('PARTIALLY_FULFILLED'::character varying)::text, ('FULFILLED'::character varying)::text, ('CANCELLED'::character varying)::text])))
);


ALTER TABLE public.purchase_request_authorization_status_history OWNER TO postgres;

--
-- Name: purchase_request_authorizations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_request_authorizations (
    id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    status character varying(255) NOT NULL,
    approved_by uuid,
    tenant_id uuid NOT NULL,
    CONSTRAINT purchase_request_authorizations_status_check CHECK (((status)::text = ANY (ARRAY[('ACTIVE'::character varying)::text, ('PARTIALLY_FULFILLED'::character varying)::text, ('FULFILLED'::character varying)::text, ('CANCELLED'::character varying)::text])))
);


ALTER TABLE public.purchase_request_authorizations OWNER TO postgres;

--
-- Name: purchase_request_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_request_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    pr_id uuid,
    part_id uuid,
    quantity integer
);


ALTER TABLE public.purchase_request_items OWNER TO postgres;

--
-- Name: purchase_request_status_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_request_status_history (
    id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    new_status character varying(255) NOT NULL,
    previous_status character varying(255),
    reason text,
    changed_by uuid,
    purchase_request_id uuid NOT NULL,
    CONSTRAINT purchase_request_status_history_new_status_check CHECK (((new_status)::text = ANY (ARRAY['PENDING'::text, 'APPROVED'::text, 'REJECTED'::text, 'ORDERED'::text, 'AUTHORIZED'::text, 'CANCELLED'::text]))),
    CONSTRAINT purchase_request_status_history_previous_status_check CHECK (((previous_status)::text = ANY (ARRAY['PENDING'::text, 'APPROVED'::text, 'REJECTED'::text, 'ORDERED'::text, 'AUTHORIZED'::text, 'CANCELLED'::text])))
);


ALTER TABLE public.purchase_request_status_history OWNER TO postgres;

--
-- Name: purchase_requests; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    requested_by uuid,
    status character varying(255),
    created_at timestamp without time zone DEFAULT now(),
    po_id uuid,
    pra_id uuid
);


ALTER TABLE public.purchase_requests OWNER TO postgres;

--
-- Name: realisasi_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.realisasi_items (
    id uuid NOT NULL,
    actual_unit_price numeric(38,2),
    allocated_landed_cost numeric(38,2),
    conversion_factor numeric(38,2),
    purchase_uom character varying(255),
    purchased_qty integer,
    part_id uuid,
    pra_item_id uuid,
    realisasi_id uuid
);


ALTER TABLE public.realisasi_items OWNER TO postgres;

--
-- Name: realisasi_status_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.realisasi_status_history (
    id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    new_status character varying(255) NOT NULL,
    previous_status character varying(255),
    reason text,
    changed_by uuid,
    realisasi_id uuid NOT NULL,
    CONSTRAINT realisasi_status_history_new_status_check CHECK (((new_status)::text = ANY (ARRAY[('PENDING_APPROVAL'::character varying)::text, ('APPROVED'::character varying)::text, ('FAILED'::character varying)::text, ('SUPERSEDED'::character varying)::text]))),
    CONSTRAINT realisasi_status_history_previous_status_check CHECK (((previous_status)::text = ANY (ARRAY[('PENDING_APPROVAL'::character varying)::text, ('APPROVED'::character varying)::text, ('FAILED'::character varying)::text, ('SUPERSEDED'::character varying)::text])))
);


ALTER TABLE public.realisasi_status_history OWNER TO postgres;

--
-- Name: realisasis; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.realisasis (
    id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    attachments text,
    channel character varying(255),
    external_order_ref character varying(255) NOT NULL,
    insurance numeric(38,2),
    payment_method character varying(255),
    payment_ref character varying(255),
    platform_voucher numeric(38,2),
    purchased_at timestamp(6) without time zone,
    reimbursed_at timestamp(6) without time zone,
    reimbursement_status character varying(255),
    retro_purchase_flag boolean,
    seller_discount numeric(38,2),
    service_fee numeric(38,2),
    shipping numeric(38,2),
    status character varying(255) NOT NULL,
    subtotal numeric(38,2),
    superseded_reason text,
    total_cost numeric(38,2),
    variance_status character varying(255),
    approved_by uuid,
    created_by uuid,
    pra_id uuid NOT NULL,
    reimbursed_to uuid,
    supersedes_id uuid,
    supplier_id uuid,
    tenant_id uuid NOT NULL,
    reimbursement_method character varying(20),
    reimbursement_reference character varying(255),
    seller_name character varying(255),
    CONSTRAINT realisasis_payment_method_check CHECK (((payment_method)::text = ANY (ARRAY[('COMPANY_ACCOUNT'::character varying)::text, ('PERSONAL_REIMBURSABLE'::character varying)::text]))),
    CONSTRAINT realisasis_reimbursement_status_check CHECK (((reimbursement_status)::text = ANY (ARRAY[('NOT_APPLICABLE'::character varying)::text, ('PENDING'::character varying)::text, ('REIMBURSED'::character varying)::text]))),
    CONSTRAINT realisasis_status_check CHECK (((status)::text = ANY (ARRAY[('PENDING_APPROVAL'::character varying)::text, ('APPROVED'::character varying)::text, ('FAILED'::character varying)::text, ('SUPERSEDED'::character varying)::text]))),
    CONSTRAINT realisasis_variance_status_check CHECK (((variance_status)::text = ANY (ARRAY[('WITHIN_CEILING'::character varying)::text, ('ESCALATED'::character varying)::text])))
);


ALTER TABLE public.realisasis OWNER TO postgres;

--
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    name character varying(50) NOT NULL
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO postgres;

--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: service_event_parts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.service_event_parts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    service_event_id uuid,
    part_id uuid,
    quantity integer,
    cost numeric(12,2)
);


ALTER TABLE public.service_event_parts OWNER TO postgres;

--
-- Name: service_events; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.service_events (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    airsoft_unit_id uuid,
    technician_id uuid,
    status public.service_status_enum DEFAULT 'OPEN'::public.service_status_enum,
    description text,
    cost numeric(12,2),
    service_date date,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp(6) without time zone,
    action_taken text,
    event_type character varying(255) NOT NULL,
    issue text,
    next_check_date date,
    notes text,
    work_order_id uuid,
    CONSTRAINT service_events_event_type_check CHECK (((event_type)::text = ANY (ARRAY[('MAINTENANCE'::character varying)::text, ('REPAIR'::character varying)::text, ('UPGRADE'::character varying)::text])))
);


ALTER TABLE public.service_events OWNER TO postgres;

--
-- Name: stock_adjustment_status_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_adjustment_status_history (
    id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    new_status character varying(255) NOT NULL,
    previous_status character varying(255),
    reason text,
    changed_by uuid,
    stock_adjustment_id uuid NOT NULL,
    CONSTRAINT stock_adjustment_status_history_new_status_check CHECK (((new_status)::text = ANY (ARRAY[('PENDING'::character varying)::text, ('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text]))),
    CONSTRAINT stock_adjustment_status_history_previous_status_check CHECK (((previous_status)::text = ANY (ARRAY[('PENDING'::character varying)::text, ('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text])))
);


ALTER TABLE public.stock_adjustment_status_history OWNER TO postgres;

--
-- Name: stock_adjustments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_adjustments (
    id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    quantity integer NOT NULL,
    reason text,
    status character varying(255) NOT NULL,
    part_id uuid NOT NULL,
    requested_by uuid,
    tenant_id uuid NOT NULL,
    self_approved boolean DEFAULT false NOT NULL,
    CONSTRAINT stock_adjustments_status_check CHECK (((status)::text = ANY (ARRAY[('PENDING'::character varying)::text, ('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text])))
);


ALTER TABLE public.stock_adjustments OWNER TO postgres;

--
-- Name: stock_movements; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_movements (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    part_id uuid,
    movement_type character varying(255),
    quantity integer NOT NULL,
    reference_type character varying(255),
    reference_id uuid,
    created_at timestamp without time zone DEFAULT now(),
    before_stock integer DEFAULT 0 NOT NULL,
    after_stock integer DEFAULT 0 NOT NULL,
    notes text,
    actor_id uuid
);


ALTER TABLE public.stock_movements OWNER TO postgres;

--
-- Name: suppliers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.suppliers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(255) NOT NULL,
    contact character varying(255),
    created_at timestamp without time zone DEFAULT now(),
    tenant_id uuid NOT NULL,
    franchise_centre boolean DEFAULT false NOT NULL
);


ALTER TABLE public.suppliers OWNER TO postgres;

--
-- Name: tenants; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tenants (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(255) NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp(6) without time zone,
    code character varying(255) NOT NULL,
    active boolean DEFAULT true NOT NULL,
    parent_id uuid,
    monthly_purchase_budget numeric(38,2),
    CONSTRAINT tenants_monthly_purchase_budget_check CHECK ((monthly_purchase_budget >= (0)::numeric))
);


ALTER TABLE public.tenants OWNER TO postgres;

--
-- Name: uploads; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.uploads (
    id uuid NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    tenant_id uuid NOT NULL,
    uploaded_by uuid NOT NULL,
    purpose character varying(50) NOT NULL,
    object_key character varying(255) NOT NULL,
    content_type character varying(100) NOT NULL,
    size_bytes bigint NOT NULL,
    attached_type character varying(50),
    attached_id uuid,
    attached_at timestamp(6) without time zone
);


ALTER TABLE public.uploads OWNER TO postgres;

--
-- Name: user_profiles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_profiles (
    user_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    full_name text,
    is_hq boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.user_profiles OWNER TO postgres;

--
-- Name: user_roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_roles (
    user_id uuid NOT NULL,
    role_id integer NOT NULL
);


ALTER TABLE public.user_roles OWNER TO postgres;

--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    email character varying(255) NOT NULL,
    password_hash character varying(255) NOT NULL,
    full_name character varying(255),
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp(6) without time zone,
    role character varying(255) NOT NULL,
    tenant_id uuid NOT NULL,
    scope character varying(255),
    active boolean DEFAULT true NOT NULL,
    deactivated_at timestamp(6) without time zone,
    deactivated_by uuid,
    deactivation_reason character varying(500),
    must_change_password boolean DEFAULT false NOT NULL,
    password_changed_at timestamp(6) without time zone,
    CONSTRAINT users_scope_check CHECK (((scope)::text = ANY (ARRAY[('SUPERVISOR'::character varying)::text, ('MANAGER'::character varying)::text, ('OWNER'::character varying)::text, ('PRINCIPAL'::character varying)::text])))
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: work_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.work_orders (
    id uuid NOT NULL,
    completed_date date,
    created_at timestamp(6) without time zone,
    description text,
    priority character varying(255),
    status character varying(255),
    target_date date,
    title character varying(255),
    updated_at timestamp(6) without time zone,
    airsoft_unit_id uuid,
    assigned_technician_id uuid,
    tenant_id uuid,
    assigned_at timestamp(6) without time zone,
    completed_at timestamp(6) without time zone,
    started_at timestamp(6) without time zone,
    airsoft_unit_part_id uuid,
    maintenance_schedule_id uuid,
    CONSTRAINT work_orders_priority_check CHECK (((priority)::text = ANY (ARRAY[('LOW'::character varying)::text, ('MEDIUM'::character varying)::text, ('HIGH'::character varying)::text, ('CRITICAL'::character varying)::text]))),
    CONSTRAINT work_orders_status_check CHECK (((status)::text = ANY (ARRAY[('OPEN'::character varying)::text, ('ASSIGNED'::character varying)::text, ('IN_PROGRESS'::character varying)::text, ('WAITING_PARTS'::character varying)::text, ('COMPLETED'::character varying)::text, ('CANCELLED'::character varying)::text])))
);


ALTER TABLE public.work_orders OWNER TO postgres;

--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Data for Name: airsoft_models; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.airsoft_models (id, name, brand, created_at) FROM stdin;
\.


--
-- Data for Name: airsoft_unit_parts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.airsoft_unit_parts (id, created_at, installed_date, notes, removed_date, status, updated_at, airsoft_unit_id, part_id, tenant_id, condition, technician_assessment) FROM stdin;
deefe985-bbd6-4bed-80ed-f7a963239e28	2026-05-16 19:50:36.576292	2026-05-16	Initial installation	2026-05-20	REMOVED	2026-05-20 16:07:54.795163	30273c0e-40b9-4cbe-af69-0943fa3e70ec	6da6cf1c-a8d0-40be-9d86-c5edec443670	a720623c-28d9-4d6b-b06b-059397718d18	WORN	HOP up rubber worn out after heavy milsim usage
9d9ee04e-d84a-4e85-99a6-26137dc5fa81	2026-05-20 16:07:54.827231	2026-05-20	Replaced during scheduled maintenance	\N	INSTALLED	2026-05-28 20:55:39.838441	30273c0e-40b9-4cbe-af69-0943fa3e70ec	691ffd3c-ba81-41fa-ba3e-705f00512c2e	a720623c-28d9-4d6b-b06b-059397718d18	WORN	Still usable but replacement recommended soon
66b79322-2b0a-4b9c-842a-4a60ecd23547	2026-05-16 19:50:08.762209	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	42af7a38-00f7-4803-987d-b593d8eed52e	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
57714a20-b26c-446d-9531-9f775f8742e8	2026-05-16 19:51:37.912448	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	8a2d4326-c54e-4d9d-bff0-7423d9bf3597	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
df35d860-ee67-47cb-9c8c-797ac2a0fd97	2026-06-15 20:31:41.132856	2026-06-15	TEST installation	\N	INSTALLED	\N	2d994854-913e-4dcf-b836-f03c846a86aa	24ba1d61-9bd6-47c0-96f9-fe24f92a2b9b	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
fb60e2f0-1c34-48e5-a3b5-3c5d8667bcab	2026-06-18 15:53:27.649851	2026-06-18	Installed replacement cylinder head	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	9f32205b-f64f-443c-b15f-8388614d387f	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
d92b4a2f-f53f-4967-b668-1be4bbaf1865	2026-05-16 19:52:44.809814	2026-05-16	Initial installation	2026-06-18	REMOVED	2026-06-18 15:53:27.666088	30273c0e-40b9-4cbe-af69-0943fa3e70ec	9f32205b-f64f-443c-b15f-8388614d387f	a720623c-28d9-4d6b-b06b-059397718d18	FAILED	Part unsafe for operation
632b55cf-5099-4216-b489-c50768003e1b	2026-05-16 19:54:42.787971	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	80517433-57e1-4b4f-8dc1-218232e1d807	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
b54f7a58-6517-4992-8c87-415f158a6999	2026-05-16 19:55:01.720935	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	567330fb-5b64-4d3c-b818-a4819e541204	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
8959e2de-04e6-4443-846f-a140aa281a2d	2026-05-16 19:55:22.822111	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	87b10bd9-c598-4a93-9ba3-0800b72d1f77	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
434dc31a-d1de-4ab6-ab31-7fc18b70abde	2026-05-16 19:55:43.14647	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	9c7b633b-5918-41e8-a29b-a7131129fad2	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
cd78ee2a-10e0-4ca6-af61-004e230bffd0	2026-05-16 19:56:08.553833	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	9adfb219-3f23-4377-bddb-844d54977fe7	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
8309a148-6e0d-4464-bd61-659d7b9bc4eb	2026-05-16 19:56:27.453932	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	a17282cf-e43d-4f5e-ae99-a3cda6a0c832	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
c9d7529f-f8cd-4977-ac6d-93490b0bff70	2026-05-16 19:56:50.378592	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	60c1fb01-765a-442e-b315-4ceeb2e0b777	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
a47e5c57-9052-41cb-8c84-c777d3cdff1f	2026-05-16 19:57:10.71844	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	f6b11de1-df0d-4d08-a29d-bb3585d24da0	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
36b184c9-7829-41b8-929b-bfc1336480e2	2026-05-16 19:57:30.635841	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	edf73423-d3de-4e78-be28-2da4dac6c2ea	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
bcd813f5-f200-4abd-9c22-e02449114f56	2026-05-16 19:57:52.086235	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	ba950c28-9454-4f64-9797-62cbe560009c	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
2efd6043-b030-41de-8399-88c31ba3aac9	2026-05-16 19:58:09.093338	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	a5da2586-ced7-4017-a1ad-ac561e9efe0e	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
5e9f527e-0fff-42d3-a765-04b8ad902f8c	2026-07-02 12:07:14.773377	2026-07-02	Change spareparts	\N	INSTALLED	\N	2d994854-913e-4dcf-b836-f03c846a86aa	8a0f9d15-2674-4470-9384-e1f8694af039	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
106d05ae-6740-4bb1-9113-f547f978fe6f	2026-05-16 19:53:40.384579	2026-05-16	Initial installation	\N	INSTALLED	2026-06-03 11:22:29.529411	30273c0e-40b9-4cbe-af69-0943fa3e70ec	f8b74d56-f200-4000-b7b2-54758460d3b2	a720623c-28d9-4d6b-b06b-059397718d18	FAILED	Part is failing
63ba8324-07dc-4116-aed8-efa55fcd9108	2026-05-16 19:52:21.665569	2026-05-16	Initial installation	\N	INSTALLED	2026-06-04 15:57:55.670494	30273c0e-40b9-4cbe-af69-0943fa3e70ec	30c816b0-6944-4652-a127-a72a8341b52f	a720623c-28d9-4d6b-b06b-059397718d18	FAILED	Unsafe for operation
69afa710-cd63-40a5-95f3-49c999dbdd5b	2026-06-10 14:20:15.946224	2026-06-10	Installed upgraded replacement shell	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	8f56faea-f30f-4458-9bbb-d623d518665c	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
9b613960-2711-48d0-859c-73ca364fe4c4	2026-05-16 19:51:59.816242	2026-05-16	Initial installation	2026-06-10	REMOVED	2026-06-10 14:20:15.968219	30273c0e-40b9-4cbe-af69-0943fa3e70ec	8f56faea-f30f-4458-9bbb-d623d518665c	a720623c-28d9-4d6b-b06b-059397718d18	FAILED	Part unsafe for operation
2e37f8ac-4fb8-40a3-8f41-df3064c9076f	2026-07-03 00:20:00.57103	2026-07-03	Installed replacement Piston Head with the flat type. Most of the Mushroom type had that spacer problem	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	8a0f9d15-2674-4470-9384-e1f8694af039	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
cd5e9f20-d66e-4b12-9d3d-88f5cb635283	2026-05-16 19:54:23.718032	2026-05-16	Initial installation	2026-07-03	REMOVED	2026-07-03 00:20:00.59629	30273c0e-40b9-4cbe-af69-0943fa3e70ec	578402c0-463a-4716-9368-69b324c3eb9f	a720623c-28d9-4d6b-b06b-059397718d18	FAILED	Part unsafe for operation
6ff87d93-acaa-4d26-a2f7-97a50af8e0b1	2026-05-16 19:49:18.911062	2026-05-16	Initial installation	\N	INSTALLED	\N	30273c0e-40b9-4cbe-af69-0943fa3e70ec	1d1f6fdf-43cb-4fd6-bc2e-5a9d8991100c	a720623c-28d9-4d6b-b06b-059397718d18	GOOD	\N
94c49f48-c205-46b0-85c7-7fe8833eddff	2026-12-24 18:40:41.821748	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	2a831d81-751d-4ef9-aaa7-71f9292b8d3c	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
977799d9-dfae-4dd5-88c8-eb880e70c034	2026-12-24 18:40:42.122877	2026-07-01	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	316d0ebc-df6e-44d7-b6e3-261d8e364d95	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
f19d95c2-3507-4aa4-a03c-e713319610bb	2026-12-24 18:40:42.30872	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	f0d2ddd5-790d-4465-a6a4-b9e5072a94e5	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
25787953-abbb-4277-a903-3179e8e5349d	2026-12-24 18:40:42.443275	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	899b83ed-280f-42c1-a187-5cbcbb446d1f	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
00c812ad-840d-44d2-8517-728569cfe295	2026-12-24 18:40:42.579908	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	b407fe51-1476-4d07-a3a4-9a7699e8213d	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
f0c10aeb-f6aa-4202-91c3-2e20a1762158	2026-12-24 18:40:42.709557	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	8d21a2c6-46b3-44a4-a6a6-fdbe1c2f9ab9	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
d8687d4b-eb7a-49bd-a62e-1215aac4b8fe	2026-12-24 18:40:42.832504	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	a72072db-6228-40d6-801f-6027fb881a0f	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
5ef430b0-55c7-4077-9235-90d08eaf3e01	2026-12-24 18:40:42.984916	2026-08-10	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	3c3ae84c-1244-4c50-859d-a95d4b2bd8f1	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
0227f4e4-425e-48c2-af5a-83a08487f7d5	2026-12-24 18:40:43.100245	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	7c9474cb-9093-436d-aa54-ef6ab80fdd64	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
672ab5f2-581b-44e0-b3b4-88a55f16bfba	2026-12-24 18:40:43.203849	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	41cb650f-30ee-4ce2-b7ac-7a884ef13408	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
44a82f90-34bb-4326-8c32-3d6ac17e0ec3	2026-12-24 18:40:43.301482	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	0d8a6332-6360-4f85-8a9f-cc95f874a536	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
cb7304fe-8887-4b4c-9744-86692c1d51f8	2026-12-24 18:40:43.414513	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	8d1858a6-5e73-4a8c-becd-f5fd383b0752	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
b42f05b4-374e-4b63-8112-dbc93a41085f	2026-12-24 18:40:43.516373	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	e117fd96-79fb-4494-94bb-ad4eea0e7750	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
441fceed-db8c-4afd-b74b-9ff5d8233659	2026-12-24 18:40:43.577392	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	5bff00be-85a1-436c-b61d-16c5d2a04e0e	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
d0c8c9ac-c988-49f6-a930-a4283730c9c8	2026-12-24 18:40:43.642924	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	e614540b-70ba-4ebf-b60a-120368ff1fa7	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
3100525c-4071-46a5-bf9d-9495fe501c3b	2026-12-24 18:40:43.707877	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	7fa52d41-42d2-499c-86fc-1e82e6533ecb	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
087870ec-e005-43a7-b00e-854177c43243	2026-12-24 18:40:43.767547	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	d4b90842-1f73-49b6-a5d8-a14c0b70f6e7	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
fae951b8-324f-431b-86ff-146878253c6b	2026-12-24 18:40:43.824445	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	5c18cbb6-b128-477a-9b60-f031c5dfb12f	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
c60eb93e-cdea-4926-a7eb-e0ac76943fbf	2026-12-24 18:40:43.882133	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	00cd255a-ecc3-4c44-ac18-32e164e57751	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
a8729b4c-b000-4194-8051-aae4751b4aa9	2026-12-24 18:40:43.937725	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	0f9ae974-a71e-4753-aa68-35169233aa34	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
6218c723-4db7-4fa9-9e7b-8100e4aaed3e	2026-12-24 18:40:43.995186	2026-09-15	Test data (fitted date made up)	\N	INSTALLED	\N	fe6ed57c-af2a-48f0-bc06-18727de01630	33e5f95d-634b-4a47-869f-ac13b553e084	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N
\.


--
-- Data for Name: airsoft_units; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.airsoft_units (id, tenant_id, model_id, serial_number, status, purchase_date, created_at, updated_at, brand, model, name, notes, type, health_score, operational_severity) FROM stdin;
30273c0e-40b9-4cbe-af69-0943fa3e70ec	a720623c-28d9-4d6b-b06b-059397718d18	\N	JBR1209C	MAINTENANCE	2026-05-07	2026-05-13 18:37:46.755383	2026-07-03 00:20:00.664406	King Arms	AK 47 classic	AK 47 AEG	Primary rental rifle	AEG	83	CRITICAL
2d994854-913e-4dcf-b836-f03c846a86aa	a720623c-28d9-4d6b-b06b-059397718d18	\N	JBR9999	ACTIVE	2026-06-15	2026-06-15 20:28:45.13544	2026-06-15 20:28:45.13544	King Arms	AK TESTING	AK TESTING	TESTING DATA	AEG	100	\N
fe6ed57c-af2a-48f0-bc06-18727de01630	a720623c-28d9-4d6b-b06b-059397718d18	\N	MKM00227	ACTIVE	2025-06-01	2026-12-24 18:40:29.117053	2026-12-24 18:40:29.117053	KJW	KP-05	KJW Hi-Capa	Test unit, parts from the product owner's photos	GBB	100	\N
\.


--
-- Data for Name: barcode_allocations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.barcode_allocations (id, created_at, updated_at, device_id, pad_width, prefix, range_end, range_start, issued_to, tenant_id) FROM stdin;
882e7ffe-dbfc-4c85-bef6-557b2dd23ee3	2026-07-27 14:51:53.8656	2026-07-27 14:51:53.8656	device-A	10	OFF-	500	1	8118bfca-0404-44e0-984b-36653ec6557c	a720623c-28d9-4d6b-b06b-059397718d18
0f4bd9c0-102b-460c-b126-b407f6adbef7	2026-07-27 14:51:54.251291	2026-07-27 14:51:54.251291	device-B	10	OFF-	520	501	8118bfca-0404-44e0-984b-36653ec6557c	a720623c-28d9-4d6b-b06b-059397718d18
8ee9a235-519b-4149-b80d-a2ffef4f1c12	2026-07-28 12:08:18.015205	2026-07-28 12:08:18.015205	concurrent-device-1	10	OFF-	620	521	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
19c6d752-00c8-4526-829c-fcf0090bb191	2026-07-28 12:08:18.041615	2026-07-28 12:08:18.041615	concurrent-device-2	10	OFF-	720	621	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
dfcf21a3-ec08-49c4-acbf-284d6be60158	2026-07-28 12:08:18.0577	2026-07-28 12:08:18.0577	concurrent-device-3	10	OFF-	820	721	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
ad47158e-24a4-4e4d-88f4-b4020f0428bc	2026-07-28 12:08:18.113169	2026-07-28 12:08:18.113169	concurrent-device-4	10	OFF-	920	821	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
ee03c0d6-3343-42d3-8503-216e92948131	2026-07-28 12:08:18.16292	2026-07-28 12:08:18.16292	concurrent-device-5	10	OFF-	1020	921	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
af6f4fda-f1eb-4593-bc23-6a16031c5549	2026-07-28 12:08:18.220455	2026-07-28 12:08:18.220455	concurrent-device-6	10	OFF-	1120	1021	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
60fc39cd-1d40-4179-ba6c-d6dba3e33908	2026-07-28 12:08:18.275369	2026-07-28 12:08:18.275369	concurrent-device-7	10	OFF-	1220	1121	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
dbe78a04-54a2-4504-a47b-4adb095300ce	2026-07-28 12:08:18.331509	2026-07-28 12:08:18.331509	concurrent-device-8	10	OFF-	1320	1221	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
38b6df1e-2bfb-49a9-90a4-8c84364c693b	2026-07-28 12:08:18.39094	2026-07-28 12:08:18.39094	concurrent-device-9	10	OFF-	1420	1321	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
0443ddff-757d-46ff-8ff7-9efaf1990c4d	2026-07-28 12:08:18.443303	2026-07-28 12:08:18.443303	concurrent-device-10	10	OFF-	1520	1421	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
\.


--
-- Data for Name: barcode_counters; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.barcode_counters (id, last_value) FROM stdin;
1	1520
\.


--
-- Data for Name: expenses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.expenses (id, tenant_id, description, amount, expense_date, category, paid_by, status, created_by, created_at, voided_by, voided_at, void_reason, reimbursement_status, reimbursed_by, reimbursed_at, reimbursement_method, reimbursement_reference, reimbursement_undo_reason) FROM stdin;
\.


--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	1	<< Flyway Baseline >>	BASELINE	<< Flyway Baseline >>	\N	postgres	2026-08-11 01:07:18.146439	0	t
2	2	seed default tenant	SQL	V2__seed_default_tenant.sql	-2021719230	postgres	2026-08-29 18:42:46.153367	0	t
3	3	procurement notifications and authorized history	SQL	V3__procurement_notifications_and_authorized_history.sql	-75797713	postgres	2026-10-14 11:10:56.525112	72	t
4	4	uploads	SQL	V4__uploads.sql	1336399594	postgres	2026-10-21 15:41:11.963955	126	t
5	5	notification pr cancelled	SQL	V5__notification_pr_cancelled.sql	-1602125302	postgres	2026-10-21 16:06:51.129207	38	t
6	6	reimbursement payment	SQL	V6__reimbursement_payment.sql	1537279241	postgres	2026-10-21 16:15:36.296975	46	t
7	7	po creator and self received	SQL	V7__po_creator_and_self_received.sql	279677224	postgres	2026-10-22 12:00:30.246047	79	t
8	8	hq bandung and catalog	SQL	V8__hq_bandung_and_catalog.sql	1860357914	postgres	2026-10-22 12:14:41.899899	174	t
9	9	store monthly budget	SQL	V9__store_monthly_budget.sql	-1386079065	postgres	2026-10-22 12:34:53.87341	64	t
10	10	history automatic trigger	SQL	V10__history_automatic_trigger.sql	-195195744	postgres	2026-10-22 12:47:30.581744	217	t
11	11	hq super admin	SQL	V11__hq_super_admin.sql	-1082342205	postgres	2026-10-22 18:44:40.175884	64	t
12	12	expenses	SQL	V12__expenses.sql	213701077	postgres	2026-10-23 15:54:20.491221	168	t
13	13	stock adjustment self approval	SQL	V13__stock_adjustment_self_approval.sql	137348212	postgres	2026-10-23 16:06:55.479638	59	t
14	14	stock movement actor	SQL	V14__stock_movement_actor.sql	2087894656	postgres	2026-10-23 18:29:16.139751	72	t
15	15	hq price	SQL	V15__hq_price.sql	1587277709	postgres	2026-10-23 22:40:15.679999	51	t
16	16	one category list	SQL	V16__one_category_list.sql	-1842429459	postgres	2026-10-30 00:13:52.088024	186	t
17	17	user active	SQL	V17__user_active.sql	-1351866474	postgres	2026-10-30 08:36:25.52157	71	t
18	18	password reset	SQL	V18__password_reset.sql	587879510	postgres	2026-10-30 11:55:01.833361	79	t
\.


--
-- Data for Name: goods_receipt_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.goods_receipt_items (id, receipt_id, part_id, quantity, realisasi_item_id) FROM stdin;
c6a3e69c-e9f9-4ea6-a4b1-deec746508b0	8cce1259-aca4-4f2e-afde-6953f756626c	60c1fb01-765a-442e-b315-4ceeb2e0b777	10	\N
4a3d8341-e146-42db-8908-a4d4e12c79a1	81a85975-08cd-4efa-befd-611a2d7ea876	60c1fb01-765a-442e-b315-4ceeb2e0b777	3	251fce59-19f7-471d-8963-88681cbd03dd
f3f5f0eb-d500-4b71-82a4-59c8b3839f08	4048cc8b-5505-4d53-9598-02c05b889736	60c1fb01-765a-442e-b315-4ceeb2e0b777	2	413edbbd-a60f-4e4a-9b33-f8f901b93d7f
d77bd558-deb5-4485-bd4d-2995ba8b82af	05cd06f2-7172-4860-a496-d1224fe77b6a	60c1fb01-765a-442e-b315-4ceeb2e0b777	1	ae89f761-161d-4cce-9e8a-65674076ab5d
ec4b3e62-59cf-4017-85ac-60fe8c742ab2	17b09ecd-30c1-44c4-a864-5cbddbf9e722	42af7a38-00f7-4803-987d-b593d8eed52e	6	80208857-7dcb-4bab-86f9-4f96928ab961
57eb5f85-8347-43a8-8988-f6414535ff35	470a76f2-965e-42ef-b6fa-739f46debeda	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	6	fdbd7b90-8d84-4e71-8fee-ef7ad72997e8
\.


--
-- Data for Name: goods_receipts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.goods_receipts (id, tenant_id, po_id, received_by, received_date, notes, realisasi_id, self_received) FROM stdin;
8cce1259-aca4-4f2e-afde-6953f756626c	a720623c-28d9-4d6b-b06b-059397718d18	6e3ed986-6464-4df5-8a34-54cf4f61c81f	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	2026-07-22 17:13:28.873306	Delivered in good condition	\N	f
81a85975-08cd-4efa-befd-611a2d7ea876	a720623c-28d9-4d6b-b06b-059397718d18	\N	d0a4f811-81ce-4342-9366-0245635b41ab	2026-07-27 16:45:08.829458	\N	5247421a-8533-4ee3-9f12-368603aa4d92	f
4048cc8b-5505-4d53-9598-02c05b889736	a720623c-28d9-4d6b-b06b-059397718d18	\N	d0a4f811-81ce-4342-9366-0245635b41ab	2026-07-28 12:30:39.090468	\N	6d617d66-18ca-4554-82b3-27f326b3d85b	f
05cd06f2-7172-4860-a496-d1224fe77b6a	a720623c-28d9-4d6b-b06b-059397718d18	\N	d0a4f811-81ce-4342-9366-0245635b41ab	2026-07-28 13:48:01.624935	\N	13974068-5861-4ef6-80d3-22f3c794e8fe	f
17b09ecd-30c1-44c4-a864-5cbddbf9e722	a720623c-28d9-4d6b-b06b-059397718d18	\N	f214a3fd-8a02-4999-b8c1-f77ae229479f	2026-07-28 15:46:44.283306	\N	98a97fcb-68da-40a8-aff2-248890e1a91a	f
470a76f2-965e-42ef-b6fa-739f46debeda	a720623c-28d9-4d6b-b06b-059397718d18	\N	f61772db-2411-4c27-8424-00eb883ad1c5	2026-07-29 03:14:38.750172	\N	3f247932-6b0a-4344-a242-44f39e2696bf	f
\.


--
-- Data for Name: maintenance_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.maintenance_rule (id, tenant_id, health_threshold, max_worn_parts, max_refurbished_parts, max_removed_parts, maintenance_interval_days, low_stock_multiplier, part_end_of_life_warning_days, minimum_health_for_operation, auto_create_work_order, created_at, updated_at, burn_rate_min_events, burn_rate_min_observation_days, burn_rate_window_days, days_of_cover_target) FROM stdin;
978df87c-0282-4b8d-ab69-a8f42411597a	a720623c-28d9-4d6b-b06b-059397718d18	50	2	3	5	90	1.00	30	60	t	2026-07-06 19:23:20.177555	2026-07-06 19:23:20.177555	\N	\N	\N	\N
\.


--
-- Data for Name: maintenance_schedules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.maintenance_schedules (id, active, auto_generate_work_order, created_at, description, interval_days, last_maintenance_date, next_due_date, title, updated_at, airsoft_unit_id, tenant_id) FROM stdin;
579227cf-47bf-4fab-bd7b-7b3e956eb25c	t	t	2026-06-24 16:11:42.539069	Routine inspection of gearbox and compression system	30	2026-06-26	2026-07-26	Monthly Inspection	2026-06-26 14:52:21.298089	30273c0e-40b9-4cbe-af69-0943fa3e70ec	a720623c-28d9-4d6b-b06b-059397718d18
\.


--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notifications (id, created_at, updated_at, message, read, read_at, reference_id, reference_type, title, type, recipient_user_id, tenant_id) FROM stdin;
7426bd55-b59e-40f2-b284-b32ebe565d29	2026-07-27 16:38:07.552788	2026-07-27 16:38:07.552788	New purchase request submitted by Field PIC at Blitz Tactical	f	\N	77819b5e-68e4-4f37-bc7f-307275246778	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
88f85458-3198-4c69-80ec-d32b8ad3797d	2026-07-27 16:38:08.256851	2026-07-27 16:38:08.256851	New purchase request submitted by Field PIC at Blitz Tactical	f	\N	2d23c808-971f-4666-b662-b9e0431b937f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
aa8f1f5f-9c0b-45aa-8e0e-3e7bb88de466	2026-07-27 16:38:08.827292	2026-07-27 16:38:08.827292	New purchase request submitted by Field PIC at Blitz Tactical	f	\N	e48a3aa2-4435-44ea-918d-45f87b288df9	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
be579925-8758-4302-b2e2-98e05dd7e4e4	2026-07-27 16:44:02.514532	2026-07-27 16:44:02.514532	Realisasi A2-ESCALATED exceeds its PRA ceiling and needs approval	f	\N	00b03b33-3eb4-41b2-9cf4-a26ec9fdbe88	REALISASI	Realisasi Pembelian Exceeds Authorization Ceiling	REALISASI_ESCALATED	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
10a33cf0-885c-4347-9d66-843c45c6000b	2026-07-27 16:44:46.638197	2026-07-27 16:44:46.638197	Realisasi B2-WILL-FAIL exceeds its PRA ceiling and needs approval	f	\N	9aa060e9-7da2-4b7c-bcf9-727829ae4702	REALISASI	Realisasi Pembelian Exceeds Authorization Ceiling	REALISASI_ESCALATED	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
9bed5dc9-b76e-499d-a351-2ea45a364374	2026-07-28 15:46:41.197405	2026-07-28 15:46:41.197405	New purchase request submitted by Conv Creator2 at Blitz Tactical	f	\N	6ccb5178-c123-4808-8af8-3f8761cf8c33	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
edad679e-6d86-418e-b1df-da4494cf7b69	2026-07-28 15:46:41.197405	2026-07-28 15:46:41.197405	New purchase request submitted by Conv Creator2 at Blitz Tactical	f	\N	6ccb5178-c123-4808-8af8-3f8761cf8c33	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	b21f5996-8310-41f8-8d9e-e111e4cd5d43	a720623c-28d9-4d6b-b06b-059397718d18
ded740fc-1c5b-4d04-a29d-45fe10f4891d	2026-07-28 15:46:41.197405	2026-07-28 15:46:41.197405	New purchase request submitted by Conv Creator2 at Blitz Tactical	f	\N	6ccb5178-c123-4808-8af8-3f8761cf8c33	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	134b31e0-b277-4bfc-b810-5614f4773684	a720623c-28d9-4d6b-b06b-059397718d18
aa0a90a9-05ce-4aba-b74e-6a38d4f2a835	2026-07-29 03:14:36.759506	2026-07-29 03:14:36.759506	New purchase request submitted by Case9 Creator at Blitz Tactical	f	\N	6dcea281-438e-4872-9287-52336754dc54	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
d18ad836-0cf0-4328-b41a-fc5ef309be44	2026-07-29 03:14:36.760225	2026-07-29 03:14:36.760225	New purchase request submitted by Case9 Creator at Blitz Tactical	f	\N	6dcea281-438e-4872-9287-52336754dc54	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	b21f5996-8310-41f8-8d9e-e111e4cd5d43	a720623c-28d9-4d6b-b06b-059397718d18
3249421d-a82a-48bb-8777-47b1e8fc8ae6	2026-07-29 03:14:36.760225	2026-07-29 03:14:36.760225	New purchase request submitted by Case9 Creator at Blitz Tactical	f	\N	6dcea281-438e-4872-9287-52336754dc54	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	134b31e0-b277-4bfc-b810-5614f4773684	a720623c-28d9-4d6b-b06b-059397718d18
d26219f1-9cd9-45df-8298-24377920fc39	2026-07-29 03:14:36.760225	2026-07-29 03:14:36.760225	New purchase request submitted by Case9 Creator at Blitz Tactical	f	\N	6dcea281-438e-4872-9287-52336754dc54	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	1af5b908-3a5b-4e98-a2e3-a382bf204c89	a720623c-28d9-4d6b-b06b-059397718d18
04a6da2c-a584-4793-b473-283424642281	2026-07-29 03:15:06.096148	2026-07-29 03:15:06.096148	Case9 Gas ConvFactor has dropped to or below its minimum stock level	f	\N	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	PART	Low Stock	LOW_STOCK	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
c7439d7b-1f14-42b4-9060-94313127ecb4	2026-07-29 03:15:06.096148	2026-07-29 03:15:06.096148	Case9 Gas ConvFactor has dropped to or below its minimum stock level	f	\N	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	PART	Low Stock	LOW_STOCK	b21f5996-8310-41f8-8d9e-e111e4cd5d43	a720623c-28d9-4d6b-b06b-059397718d18
e16e7367-00c0-4af9-b5ca-a5588421aef5	2026-07-29 03:15:06.096148	2026-07-29 03:15:06.096148	Case9 Gas ConvFactor has dropped to or below its minimum stock level	f	\N	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	PART	Low Stock	LOW_STOCK	134b31e0-b277-4bfc-b810-5614f4773684	a720623c-28d9-4d6b-b06b-059397718d18
68d0b9da-72d5-40ae-9ac5-37b1199be216	2026-07-29 03:15:06.096148	2026-07-29 03:15:06.096148	Case9 Gas ConvFactor has dropped to or below its minimum stock level	f	\N	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	PART	Low Stock	LOW_STOCK	1af5b908-3a5b-4e98-a2e3-a382bf204c89	a720623c-28d9-4d6b-b06b-059397718d18
f31467e2-ef4a-4886-ae74-ef5c2f527616	2026-07-29 03:15:06.096148	2026-11-14 14:49:14.233516	Case9 Gas ConvFactor has dropped to or below its minimum stock level	t	2026-11-14 14:49:14.219717	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	PART	Low Stock	LOW_STOCK	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
13c78b42-c448-41e2-a338-06c0e1b5ae2b	2026-07-27 16:38:07.548777	2026-11-14 14:49:15.715416	New purchase request submitted by Field PIC at Blitz Tactical	t	2026-11-14 14:49:15.715416	77819b5e-68e4-4f37-bc7f-307275246778	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
b55a500e-265a-418b-8cee-e11c48115e9b	2026-07-27 16:38:08.256851	2026-11-14 14:49:15.715416	New purchase request submitted by Field PIC at Blitz Tactical	t	2026-11-14 14:49:15.715416	2d23c808-971f-4666-b662-b9e0431b937f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
1222b8e1-10dc-4810-abd6-3c132e026943	2026-07-27 16:38:08.827292	2026-11-14 14:49:15.715416	New purchase request submitted by Field PIC at Blitz Tactical	t	2026-11-14 14:49:15.715416	e48a3aa2-4435-44ea-918d-45f87b288df9	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
4d79ed3a-ceb5-43c9-889b-5c589ce4716f	2026-07-27 16:44:02.513529	2026-11-14 14:49:15.715416	Realisasi A2-ESCALATED exceeds its PRA ceiling and needs approval	t	2026-11-14 14:49:15.715416	00b03b33-3eb4-41b2-9cf4-a26ec9fdbe88	REALISASI	Realisasi Pembelian Exceeds Authorization Ceiling	REALISASI_ESCALATED	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
110f78ca-a018-444b-ab3e-a28a9747ac5d	2026-07-27 16:44:46.638197	2026-11-14 14:49:15.715416	Realisasi B2-WILL-FAIL exceeds its PRA ceiling and needs approval	t	2026-11-14 14:49:15.715416	9aa060e9-7da2-4b7c-bcf9-727829ae4702	REALISASI	Realisasi Pembelian Exceeds Authorization Ceiling	REALISASI_ESCALATED	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
82697678-4229-4cd0-bcae-b65e220da8e8	2026-07-28 15:46:41.193322	2026-11-14 14:49:15.715416	New purchase request submitted by Conv Creator2 at Blitz Tactical	t	2026-11-14 14:49:15.715416	6ccb5178-c123-4808-8af8-3f8761cf8c33	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
8d672955-d181-4f66-a9b7-6b7c0a0d956c	2026-07-29 03:14:36.757949	2026-11-14 14:49:15.715416	New purchase request submitted by Case9 Creator at Blitz Tactical	t	2026-11-14 14:49:15.715416	6dcea281-438e-4872-9287-52336754dc54	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
c2e5b992-00f3-4ff6-baed-a097356fa3c8	2026-11-15 17:51:20.059817	2026-11-15 17:51:20.059817	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
945f80fe-e62a-4223-bf9e-aad3afa8fcb1	2026-11-15 17:51:20.062936	2026-11-15 17:51:20.062936	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	b21f5996-8310-41f8-8d9e-e111e4cd5d43	a720623c-28d9-4d6b-b06b-059397718d18
ed64c02d-893c-4d08-9c94-2129d2f80474	2026-11-15 17:51:20.062936	2026-11-15 17:51:20.062936	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	134b31e0-b277-4bfc-b810-5614f4773684	a720623c-28d9-4d6b-b06b-059397718d18
6d68d73c-52dd-42d5-97e9-b5ddeef155d3	2026-11-15 17:51:20.062936	2026-11-15 17:51:20.062936	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	1af5b908-3a5b-4e98-a2e3-a382bf204c89	a720623c-28d9-4d6b-b06b-059397718d18
f8e2be22-0d32-4117-96b3-04bea37428f9	2026-11-15 17:51:20.062936	2026-11-15 17:51:20.062936	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	5bbd7fac-66d3-47ad-97f8-11d5b27ec56e	a720623c-28d9-4d6b-b06b-059397718d18
b25c580d-cab0-44e3-8e3a-2a5c21a40089	2026-11-15 17:51:20.062936	2026-11-15 17:51:20.062936	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	59fde712-27d4-4e83-a628-12cdaddc9902	a720623c-28d9-4d6b-b06b-059397718d18
489b4206-2132-4c60-b6a4-269e84196ad6	2026-11-15 17:51:20.062936	2026-11-15 17:51:20.062936	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	da5d7235-c9ff-4b3a-b083-8d12621a9dde	a720623c-28d9-4d6b-b06b-059397718d18
c613287a-2445-4762-b143-d297a10e272b	2026-11-15 17:51:20.062936	2026-11-15 17:51:20.062936	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	a9d8945f-e267-4485-bf36-b94bc37459de	a720623c-28d9-4d6b-b06b-059397718d18
3ef84822-a2b5-4ba2-8389-e712d9d368ad	2026-11-15 17:51:20.062936	2026-11-15 17:51:20.062936	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7fac2dfb-3e74-4b3f-91ec-182a556a4abd	a720623c-28d9-4d6b-b06b-059397718d18
733a8254-8b05-4b9b-a917-4363d4b096e8	2026-11-15 17:51:20.062936	2026-11-15 17:51:20.062936	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	996c4d02-7477-43f8-946c-f28b967524a2	a720623c-28d9-4d6b-b06b-059397718d18
24c67667-d4dd-4c1a-a328-fbae847fb267	2026-11-15 17:51:20.063927	2026-11-15 17:51:20.063927	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	13c043fd-b3ea-4609-b141-cb21490c41df	a720623c-28d9-4d6b-b06b-059397718d18
352de6ce-3c3e-4873-8cad-85679d6f29ff	2026-11-15 17:51:20.063927	2026-11-15 17:51:20.063927	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	9fd276a4-de65-4925-a665-9fc9c567c192	a720623c-28d9-4d6b-b06b-059397718d18
ace8b531-9da7-4167-97f5-8ec485acc48c	2026-11-15 17:51:20.063927	2026-11-15 17:51:20.063927	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	66bf3c79-388f-41fd-b59f-422b8d9ac6af	a720623c-28d9-4d6b-b06b-059397718d18
5542fcf6-570a-440d-8430-32e6a0d21b80	2026-11-15 17:51:20.063927	2026-11-15 17:51:20.063927	New purchase request submitted by Admin at Blitz Tactical	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	fec1ecde-fca0-4e6f-88e7-3b634b7ed630	a720623c-28d9-4d6b-b06b-059397718d18
2c5c07f2-6ccc-4156-b48d-da9e6c6d0197	2026-11-15 17:51:31.020101	2026-11-15 17:51:31.020101	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
f2eaa493-c7e7-4c6e-9d4f-0b236b1fed52	2026-11-15 17:51:31.021152	2026-11-15 17:51:31.021152	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	b21f5996-8310-41f8-8d9e-e111e4cd5d43	a720623c-28d9-4d6b-b06b-059397718d18
b660fd38-a1cf-4847-957c-5df661b976f3	2026-11-15 17:51:31.021152	2026-11-15 17:51:31.021152	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	134b31e0-b277-4bfc-b810-5614f4773684	a720623c-28d9-4d6b-b06b-059397718d18
4d8ef080-890b-4cc3-8e88-a3b0b39312b4	2026-11-15 17:51:31.021152	2026-11-15 17:51:31.021152	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	1af5b908-3a5b-4e98-a2e3-a382bf204c89	a720623c-28d9-4d6b-b06b-059397718d18
ce39d4af-50af-4714-bead-c802c04d3eb4	2026-11-15 17:51:31.021152	2026-11-15 17:51:31.021152	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	5bbd7fac-66d3-47ad-97f8-11d5b27ec56e	a720623c-28d9-4d6b-b06b-059397718d18
17aeda36-17b0-48e1-9584-b91ba1ec38c0	2026-11-15 17:51:31.021152	2026-11-15 17:51:31.021152	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	59fde712-27d4-4e83-a628-12cdaddc9902	a720623c-28d9-4d6b-b06b-059397718d18
268d1e02-aa4b-4d8c-8779-e6a30e3868ee	2026-11-15 17:51:31.021152	2026-11-15 17:51:31.021152	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	da5d7235-c9ff-4b3a-b083-8d12621a9dde	a720623c-28d9-4d6b-b06b-059397718d18
1de5712d-b529-442d-8096-3f13021e57ca	2026-11-15 17:51:31.021152	2026-11-15 17:51:31.021152	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	a9d8945f-e267-4485-bf36-b94bc37459de	a720623c-28d9-4d6b-b06b-059397718d18
bf9b8e9f-d94a-4c64-8153-4c09142379c1	2026-11-15 17:51:31.021152	2026-11-15 17:51:31.021152	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7fac2dfb-3e74-4b3f-91ec-182a556a4abd	a720623c-28d9-4d6b-b06b-059397718d18
a0d4561c-e802-4a17-b259-8065e602b77c	2026-11-15 17:51:31.021152	2026-11-15 17:51:31.021152	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	996c4d02-7477-43f8-946c-f28b967524a2	a720623c-28d9-4d6b-b06b-059397718d18
4dd0a3ca-1ff4-47bb-b5c5-747f297dac5e	2026-11-15 17:51:31.021152	2026-11-15 17:51:31.021152	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	13c043fd-b3ea-4609-b141-cb21490c41df	a720623c-28d9-4d6b-b06b-059397718d18
b9f8f09a-d5fe-4fcf-8386-dd3eae1eef69	2026-11-15 17:51:31.022158	2026-11-15 17:51:31.022158	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	9fd276a4-de65-4925-a665-9fc9c567c192	a720623c-28d9-4d6b-b06b-059397718d18
1cff12a7-6fa9-4247-aded-6971915c749a	2026-11-15 17:51:31.022158	2026-11-15 17:51:31.022158	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	66bf3c79-388f-41fd-b59f-422b8d9ac6af	a720623c-28d9-4d6b-b06b-059397718d18
8afd9eb3-0b51-4915-a72e-e685b98cdbd0	2026-11-15 17:51:31.022158	2026-11-15 17:51:31.022158	New purchase request submitted by Admin at Blitz Tactical	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	fec1ecde-fca0-4e6f-88e7-3b634b7ed630	a720623c-28d9-4d6b-b06b-059397718d18
e0374118-7f01-4f06-87f3-82bf44dfd1ce	2026-11-15 18:22:02.880236	2026-11-15 18:22:02.880236	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
3684582f-a718-4aeb-9e06-18c3ef5708d9	2026-11-15 18:22:02.880236	2026-11-15 18:22:02.880236	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	b21f5996-8310-41f8-8d9e-e111e4cd5d43	a720623c-28d9-4d6b-b06b-059397718d18
97cee922-6dfc-43de-a556-2438c0f601fd	2026-11-15 18:22:02.880236	2026-11-15 18:22:02.880236	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	134b31e0-b277-4bfc-b810-5614f4773684	a720623c-28d9-4d6b-b06b-059397718d18
daefc296-a0a1-423c-9bbb-a3d07b251f6d	2026-11-15 18:22:02.881225	2026-11-15 18:22:02.881225	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	1af5b908-3a5b-4e98-a2e3-a382bf204c89	a720623c-28d9-4d6b-b06b-059397718d18
feab1ed7-ff24-445e-9512-da248ae842f3	2026-11-15 18:22:02.881225	2026-11-15 18:22:02.881225	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	5bbd7fac-66d3-47ad-97f8-11d5b27ec56e	a720623c-28d9-4d6b-b06b-059397718d18
449b022b-7e7a-4ca0-b061-9b6c135351c4	2026-11-15 18:22:02.881225	2026-11-15 18:22:02.881225	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	59fde712-27d4-4e83-a628-12cdaddc9902	a720623c-28d9-4d6b-b06b-059397718d18
2862004c-3220-4860-b173-dd88dec03d38	2026-11-15 18:22:02.881225	2026-11-15 18:22:02.881225	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	da5d7235-c9ff-4b3a-b083-8d12621a9dde	a720623c-28d9-4d6b-b06b-059397718d18
cb757a7a-8419-46fb-9147-d63644e5595f	2026-11-15 18:22:02.881225	2026-11-15 18:22:02.881225	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	a9d8945f-e267-4485-bf36-b94bc37459de	a720623c-28d9-4d6b-b06b-059397718d18
1e582689-ce95-4279-8fb5-b9af45b6c6a9	2026-11-15 18:22:02.881225	2026-11-15 18:22:02.881225	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7fac2dfb-3e74-4b3f-91ec-182a556a4abd	a720623c-28d9-4d6b-b06b-059397718d18
c3e0658d-a087-4176-a141-57999e29dba4	2026-11-15 18:22:02.881225	2026-11-15 18:22:02.881225	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	996c4d02-7477-43f8-946c-f28b967524a2	a720623c-28d9-4d6b-b06b-059397718d18
443eac43-5355-42cc-aee4-91ebf0f18c65	2026-11-15 18:22:02.881225	2026-11-15 18:22:02.881225	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	13c043fd-b3ea-4609-b141-cb21490c41df	a720623c-28d9-4d6b-b06b-059397718d18
7871092f-ed2d-460e-992d-70a7b573eab9	2026-11-15 18:22:02.881225	2026-11-15 18:22:02.881225	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	9fd276a4-de65-4925-a665-9fc9c567c192	a720623c-28d9-4d6b-b06b-059397718d18
db23ff6b-cf4c-46b0-917b-60abb156d0b2	2026-11-15 18:22:02.881225	2026-11-15 18:22:02.881225	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	66bf3c79-388f-41fd-b59f-422b8d9ac6af	a720623c-28d9-4d6b-b06b-059397718d18
af8f699d-6513-4863-bb50-f0855c96743b	2026-11-15 18:22:02.881225	2026-11-15 18:22:02.881225	New purchase request submitted by Admin at Blitz Tactical	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	fec1ecde-fca0-4e6f-88e7-3b634b7ed630	a720623c-28d9-4d6b-b06b-059397718d18
4316d1c7-f026-4665-a660-34e3b724fd56	2026-11-15 18:26:26.272549	2026-11-15 18:26:26.272549	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
4e881831-313f-4c61-9c54-1f513a137bb0	2026-11-15 18:26:26.273558	2026-11-15 18:26:26.273558	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	b21f5996-8310-41f8-8d9e-e111e4cd5d43	a720623c-28d9-4d6b-b06b-059397718d18
987d90d7-f34d-479a-a144-9169a816e32a	2026-11-15 18:26:26.273558	2026-11-15 18:26:26.273558	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	134b31e0-b277-4bfc-b810-5614f4773684	a720623c-28d9-4d6b-b06b-059397718d18
4addae9c-12a8-4eee-a15b-405d297e752a	2026-11-15 18:26:26.273558	2026-11-15 18:26:26.273558	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	1af5b908-3a5b-4e98-a2e3-a382bf204c89	a720623c-28d9-4d6b-b06b-059397718d18
3d13451d-c8f0-42ae-b791-de9b58405a20	2026-11-15 18:26:26.274551	2026-11-15 18:26:26.274551	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	5bbd7fac-66d3-47ad-97f8-11d5b27ec56e	a720623c-28d9-4d6b-b06b-059397718d18
7a523cfb-45d8-4295-8765-c8758747fa1a	2026-11-15 18:26:26.274551	2026-11-15 18:26:26.274551	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	59fde712-27d4-4e83-a628-12cdaddc9902	a720623c-28d9-4d6b-b06b-059397718d18
98fa426c-6c1f-4db3-a168-4259bf7f3581	2026-11-15 18:26:26.274551	2026-11-15 18:26:26.274551	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	da5d7235-c9ff-4b3a-b083-8d12621a9dde	a720623c-28d9-4d6b-b06b-059397718d18
228d838a-e276-4066-8f74-2cc76db34cb3	2026-11-15 18:26:26.274551	2026-11-15 18:26:26.274551	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	a9d8945f-e267-4485-bf36-b94bc37459de	a720623c-28d9-4d6b-b06b-059397718d18
4189a4c1-4062-42b2-bcd9-629ec16a7b03	2026-11-15 18:26:26.274551	2026-11-15 18:26:26.274551	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7fac2dfb-3e74-4b3f-91ec-182a556a4abd	a720623c-28d9-4d6b-b06b-059397718d18
7d7885af-960c-4f59-bb65-8afca0bed399	2026-11-15 18:26:26.274551	2026-11-15 18:26:26.274551	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	996c4d02-7477-43f8-946c-f28b967524a2	a720623c-28d9-4d6b-b06b-059397718d18
35556ff9-3e56-4b98-ad29-2f75c2a582e7	2026-11-15 18:26:26.274551	2026-11-15 18:26:26.274551	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	13c043fd-b3ea-4609-b141-cb21490c41df	a720623c-28d9-4d6b-b06b-059397718d18
8a796f0b-8f14-4cb3-b3c8-3c5b7c099500	2026-11-15 18:26:26.274551	2026-11-15 18:26:26.274551	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	9fd276a4-de65-4925-a665-9fc9c567c192	a720623c-28d9-4d6b-b06b-059397718d18
9f9d6807-35dd-466a-88a8-b5f763005604	2026-11-15 18:26:26.27555	2026-11-15 18:26:26.27555	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	66bf3c79-388f-41fd-b59f-422b8d9ac6af	a720623c-28d9-4d6b-b06b-059397718d18
37c89062-18ba-48a0-a1fd-1033d2cabdf7	2026-11-15 18:26:26.27555	2026-11-15 18:26:26.27555	New purchase request submitted by Admin at Blitz Tactical	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	fec1ecde-fca0-4e6f-88e7-3b634b7ed630	a720623c-28d9-4d6b-b06b-059397718d18
de5a2814-deb5-4e9f-a73e-a2b3c3de2f2b	2026-11-15 19:16:44.088248	2026-11-15 19:16:44.088248	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
b99bbf15-2fcd-4af8-a605-9c67c818dc1f	2026-11-15 19:16:44.088248	2026-11-15 19:16:44.088248	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	b21f5996-8310-41f8-8d9e-e111e4cd5d43	a720623c-28d9-4d6b-b06b-059397718d18
ac42f100-daa3-498b-89b9-1777f1f4caef	2026-11-15 19:16:44.088248	2026-11-15 19:16:44.088248	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	134b31e0-b277-4bfc-b810-5614f4773684	a720623c-28d9-4d6b-b06b-059397718d18
bd5bd4c3-51f5-43eb-8050-d3a5ff566332	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	1af5b908-3a5b-4e98-a2e3-a382bf204c89	a720623c-28d9-4d6b-b06b-059397718d18
60ea46e3-4902-4243-aacd-bb2e555672d1	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	5bbd7fac-66d3-47ad-97f8-11d5b27ec56e	a720623c-28d9-4d6b-b06b-059397718d18
8498b674-4da9-4681-abe8-4a0ca2b9626a	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	59fde712-27d4-4e83-a628-12cdaddc9902	a720623c-28d9-4d6b-b06b-059397718d18
90f78186-6825-4682-b05f-d7ee66ff910d	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	da5d7235-c9ff-4b3a-b083-8d12621a9dde	a720623c-28d9-4d6b-b06b-059397718d18
ca40b606-7a75-4228-9b2d-12af93a23c4b	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	a9d8945f-e267-4485-bf36-b94bc37459de	a720623c-28d9-4d6b-b06b-059397718d18
8ffae72c-736a-45ac-b044-1c3dd971e43b	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7fac2dfb-3e74-4b3f-91ec-182a556a4abd	a720623c-28d9-4d6b-b06b-059397718d18
057979a3-c097-4c20-a02e-8e9117729985	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	996c4d02-7477-43f8-946c-f28b967524a2	a720623c-28d9-4d6b-b06b-059397718d18
1c19b27b-adb0-4bad-a59e-b4905a760d73	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	13c043fd-b3ea-4609-b141-cb21490c41df	a720623c-28d9-4d6b-b06b-059397718d18
e64cc129-06fc-40cc-8b11-904a7e61d2aa	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	9fd276a4-de65-4925-a665-9fc9c567c192	a720623c-28d9-4d6b-b06b-059397718d18
b41025cf-15d4-4b97-bb18-81bfda201942	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	66bf3c79-388f-41fd-b59f-422b8d9ac6af	a720623c-28d9-4d6b-b06b-059397718d18
adab4680-717e-47f2-90d9-73eb10c69552	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	fec1ecde-fca0-4e6f-88e7-3b634b7ed630	a720623c-28d9-4d6b-b06b-059397718d18
0105e593-887d-47e0-9d23-6e5072c3360e	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	19f7d6b4-5707-4ef0-94fb-80b66247a05f	a720623c-28d9-4d6b-b06b-059397718d18
fdb480bc-7117-47e1-8b66-74b0fd9d5a75	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	f3c98105-682a-43b6-8174-e79718cb6b9c	a720623c-28d9-4d6b-b06b-059397718d18
c8414f1a-b011-4490-be5f-09c0f651720b	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	bfaacd78-7c31-422d-a859-64a113286f3b	a720623c-28d9-4d6b-b06b-059397718d18
0af971c1-a2ef-4e37-bb5f-c9414b311253	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	1922acf2-3a92-430b-95ba-ec95dc9b2c0b	a720623c-28d9-4d6b-b06b-059397718d18
b910513a-cf3c-4d4c-b64f-b5e2001c73a8	2026-11-15 18:26:26.27555	2026-11-15 19:31:57.753587	New purchase request submitted by Admin at Blitz Tactical	t	2026-11-15 19:31:57.753587	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	a720623c-28d9-4d6b-b06b-059397718d18
21792bc1-a1ab-4c43-8e45-f8a713b9ec15	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	6fa7546a-d9c2-4c84-8b6b-65d000007de6	a720623c-28d9-4d6b-b06b-059397718d18
13d02b7d-ac28-4ff5-82dc-0d3e772f188e	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	47b205ff-bb38-457f-8ed4-3f13cb39dd2b	a720623c-28d9-4d6b-b06b-059397718d18
391b4933-8638-429e-ac19-c9bdc19cf1ef	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	02b21768-a958-4deb-b5a8-f98e5c1fe7cf	a720623c-28d9-4d6b-b06b-059397718d18
2157983f-dbf0-40b1-9325-1e7d4b8a4113	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	ee211bff-1387-4258-9042-60f2e84b60db	a720623c-28d9-4d6b-b06b-059397718d18
ecd30828-a348-4e27-bf32-fa9bf33f7b1c	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	c8252eb6-dce7-45b4-8e4f-a937d88433e9	a720623c-28d9-4d6b-b06b-059397718d18
5fe6eb41-bcbe-4f7a-a584-36471b490458	2026-11-15 19:16:44.090726	2026-11-15 19:16:44.090726	New purchase request submitted by Admin at Blitz Tactical	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	03a813cf-ac29-484c-834d-68bee7fbeb85	a720623c-28d9-4d6b-b06b-059397718d18
9c1fd7fa-96dc-441f-9b4c-1cf9f6d31b12	2026-11-15 19:17:39.981844	2026-11-15 19:17:39.981844	Your purchase request was approved by Test Owner	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	Purchase Request Approved	PURCHASE_REQUEST_APPROVED	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
eca02da7-0d1e-42be-937b-26c12b27164d	2026-11-15 19:18:30.232719	2026-11-15 19:18:30.232719	Your purchase request was approved by Test Owner	f	\N	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	PURCHASE_REQUEST	Purchase Request Approved	PURCHASE_REQUEST_APPROVED	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
66a052a7-f5da-471c-8ab8-f56dc1f81a7e	2026-11-15 19:19:35.772948	2026-11-15 19:19:35.772948	Your purchase request was approved by Test Owner	f	\N	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	Purchase Request Approved	PURCHASE_REQUEST_APPROVED	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
3536541e-541b-4cd8-b265-e8ee54fb9219	2026-11-15 19:19:42.11196	2026-11-15 19:19:42.11196	Your purchase request was approved by Test Owner	f	\N	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	PURCHASE_REQUEST	Purchase Request Approved	PURCHASE_REQUEST_APPROVED	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
cb24c504-9e37-4597-8fe6-20d2bcea9556	2026-11-15 19:19:47.529185	2026-11-15 19:19:47.529185	Your purchase request was approved by Test Owner	f	\N	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	PURCHASE_REQUEST	Purchase Request Approved	PURCHASE_REQUEST_APPROVED	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
da400972-543a-459e-b438-5fa887681b74	2026-11-15 19:16:44.090726	2026-11-15 19:31:55.786653	New purchase request submitted by Admin at Blitz Tactical	t	2026-11-15 19:31:55.786217	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	a720623c-28d9-4d6b-b06b-059397718d18
38752698-321e-4ea2-a67a-4836de9bdc42	2026-11-15 18:22:02.88269	2026-11-15 19:31:58.362681	New purchase request submitted by Admin at Blitz Tactical	t	2026-11-15 19:31:58.362681	e5a2252d-ad69-4475-83ca-128788343f89	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	a720623c-28d9-4d6b-b06b-059397718d18
fcdae619-9699-4d9f-beab-0320b1e4bb62	2026-11-15 19:32:28.390783	2026-11-15 19:32:28.390783	Your purchase request was cancelled by Test Owner: nono ya	f	\N	3bd2909c-6696-4a51-9841-f903719a8bf2	PURCHASE_REQUEST	Purchase Request Cancelled	PURCHASE_REQUEST_CANCELLED	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
402ca826-ebca-4e75-b6e9-59f0e28fd64b	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
602f1962-3f64-451d-8afb-6fdd79560366	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
2b9ef677-3c30-4afb-9caf-5fe56b76645d	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	b21f5996-8310-41f8-8d9e-e111e4cd5d43	a720623c-28d9-4d6b-b06b-059397718d18
c917c64c-dfea-4e84-9342-e116c0324de3	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	134b31e0-b277-4bfc-b810-5614f4773684	a720623c-28d9-4d6b-b06b-059397718d18
5a8d5876-f7a2-4212-aacd-92dcc5d666f2	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	1af5b908-3a5b-4e98-a2e3-a382bf204c89	a720623c-28d9-4d6b-b06b-059397718d18
927ffd3f-abae-4e44-a585-687e37d270f7	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	5bbd7fac-66d3-47ad-97f8-11d5b27ec56e	a720623c-28d9-4d6b-b06b-059397718d18
ef7486cd-7fa7-4410-b910-8b6b28cd952a	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	59fde712-27d4-4e83-a628-12cdaddc9902	a720623c-28d9-4d6b-b06b-059397718d18
763d279a-bfac-420a-bd2d-1014ff68c536	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	da5d7235-c9ff-4b3a-b083-8d12621a9dde	a720623c-28d9-4d6b-b06b-059397718d18
b59bd466-aba9-47c9-86a2-62f8f8b2cf59	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	a9d8945f-e267-4485-bf36-b94bc37459de	a720623c-28d9-4d6b-b06b-059397718d18
3bd0466d-3439-4cb2-8a9e-9948046eb5a3	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7fac2dfb-3e74-4b3f-91ec-182a556a4abd	a720623c-28d9-4d6b-b06b-059397718d18
1042b5db-97ab-4165-a308-71036739e8cc	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	996c4d02-7477-43f8-946c-f28b967524a2	a720623c-28d9-4d6b-b06b-059397718d18
3520d6e4-7dba-41ef-bca7-03a94dec96a2	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	13c043fd-b3ea-4609-b141-cb21490c41df	a720623c-28d9-4d6b-b06b-059397718d18
3d0d9f48-1567-4632-90a1-f61d750c55f7	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	9fd276a4-de65-4925-a665-9fc9c567c192	a720623c-28d9-4d6b-b06b-059397718d18
6688c91a-7340-4656-aaf7-18d094b729ea	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	66bf3c79-388f-41fd-b59f-422b8d9ac6af	a720623c-28d9-4d6b-b06b-059397718d18
862d69b0-490c-4e3d-a98d-c9787d6bceeb	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	fec1ecde-fca0-4e6f-88e7-3b634b7ed630	a720623c-28d9-4d6b-b06b-059397718d18
3bc07650-0d85-467c-b2c4-94beaad8dcd1	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	19f7d6b4-5707-4ef0-94fb-80b66247a05f	a720623c-28d9-4d6b-b06b-059397718d18
38fa362a-3b60-4049-b045-0a022ee85bd8	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	f3c98105-682a-43b6-8174-e79718cb6b9c	a720623c-28d9-4d6b-b06b-059397718d18
24e9011d-359c-4bdd-b4fa-6700917abf44	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	bfaacd78-7c31-422d-a859-64a113286f3b	a720623c-28d9-4d6b-b06b-059397718d18
bbdbcf17-f98e-4c1e-b0d8-e9d64a9c4f48	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	1922acf2-3a92-430b-95ba-ec95dc9b2c0b	a720623c-28d9-4d6b-b06b-059397718d18
9821d163-4190-46e5-98b8-afc0b7fdc293	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	6fa7546a-d9c2-4c84-8b6b-65d000007de6	a720623c-28d9-4d6b-b06b-059397718d18
63e611a3-bf99-45df-8e76-6e88de020dec	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	47b205ff-bb38-457f-8ed4-3f13cb39dd2b	a720623c-28d9-4d6b-b06b-059397718d18
ab6959d0-a0cb-4622-b596-97a1aea84b07	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	02b21768-a958-4deb-b5a8-f98e5c1fe7cf	a720623c-28d9-4d6b-b06b-059397718d18
0ec26f9b-ed9f-49ba-ae8c-323b8dd59a66	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	ee211bff-1387-4258-9042-60f2e84b60db	a720623c-28d9-4d6b-b06b-059397718d18
f230a15f-83cc-46e2-9d4e-2fee4873f78e	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	c8252eb6-dce7-45b4-8e4f-a937d88433e9	a720623c-28d9-4d6b-b06b-059397718d18
e5a32e93-0dc4-4737-a20f-4881a36aaf89	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	9e3a25cf-c57b-4548-b51f-dbdce21387e6	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	03a813cf-ac29-484c-834d-68bee7fbeb85	a720623c-28d9-4d6b-b06b-059397718d18
2443331e-2240-44ed-8e78-64cd18c01c8d	2026-11-15 19:44:51.996564	2026-11-15 19:44:51.996564	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	a720623c-28d9-4d6b-b06b-059397718d18
3861d7d3-9548-4637-b361-5979127940ab	2026-11-15 19:44:51.996564	2026-11-15 19:44:51.996564	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
0257157c-4a62-412b-9db5-04a1dd615f7c	2026-11-15 19:44:51.997563	2026-11-15 19:44:51.997563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	b21f5996-8310-41f8-8d9e-e111e4cd5d43	a720623c-28d9-4d6b-b06b-059397718d18
0264257e-7f53-4cd2-b2b0-7c7b9b0b3c1d	2026-11-15 19:44:51.997563	2026-11-15 19:44:51.997563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	134b31e0-b277-4bfc-b810-5614f4773684	a720623c-28d9-4d6b-b06b-059397718d18
42fc60a0-36c2-4250-aa98-ea20898cdecd	2026-11-15 19:44:51.997563	2026-11-15 19:44:51.997563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	1af5b908-3a5b-4e98-a2e3-a382bf204c89	a720623c-28d9-4d6b-b06b-059397718d18
18f5b882-4250-442d-9fef-d36534a7e54e	2026-11-15 19:44:51.997563	2026-11-15 19:44:51.997563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	5bbd7fac-66d3-47ad-97f8-11d5b27ec56e	a720623c-28d9-4d6b-b06b-059397718d18
cb3ee5e5-0289-4a2b-a22a-91679e19b5c8	2026-11-15 19:44:51.997563	2026-11-15 19:44:51.997563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	59fde712-27d4-4e83-a628-12cdaddc9902	a720623c-28d9-4d6b-b06b-059397718d18
5ea49750-5447-4b6a-990f-27325991a945	2026-11-15 19:44:51.998563	2026-11-15 19:44:51.998563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	da5d7235-c9ff-4b3a-b083-8d12621a9dde	a720623c-28d9-4d6b-b06b-059397718d18
a176c432-daa3-4a7a-9803-fcf79acfef81	2026-11-15 19:44:51.998563	2026-11-15 19:44:51.998563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	a9d8945f-e267-4485-bf36-b94bc37459de	a720623c-28d9-4d6b-b06b-059397718d18
dfe8e00c-1af1-4536-94ca-e155908b62d7	2026-11-15 19:44:51.998563	2026-11-15 19:44:51.998563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	7fac2dfb-3e74-4b3f-91ec-182a556a4abd	a720623c-28d9-4d6b-b06b-059397718d18
84eae9e2-3e82-4b72-8269-640193fa5890	2026-11-15 19:44:51.998563	2026-11-15 19:44:51.998563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	996c4d02-7477-43f8-946c-f28b967524a2	a720623c-28d9-4d6b-b06b-059397718d18
8c6852c6-8eed-4ebc-bf95-588d41110745	2026-11-15 19:44:51.998563	2026-11-15 19:44:51.998563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	13c043fd-b3ea-4609-b141-cb21490c41df	a720623c-28d9-4d6b-b06b-059397718d18
08977831-62a4-4e6f-8a6d-5d3b23191106	2026-11-15 19:44:51.998563	2026-11-15 19:44:51.998563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	9fd276a4-de65-4925-a665-9fc9c567c192	a720623c-28d9-4d6b-b06b-059397718d18
2ea1ccf4-465f-41e8-bf8b-b388aaf1e497	2026-11-15 19:44:51.998563	2026-11-15 19:44:51.998563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	66bf3c79-388f-41fd-b59f-422b8d9ac6af	a720623c-28d9-4d6b-b06b-059397718d18
ec994c84-6fac-4665-8d14-77f8631ae5fd	2026-11-15 19:44:51.998563	2026-11-15 19:44:51.998563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	fec1ecde-fca0-4e6f-88e7-3b634b7ed630	a720623c-28d9-4d6b-b06b-059397718d18
21f6f368-8bf3-4a9b-a320-ad478cc0bb21	2026-11-15 19:44:51.998563	2026-11-15 19:44:51.998563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	19f7d6b4-5707-4ef0-94fb-80b66247a05f	a720623c-28d9-4d6b-b06b-059397718d18
6c363cd2-9052-4b40-b815-cc9c40e683ee	2026-11-15 19:44:51.998563	2026-11-15 19:44:51.998563	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	f3c98105-682a-43b6-8174-e79718cb6b9c	a720623c-28d9-4d6b-b06b-059397718d18
6d319c1e-1b2e-4390-b283-dec3614fbe73	2026-11-15 19:44:51.999569	2026-11-15 19:44:51.999569	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	bfaacd78-7c31-422d-a859-64a113286f3b	a720623c-28d9-4d6b-b06b-059397718d18
49b78721-85ae-47d4-a0b7-a80e56b3f029	2026-11-15 19:44:51.999569	2026-11-15 19:44:51.999569	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	1922acf2-3a92-430b-95ba-ec95dc9b2c0b	a720623c-28d9-4d6b-b06b-059397718d18
a867de88-e3b5-4812-98db-fc2640c22401	2026-11-15 19:44:51.999569	2026-11-15 19:44:51.999569	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	6fa7546a-d9c2-4c84-8b6b-65d000007de6	a720623c-28d9-4d6b-b06b-059397718d18
05782427-9173-4bda-962a-795e26c60ec3	2026-11-15 19:44:51.999569	2026-11-15 19:44:51.999569	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	47b205ff-bb38-457f-8ed4-3f13cb39dd2b	a720623c-28d9-4d6b-b06b-059397718d18
42b12477-1e93-4320-847c-672725d26bbc	2026-11-15 19:44:51.999569	2026-11-15 19:44:51.999569	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	02b21768-a958-4deb-b5a8-f98e5c1fe7cf	a720623c-28d9-4d6b-b06b-059397718d18
97fed1c7-38e4-4ecc-9fa3-aab8967ece9f	2026-11-15 19:44:51.999569	2026-11-15 19:44:51.999569	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	ee211bff-1387-4258-9042-60f2e84b60db	a720623c-28d9-4d6b-b06b-059397718d18
27391968-bb00-41d6-a215-6a6eff403999	2026-11-15 19:44:51.999569	2026-11-15 19:44:51.999569	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	c8252eb6-dce7-45b4-8e4f-a937d88433e9	a720623c-28d9-4d6b-b06b-059397718d18
743efa65-0a9f-4c23-aa53-4cfa96a3c01f	2026-11-15 19:44:51.999569	2026-11-15 19:44:51.999569	New purchase request submitted by Test Owner at Blitz Tactical	f	\N	b21995ef-6ec8-4027-8870-a45590b0bb52	PURCHASE_REQUEST	New Purchase Request	NEW_PURCHASE_REQUEST	03a813cf-ac29-484c-834d-68bee7fbeb85	a720623c-28d9-4d6b-b06b-059397718d18
\.


--
-- Data for Name: part_categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.part_categories (id, description, name, tenant_id, is_consumable) FROM stdin;
83f25150-4908-4a33-ad72-7a46d7a52bbb	Gas, BB and other consumable items	Consumable	aa950bb6-cb01-41ca-b134-56bb42b730bc	t
00a23f4e-cd81-44c4-8ef6-3f7a95887327	Gearbox, compression, hop-up, motor and trigger group components	Internal Mechanical	aa950bb6-cb01-41ca-b134-56bb42b730bc	f
03aaf61c-18eb-40a4-96a6-3c7918878845	Barrel, receiver, handguard, stock and other body components	External Mechanical	aa950bb6-cb01-41ca-b134-56bb42b730bc	f
4fa52756-b5fc-486a-9613-073546d0b79c	MOSFET, ETU, wiring and other electrical components	Electrical & Electronic	aa950bb6-cb01-41ca-b134-56bb42b730bc	f
82c2d44f-b5ca-4e7e-abe8-9fea934c53bc	Magazine body and internal components	Magazine	aa950bb6-cb01-41ca-b134-56bb42b730bc	f
16a1f51c-31d3-45f9-abac-8a35951bd51a	Optics, rails, sling, flashlight and other accessories	Optics & Accessories	aa950bb6-cb01-41ca-b134-56bb42b730bc	f
1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Gearbox, compression, hop-up, motor and trigger group components	Internal Mechanical	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	f
6dfc3032-2bf0-4d84-bda4-744fcf72889f	Barrel, receiver, handguard, stock and other body components	External Mechanical	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	f
81fcaf46-69f5-40a6-909a-cb5e94121a79	MOSFET, ETU, wiring and other electrical components	Electrical & Electronic	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	f
aae2336e-14a1-4b49-a9b0-a3108abc2428	Magazine body and internal components	Magazine	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	f
7eb21507-4e8a-4b5e-ad97-54b4141499d9	Gas, BB and other consumable items	Consumable	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	t
c87df39a-24bb-4f03-896d-ffe64252e4dc	Optics, rails, sling, flashlight and other accessories	Optics & Accessories	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	f
\.


--
-- Data for Name: part_condition_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.part_condition_history (id, changed_at, new_condition, previous_condition, reason, technician_assessment, airsoft_unit_part_id, created_at, updated_at) FROM stdin;
1ee0b58c-c2c7-4519-90d2-5a409ca7151e	\N	FAILED	FAILED	Gearbox shell cracked during inspection	Part unsafe for operation	9b613960-2711-48d0-859c-73ca364fe4c4	2026-06-10 14:20:15.921068	2026-06-10 14:20:15.921068
f5d64290-1586-407d-a8fa-32d4a1f130a2	2026-05-28 20:55:39.864326	WORN	GOOD	Compression instability detected	Still usable but replacement recommended soon	9d9ee04e-d84a-4e85-99a6-26137dc5fa81	2026-06-10 15:14:14.937986	\N
aea99d07-0c9d-49fe-b09b-b3aa9a11f0f9	2026-05-28 21:55:27.818488	FAILED	\N	Gearbox jam	Unit unsafe for operation	9b613960-2711-48d0-859c-73ca364fe4c4	2026-06-10 15:14:14.937986	\N
a60bbbb2-193a-4650-b825-4b9efd915b3e	2026-05-28 21:57:26.115439	FAILED	FAILED	Gearbox jam	Unit unsafe for operation	9b613960-2711-48d0-859c-73ca364fe4c4	2026-06-10 15:14:14.937986	\N
dec864aa-b721-47d5-a3dc-b18383d0cc3f	2026-05-28 22:00:15.149473	FAILED	FAILED	Gearbox jam	Unit unsafe for operation	9b613960-2711-48d0-859c-73ca364fe4c4	2026-06-10 15:14:14.937986	\N
22d1b665-bbf9-49c8-84ff-9686b760db05	2026-06-03 11:04:15.201673	FAILED	GOOD	Part decprecated	Need to change part with the same type	d92b4a2f-f53f-4967-b668-1be4bbaf1865	2026-06-10 15:14:14.937986	\N
c58bfb5b-25af-45ea-9906-5018eaa6d858	2026-06-03 11:18:46.500944	FAILED	FAILED	Part destroyed	Part is failing	d92b4a2f-f53f-4967-b668-1be4bbaf1865	2026-06-10 15:14:14.937986	\N
8e5d7c1c-6fa3-420d-9a14-297328b1ec9f	2026-06-03 11:22:29.57942	FAILED	GOOD	Part destroyed	Part is failing	106d05ae-6740-4bb1-9113-f547f978fe6f	2026-06-10 15:14:14.937986	\N
552a6c2a-e7e2-4fe6-b825-43470e29f4d6	2026-06-04 15:57:55.701784	FAILED	GOOD	Cracked during inspection	Unsafe for operation	63ba8324-07dc-4116-aed8-efa55fcd9108	2026-06-10 15:14:14.937986	\N
9caa01b4-3ddb-4bd2-a6f2-6b8dacdb1a67	\N	FAILED	FAILED	Cylinder head cracked	Part unsafe for operation	d92b4a2f-f53f-4967-b668-1be4bbaf1865	2026-06-18 15:53:27.615913	2026-06-18 15:53:27.615913
811a33e4-ce1d-4005-afb3-7da2ae236d07	\N	FAILED	GOOD	Spacer is broken due to full auto	Unsafe for operation	cd5e9f20-d66e-4b12-9d3d-88f5cb635283	2026-07-02 14:26:59.83192	2026-07-02 14:26:59.83192
6d31f75a-3b18-4f3e-bb1f-8118241b902b	\N	FAILED	FAILED	Destroyed internal part	Part unsafe for operation	cd5e9f20-d66e-4b12-9d3d-88f5cb635283	2026-07-03 00:20:00.570429	2026-07-03 00:20:00.570429
\.


--
-- Data for Name: part_instances; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.part_instances (id, barcode, exhausted_at, notes, received_at, status, taken_at, installed_unit_part_id, part_id, taken_by, tenant_id, landed_cost) FROM stdin;
e4809959-8bfc-405f-81d8-25f2c192244c	PI-D39805C7A5A4	\N	tenant leak test	2026-07-25 19:31:12.03633	IN_STOCK	\N	\N	2264292d-62cc-4c45-9e0d-10db18668417	\N	8417979f-b99b-4df6-b1a8-368f791e81fb	\N
f3366340-a5b4-41a4-b39a-27bdc28c5d35	PI-1FD46073648F	\N	tenant leak test	2026-07-25 19:31:12.03633	IN_STOCK	\N	\N	2264292d-62cc-4c45-9e0d-10db18668417	\N	8417979f-b99b-4df6-b1a8-368f791e81fb	\N
aa23a0fc-270c-4bdd-b97d-598002a9be4d	PI-1AC4C8165AA0	\N	\N	2026-07-25 19:31:12.03633	IN_STOCK	\N	\N	2264292d-62cc-4c45-9e0d-10db18668417	\N	8417979f-b99b-4df6-b1a8-368f791e81fb	\N
734aa87a-b7ab-47a9-b54f-c27ad7b09bff	PI-F0A6FF4C9F6F	\N	Goods receipt for Realisasi B1-OK	2026-07-27 16:45:08.83793	IN_STOCK	\N	\N	60c1fb01-765a-442e-b315-4ceeb2e0b777	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
a18a7f21-e45e-4380-b436-b80aecbad1bf	PI-C3BFCA8A6E1C	\N	Goods receipt for Realisasi B1-OK	2026-07-27 16:45:08.83793	IN_STOCK	\N	\N	60c1fb01-765a-442e-b315-4ceeb2e0b777	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
82551bee-48fe-4ea3-aaf2-4c3f845fca0d	PI-2C5500F69701	\N	Goods receipt for Realisasi B1-OK	2026-07-27 16:45:08.83793	IN_STOCK	\N	\N	60c1fb01-765a-442e-b315-4ceeb2e0b777	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
e6f4a6d4-aeb4-437c-9db9-7e85c285a8bb	PI-A4C75A1AC8CF	\N	Goods receipt for Realisasi LANDEDCOST-TEST	2026-07-28 12:30:39.114471	IN_STOCK	\N	\N	60c1fb01-765a-442e-b315-4ceeb2e0b777	\N	a720623c-28d9-4d6b-b06b-059397718d18	60000.00
34efc721-13cc-492f-a7d8-b29140b67206	PI-631ABEC305B8	\N	Goods receipt for Realisasi LANDEDCOST-TEST	2026-07-28 12:30:39.114471	IN_STOCK	\N	\N	60c1fb01-765a-442e-b315-4ceeb2e0b777	\N	a720623c-28d9-4d6b-b06b-059397718d18	60000.00
f211958f-ccd4-49d6-a552-8c262cd53273	PI-D29715AAD69B	\N	Goods receipt for Realisasi WITHATTACH-TEST	2026-07-28 13:48:01.641953	IN_STOCK	\N	\N	60c1fb01-765a-442e-b315-4ceeb2e0b777	\N	a720623c-28d9-4d6b-b06b-059397718d18	50000.00
262a105c-6a1f-4421-8947-06e2f08f3e7d	PI-82F787FC6322	\N	Goods receipt for Realisasi CONVTEST-6-1785228402	2026-07-28 15:46:44.29314	IN_STOCK	\N	\N	42af7a38-00f7-4803-987d-b593d8eed52e	\N	a720623c-28d9-4d6b-b06b-059397718d18	23700.00
2450da56-378d-4698-80b4-caa0c0fd6e20	PI-09DD03A3453F	\N	Goods receipt for Realisasi CONVTEST-6-1785228402	2026-07-28 15:46:44.29314	IN_STOCK	\N	\N	42af7a38-00f7-4803-987d-b593d8eed52e	\N	a720623c-28d9-4d6b-b06b-059397718d18	23700.00
b28ef328-b5ce-4637-9206-30a692b068a5	PI-EE9B1615E35F	\N	Goods receipt for Realisasi CONVTEST-6-1785228402	2026-07-28 15:46:44.29314	IN_STOCK	\N	\N	42af7a38-00f7-4803-987d-b593d8eed52e	\N	a720623c-28d9-4d6b-b06b-059397718d18	23700.00
340640d3-e091-4632-acee-4f351fc8ca35	PI-22975BFC42B0	\N	Goods receipt for Realisasi CONVTEST-6-1785228402	2026-07-28 15:46:44.29314	IN_STOCK	\N	\N	42af7a38-00f7-4803-987d-b593d8eed52e	\N	a720623c-28d9-4d6b-b06b-059397718d18	23700.00
ddbf3e94-2afc-4bc6-a330-5ca72f6e76af	PI-AFF60F2B2AC7	\N	Goods receipt for Realisasi CONVTEST-6-1785228402	2026-07-28 15:46:44.29314	IN_STOCK	\N	\N	42af7a38-00f7-4803-987d-b593d8eed52e	\N	a720623c-28d9-4d6b-b06b-059397718d18	23700.00
529dcd30-ef08-47fc-9cbd-252abe5243e6	PI-EF1C841F794B	\N	Goods receipt for Realisasi CONVTEST-6-1785228402	2026-07-28 15:46:44.29314	IN_STOCK	\N	\N	42af7a38-00f7-4803-987d-b593d8eed52e	\N	a720623c-28d9-4d6b-b06b-059397718d18	23700.00
6030b099-2d2d-4d08-b611-78409759d55f	TESTBURN-1785269096	\N	burn rate test	2026-07-29 03:04:56.970065	TAKEN	2026-07-29 03:04:57.100695	\N	12aa2765-7620-4c75-a0a3-728f72a3c743	1d05f4e5-bf04-4f9b-8596-38caf45812a7	a720623c-28d9-4d6b-b06b-059397718d18	\N
61dd6557-0f4a-4ff4-96b4-c4ed13eb107f	CASE2-1785269341-1	\N	case2	2026-07-29 03:09:01.951638	TAKEN	2026-07-23 03:11:00.696254	\N	8b6608d4-12f4-4163-a9aa-db8398022fc0	6f010108-3575-4bbf-814c-f8d0d10d0e8c	a720623c-28d9-4d6b-b06b-059397718d18	\N
0472ac70-3a38-475e-b790-04d0c5d3c69f	CASE2-1785269342-2	\N	case2	2026-07-29 03:09:02.231688	TAKEN	2026-07-23 03:11:00.696254	\N	8b6608d4-12f4-4163-a9aa-db8398022fc0	6f010108-3575-4bbf-814c-f8d0d10d0e8c	a720623c-28d9-4d6b-b06b-059397718d18	\N
5defcd8d-56db-43b9-b29a-15a244f903a7	CASE2-1785269342-3	\N	case2	2026-07-29 03:09:02.519347	TAKEN	2026-07-23 03:11:00.696254	\N	8b6608d4-12f4-4163-a9aa-db8398022fc0	6f010108-3575-4bbf-814c-f8d0d10d0e8c	a720623c-28d9-4d6b-b06b-059397718d18	\N
f18e2a7f-9277-4992-8219-5bed5a88e320	CASE2-1785269342-4	\N	case2	2026-07-29 03:09:02.813034	TAKEN	2026-07-23 03:11:00.696254	\N	8b6608d4-12f4-4163-a9aa-db8398022fc0	6f010108-3575-4bbf-814c-f8d0d10d0e8c	a720623c-28d9-4d6b-b06b-059397718d18	\N
364b4983-e722-48c4-805d-edb2c68e4ffe	CASE2-1785269342-5	\N	case2	2026-07-29 03:09:03.084504	TAKEN	2026-07-23 03:11:00.696254	\N	8b6608d4-12f4-4163-a9aa-db8398022fc0	6f010108-3575-4bbf-814c-f8d0d10d0e8c	a720623c-28d9-4d6b-b06b-059397718d18	\N
f26ce9ad-7b0d-4b9c-8ade-2177ba232a15	CASE2-1785269343-6	\N	case2	2026-07-29 03:09:03.385355	TAKEN	2026-07-23 03:11:00.696254	\N	8b6608d4-12f4-4163-a9aa-db8398022fc0	6f010108-3575-4bbf-814c-f8d0d10d0e8c	a720623c-28d9-4d6b-b06b-059397718d18	\N
2770ec5d-7efe-4c68-8ffb-b14dad26224d	CASE2-1785269343-7	\N	case2	2026-07-29 03:09:03.702143	TAKEN	2026-07-23 03:11:00.696254	\N	8b6608d4-12f4-4163-a9aa-db8398022fc0	6f010108-3575-4bbf-814c-f8d0d10d0e8c	a720623c-28d9-4d6b-b06b-059397718d18	\N
4544377d-1615-49aa-b622-a2b9171e2aa3	CASE2-1785269343-8	\N	case2	2026-07-29 03:09:03.987164	TAKEN	2026-07-23 03:11:00.696254	\N	8b6608d4-12f4-4163-a9aa-db8398022fc0	6f010108-3575-4bbf-814c-f8d0d10d0e8c	a720623c-28d9-4d6b-b06b-059397718d18	\N
19ef2e75-99f3-4096-98ab-4e9f9adb8ab2	CASE2-1785269344-9	\N	case2	2026-07-29 03:09:04.303345	TAKEN	2026-07-23 03:11:00.696254	\N	8b6608d4-12f4-4163-a9aa-db8398022fc0	6f010108-3575-4bbf-814c-f8d0d10d0e8c	a720623c-28d9-4d6b-b06b-059397718d18	\N
5099956a-c6c1-4570-97a7-aa5b1974172e	CASE2-1785269344-10	\N	case2	2026-07-29 03:09:04.597193	TAKEN	2026-07-23 03:11:00.696254	\N	8b6608d4-12f4-4163-a9aa-db8398022fc0	6f010108-3575-4bbf-814c-f8d0d10d0e8c	a720623c-28d9-4d6b-b06b-059397718d18	\N
7b96cd21-dee9-4d78-a711-12f1bacf3509	CASE2-1785269344-11	\N	case2	2026-07-29 03:09:04.86977	TAKEN	2026-07-23 03:11:00.696254	\N	8b6608d4-12f4-4163-a9aa-db8398022fc0	6f010108-3575-4bbf-814c-f8d0d10d0e8c	a720623c-28d9-4d6b-b06b-059397718d18	\N
f3e17847-471a-4899-83e2-5b828bbd53ae	CASE2-1785269345-12	\N	case2	2026-07-29 03:09:05.16475	TAKEN	2026-07-23 03:11:00.696254	\N	8b6608d4-12f4-4163-a9aa-db8398022fc0	6f010108-3575-4bbf-814c-f8d0d10d0e8c	a720623c-28d9-4d6b-b06b-059397718d18	\N
162a646a-27f8-4ca4-90bd-a272f54c6e32	CASE9SCAN-1785269704-1	\N	case9	2026-07-29 03:15:05.062309	TAKEN	2026-07-29 03:15:05.174363	\N	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	f61772db-2411-4c27-8424-00eb883ad1c5	a720623c-28d9-4d6b-b06b-059397718d18	\N
08a1ca49-9239-4249-aae6-4fa45d47161f	CASE9SCAN-1785269705-2	\N	case9	2026-07-29 03:15:05.365926	TAKEN	2026-07-29 03:15:05.479405	\N	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	f61772db-2411-4c27-8424-00eb883ad1c5	a720623c-28d9-4d6b-b06b-059397718d18	\N
1034c71d-0cc0-4c4b-a133-05c2e1e00c11	CASE9SCAN-1785269705-3	\N	case9	2026-07-29 03:15:05.670141	TAKEN	2026-07-29 03:15:05.779466	\N	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	f61772db-2411-4c27-8424-00eb883ad1c5	a720623c-28d9-4d6b-b06b-059397718d18	\N
dd366b7e-5d03-4deb-84fa-83e7faa134e2	CASE9SCAN-1785269705-4	\N	case9	2026-07-29 03:15:05.969986	TAKEN	2026-07-29 03:15:06.096148	\N	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	f61772db-2411-4c27-8424-00eb883ad1c5	a720623c-28d9-4d6b-b06b-059397718d18	\N
f13eb6e4-e21d-4e0c-acb9-5afcb68b1634	CASE9SCAN-1785269706-5	\N	case9	2026-07-29 03:15:06.29558	TAKEN	2026-07-29 03:15:06.412487	\N	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	f61772db-2411-4c27-8424-00eb883ad1c5	a720623c-28d9-4d6b-b06b-059397718d18	\N
e8b31a1c-6a12-4e42-bb3e-8c001cd7a64b	CASE9SCAN-1785269706-6	\N	case9	2026-07-29 03:15:06.614089	TAKEN	2026-07-29 03:15:06.727492	\N	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	f61772db-2411-4c27-8424-00eb883ad1c5	a720623c-28d9-4d6b-b06b-059397718d18	\N
eb498c07-6ef6-4578-a522-16fd76dbfcd7	PI-4CAB2287A59F	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:41.768351	IN_STOCK	\N	\N	2a831d81-751d-4ef9-aaa7-71f9292b8d3c	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
a86dc70c-4502-4c80-ab91-0261370af660	PI-F28B7B85B0BC	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:42.099637	IN_STOCK	\N	\N	316d0ebc-df6e-44d7-b6e3-261d8e364d95	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
adc4a8b9-d8e8-4fdd-bfb5-1d3955f31c11	PI-2246CE509224	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:42.286552	IN_STOCK	\N	\N	f0d2ddd5-790d-4465-a6a4-b9e5072a94e5	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
d9176631-b9b4-4744-887f-8361422754aa	PI-C523F0FAAA6D	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:42.423629	IN_STOCK	\N	\N	899b83ed-280f-42c1-a187-5cbcbb446d1f	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
62e30479-ca8d-44cd-85af-ca34860a8d53	PI-E884F53A7533	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:42.560842	IN_STOCK	\N	\N	b407fe51-1476-4d07-a3a4-9a7699e8213d	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
9da45573-aceb-4079-96af-6e518de6bf48	PI-2BBDAFBAE935	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:42.693377	IN_STOCK	\N	\N	8d21a2c6-46b3-44a4-a6a6-fdbe1c2f9ab9	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
e23ca4c9-8e6b-4b79-a493-53e4d0a2e326	PI-492EB1550CE2	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:42.813028	IN_STOCK	\N	\N	a72072db-6228-40d6-801f-6027fb881a0f	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
540fac6d-c7e6-4614-ae71-3e6ae08314b2	PI-BF24A17F6962	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:42.965974	IN_STOCK	\N	\N	3c3ae84c-1244-4c50-859d-a95d4b2bd8f1	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
7dda3973-2ab1-418a-bc9c-f5be358c429b	PI-95539938C9ED	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.084991	IN_STOCK	\N	\N	7c9474cb-9093-436d-aa54-ef6ab80fdd64	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
2d2df246-c212-454c-8825-198b67c244fd	PI-E92A8FC9D564	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.187285	IN_STOCK	\N	\N	41cb650f-30ee-4ce2-b7ac-7a884ef13408	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
fbad97e6-3b87-48b3-b29d-97dfcd817c3d	PI-F4909921155C	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.285715	IN_STOCK	\N	\N	0d8a6332-6360-4f85-8a9f-cc95f874a536	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
122e4079-fcc5-4230-872d-2b8d142c1129	PI-19B4A433A039	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.397466	IN_STOCK	\N	\N	8d1858a6-5e73-4a8c-becd-f5fd383b0752	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
e7757f7a-9b2d-4ae9-b0f0-93fd20a92918	PI-D1E075A67DC7	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.502243	IN_STOCK	\N	\N	e117fd96-79fb-4494-94bb-ad4eea0e7750	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
f7bd400b-8907-42ae-b815-e3aa0b56df6e	PI-8434BA3C7F0C	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.563574	IN_STOCK	\N	\N	5bff00be-85a1-436c-b61d-16c5d2a04e0e	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
a4c4af01-9121-45ed-97f8-2ecddc0eb94b	PI-B9969CC53937	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.628648	IN_STOCK	\N	\N	e614540b-70ba-4ebf-b60a-120368ff1fa7	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
e680475d-caf5-4d9d-8d28-ce218d86372b	PI-49CC697B6186	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.693513	IN_STOCK	\N	\N	7fa52d41-42d2-499c-86fc-1e82e6533ecb	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
947c1d48-6e71-44fd-b1bc-edd8c364c016	PI-C1A41A31FF65	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.756034	IN_STOCK	\N	\N	d4b90842-1f73-49b6-a5d8-a14c0b70f6e7	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
00bca55b-cd78-46aa-ae5f-ecec54c805b5	PI-30A3018994A3	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.812269	IN_STOCK	\N	\N	5c18cbb6-b128-477a-9b60-f031c5dfb12f	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
1bee25d3-4030-4dec-be55-8b1dc37cf46c	PI-0D970F8B61CA	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.870486	IN_STOCK	\N	\N	00cd255a-ecc3-4c44-ac18-32e164e57751	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
e74a1043-a815-45d1-958d-3bb8f32adb00	PI-BE9B44CCFEF3	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.924429	IN_STOCK	\N	\N	0f9ae974-a71e-4753-aa68-35169233aa34	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
444f0390-7b19-4aea-8704-6c53efe51cf0	PI-4D94612968C1	\N	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	2026-12-24 18:40:43.982693	IN_STOCK	\N	\N	33e5f95d-634b-4a47-869f-ac13b553e084	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N
\.


--
-- Data for Name: part_type; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.part_type (id, tenant_id, category_id, name, description, created_at) FROM stdin;
be6d09fd-40ea-4252-968d-7156bc39a0ae	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Anti-Reversal Latch	\N	\N
29fce8a9-a986-4cf5-aaae-b48809cd2b8c	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Bushing	\N	\N
704f30af-2707-4d87-815a-d77895949594	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Cylinder	\N	\N
b49b79c5-d1ab-4172-9f7c-c78717c6f9b6	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Cylinder Head	\N	\N
dbfe0030-d844-456c-8d5b-5b5d1614647c	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Gear Set	\N	\N
257c65be-75a6-477b-9fd3-6de7ec793fae	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Gearbox Shell	\N	\N
3b317c71-4bd9-4c12-9d73-70bce9d25578	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Motor Cage	\N	\N
91439b5e-fcbb-4ade-8282-1bcafd968019	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Nozzle	\N	\N
11d0b7a9-e493-4262-826a-9587afb3c829	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Pinion Gear	\N	\N
14290baa-e528-4f35-aa4c-bbb7677b0105	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Piston	\N	\N
6d3eb37e-739f-486a-91ff-40bb44e5ab75	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Piston Head	\N	\N
a2303ed9-d556-47bf-8b83-d2012ebd9b73	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Spring	\N	\N
9a2975e0-aceb-4ace-b62a-5dfd3434f5c5	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Spring Guide	\N	\N
c234b713-f8f2-4429-8f21-dfc0c667570b	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Tappet Plate	\N	\N
b0d3f9a7-f03a-49ef-a110-864c0df8b277	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Trigger Assembly	\N	\N
2cad9764-65d2-4e62-8d0e-6ee77895dc40	aa950bb6-cb01-41ca-b134-56bb42b730bc	03aaf61c-18eb-40a4-96a6-3c7918878845	Grip	\N	\N
447df97b-d41e-414f-93c3-b493a652ed8f	aa950bb6-cb01-41ca-b134-56bb42b730bc	03aaf61c-18eb-40a4-96a6-3c7918878845	Hop-up Bucking	\N	\N
99f67703-6e3f-47e7-8752-f5f38a931c47	aa950bb6-cb01-41ca-b134-56bb42b730bc	03aaf61c-18eb-40a4-96a6-3c7918878845	Hop-up Unit	\N	\N
abe774f4-5121-4a6f-8b1f-72caaae95ef2	aa950bb6-cb01-41ca-b134-56bb42b730bc	03aaf61c-18eb-40a4-96a6-3c7918878845	Inner Barrel	\N	\N
d7e5e8cf-4103-4a0b-bcc7-ddffedf4128a	aa950bb6-cb01-41ca-b134-56bb42b730bc	03aaf61c-18eb-40a4-96a6-3c7918878845	Outer Barrel	\N	\N
29d9d916-b693-47ad-937e-3ec45a7c4a95	aa950bb6-cb01-41ca-b134-56bb42b730bc	03aaf61c-18eb-40a4-96a6-3c7918878845	Rail System	\N	\N
8a508a0a-f149-4847-872f-d39254e74cdc	aa950bb6-cb01-41ca-b134-56bb42b730bc	03aaf61c-18eb-40a4-96a6-3c7918878845	Receiver (Lower)	\N	\N
801a6007-b55f-4153-b48a-c27e6d9b0188	aa950bb6-cb01-41ca-b134-56bb42b730bc	03aaf61c-18eb-40a4-96a6-3c7918878845	Receiver (Upper)	\N	\N
fa1679de-3bcd-4e7f-b710-75d0c1e9ab3e	aa950bb6-cb01-41ca-b134-56bb42b730bc	03aaf61c-18eb-40a4-96a6-3c7918878845	Stock	\N	\N
c35d3e38-2246-4469-98e1-4051f2fad562	aa950bb6-cb01-41ca-b134-56bb42b730bc	4fa52756-b5fc-486a-9613-073546d0b79c	Battery (LiPo)	\N	\N
833f07fb-e0dd-4eee-a99d-9e504dadec31	aa950bb6-cb01-41ca-b134-56bb42b730bc	4fa52756-b5fc-486a-9613-073546d0b79c	Battery (NiMH)	\N	\N
ecc450f9-3325-4792-826d-cc1f80a0e7d9	aa950bb6-cb01-41ca-b134-56bb42b730bc	4fa52756-b5fc-486a-9613-073546d0b79c	Charger	\N	\N
dd15b1f0-92f3-4dbd-9838-c8a161d9fbd2	aa950bb6-cb01-41ca-b134-56bb42b730bc	4fa52756-b5fc-486a-9613-073546d0b79c	MOSFET	\N	\N
f451abd1-a10d-465b-a3c4-44a8a27203f7	aa950bb6-cb01-41ca-b134-56bb42b730bc	4fa52756-b5fc-486a-9613-073546d0b79c	Motor	\N	\N
02137e20-4b1c-4e6e-aa75-277d3a463648	aa950bb6-cb01-41ca-b134-56bb42b730bc	4fa52756-b5fc-486a-9613-073546d0b79c	Trigger Switch	\N	\N
cec1c054-7394-4601-92b5-66876fbfcbff	aa950bb6-cb01-41ca-b134-56bb42b730bc	4fa52756-b5fc-486a-9613-073546d0b79c	Wiring Harness	\N	\N
eeda6501-5f12-4e85-bcb1-c80101694eea	aa950bb6-cb01-41ca-b134-56bb42b730bc	82c2d44f-b5ca-4e7e-abe8-9fea934c53bc	Drum Magazine	\N	\N
f81f1f5b-d336-430a-a128-23c404bab1bd	aa950bb6-cb01-41ca-b134-56bb42b730bc	82c2d44f-b5ca-4e7e-abe8-9fea934c53bc	Hi-cap Magazine	\N	\N
aa1ef213-5d18-423e-b8bc-ed6ef6ffe52f	aa950bb6-cb01-41ca-b134-56bb42b730bc	82c2d44f-b5ca-4e7e-abe8-9fea934c53bc	Low-cap Magazine	\N	\N
a050722c-8a2c-4e51-bbbe-34629ddd65ae	aa950bb6-cb01-41ca-b134-56bb42b730bc	82c2d44f-b5ca-4e7e-abe8-9fea934c53bc	Mid-cap Magazine	\N	\N
7eec7299-c7b7-4636-8f10-e91a1a133e21	aa950bb6-cb01-41ca-b134-56bb42b730bc	83f25150-4908-4a33-ad72-7a46d7a52bbb	BB 0.20g	\N	\N
ba20245b-ea04-438a-814f-22538fcbaae2	aa950bb6-cb01-41ca-b134-56bb42b730bc	83f25150-4908-4a33-ad72-7a46d7a52bbb	BB 0.25g	\N	\N
b61f0aaa-6010-4d0f-8900-d57ea14d0bc3	aa950bb6-cb01-41ca-b134-56bb42b730bc	83f25150-4908-4a33-ad72-7a46d7a52bbb	BB 0.28g	\N	\N
181cbe28-2a98-4b85-8981-820d02f530da	aa950bb6-cb01-41ca-b134-56bb42b730bc	83f25150-4908-4a33-ad72-7a46d7a52bbb	CO2 Cartridge 12g	\N	\N
65caaffa-a147-4334-be8d-268c6d7f5d16	aa950bb6-cb01-41ca-b134-56bb42b730bc	83f25150-4908-4a33-ad72-7a46d7a52bbb	Green Gas	\N	\N
7aa90b54-702b-4a18-b433-d2716d6e2f1f	aa950bb6-cb01-41ca-b134-56bb42b730bc	16a1f51c-31d3-45f9-abac-8a35951bd51a	Flashlight	\N	\N
6d3a3915-a590-469f-8c03-0dc2c1ebc74a	aa950bb6-cb01-41ca-b134-56bb42b730bc	16a1f51c-31d3-45f9-abac-8a35951bd51a	Foregrip	\N	\N
359162ef-5e7b-4c2a-a757-b1f5b7f4c640	aa950bb6-cb01-41ca-b134-56bb42b730bc	16a1f51c-31d3-45f9-abac-8a35951bd51a	Magnified Scope	\N	\N
35f93c4e-794b-42a2-a1a9-c1be73943268	aa950bb6-cb01-41ca-b134-56bb42b730bc	16a1f51c-31d3-45f9-abac-8a35951bd51a	Red Dot Sight	\N	\N
554df931-757f-4038-8a5d-965c8682981e	aa950bb6-cb01-41ca-b134-56bb42b730bc	16a1f51c-31d3-45f9-abac-8a35951bd51a	Sling	\N	\N
c17db849-5032-4540-927c-4827de3b86c5	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Anti-Reversal Latch	\N	\N
a7bb7ae8-2964-454e-bcc5-dd25b45c23d2	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Bushing	\N	\N
c13693be-65cb-41e3-a99f-163128043e9a	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Cylinder	\N	\N
00cea7eb-694a-4851-9b76-0070a386393a	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Cylinder Head	\N	\N
37c65ca5-ed07-496d-a0f1-4c8623bd56bf	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Gear Set	\N	\N
3d824aee-9067-49e7-b4b6-20736dedf177	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Gearbox Shell	\N	\N
d4948cec-a757-4939-a762-918e00922659	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Motor Cage	\N	\N
27fa6205-592c-42f6-a723-72ac8c887aec	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Nozzle	\N	\N
f0ad6ec0-95ef-4a65-8f3d-7e8a117b6807	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Pinion Gear	\N	\N
537501df-6c58-4221-bb4e-4c62fc664909	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Piston	\N	\N
6485debc-f789-45aa-bebc-af0a8feaf2bf	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Piston Head	\N	\N
c5c06c62-d14e-4333-b267-6719cfd09c34	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Spring	\N	\N
1dc1b207-2902-45d9-be6e-6ff1d85923e0	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Spring Guide	\N	\N
19e3d618-f3e2-4469-85b2-30d93ef78554	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Tappet Plate	\N	\N
309c54f4-a435-48cd-ad2b-cb9ff5f9a85c	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Trigger Assembly	\N	\N
c74b3b45-29b6-4198-9b76-fc83a186358a	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	6dfc3032-2bf0-4d84-bda4-744fcf72889f	Grip	\N	\N
5e2d9386-0350-4164-a116-12d2090851af	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	6dfc3032-2bf0-4d84-bda4-744fcf72889f	Hop-up Bucking	\N	\N
b61fcae4-693e-4a27-8881-1f4b7560a0e8	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	6dfc3032-2bf0-4d84-bda4-744fcf72889f	Hop-up Unit	\N	\N
4f5c0a71-96c7-4fc4-87a4-4e226c72c2ea	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	6dfc3032-2bf0-4d84-bda4-744fcf72889f	Inner Barrel	\N	\N
95bd4531-f6cd-4cd6-a939-4ece26571afa	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	6dfc3032-2bf0-4d84-bda4-744fcf72889f	Outer Barrel	\N	\N
e6f27853-dcc3-4c74-8334-74ef4a66c347	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	6dfc3032-2bf0-4d84-bda4-744fcf72889f	Rail System	\N	\N
d27f221d-b075-42f3-b3ab-80e60d891d19	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	6dfc3032-2bf0-4d84-bda4-744fcf72889f	Receiver (Lower)	\N	\N
76c11475-0d77-4c02-a934-8a1279903576	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	6dfc3032-2bf0-4d84-bda4-744fcf72889f	Receiver (Upper)	\N	\N
b3e6fe24-8c2a-42d0-9600-2d69660946b6	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	6dfc3032-2bf0-4d84-bda4-744fcf72889f	Stock	\N	\N
e230df42-1a08-4eef-ac3e-2c84f60e7f3b	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	81fcaf46-69f5-40a6-909a-cb5e94121a79	Battery (LiPo)	\N	\N
8e69105f-f1fe-4120-bd63-10bfced54575	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	81fcaf46-69f5-40a6-909a-cb5e94121a79	Battery (NiMH)	\N	\N
c2cdb579-579e-4021-8fdf-dfd68f9ddd9d	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	81fcaf46-69f5-40a6-909a-cb5e94121a79	Charger	\N	\N
f1da9760-a68c-4108-8edb-fe8d526e2934	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	81fcaf46-69f5-40a6-909a-cb5e94121a79	MOSFET	\N	\N
53cbc982-b4e3-49e6-8da6-664b24622a06	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	81fcaf46-69f5-40a6-909a-cb5e94121a79	Motor	\N	\N
913ea4ef-d97f-4573-95bd-65eb9e1a4906	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	81fcaf46-69f5-40a6-909a-cb5e94121a79	Trigger Switch	\N	\N
27d8a208-6310-4a57-9b1e-4708957a769e	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	81fcaf46-69f5-40a6-909a-cb5e94121a79	Wiring Harness	\N	\N
3a1c02f3-700f-4f1e-9554-4c61c3d734da	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	aae2336e-14a1-4b49-a9b0-a3108abc2428	Drum Magazine	\N	\N
5547ca18-4281-45ca-b389-fce3e220b88d	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	aae2336e-14a1-4b49-a9b0-a3108abc2428	Hi-cap Magazine	\N	\N
d2a732c2-8cc5-4542-a2f9-f13c9f8d11b6	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	aae2336e-14a1-4b49-a9b0-a3108abc2428	Low-cap Magazine	\N	\N
273aa3f4-79f8-4338-bfac-4aec7cfa69a7	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	aae2336e-14a1-4b49-a9b0-a3108abc2428	Mid-cap Magazine	\N	\N
120f96ed-932e-4ed8-989e-bf688c5c5f8c	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	7eb21507-4e8a-4b5e-ad97-54b4141499d9	BB 0.20g	\N	\N
77ec3bad-ee40-48a1-8546-c163490ca443	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	7eb21507-4e8a-4b5e-ad97-54b4141499d9	BB 0.25g	\N	\N
1f363505-5134-4c8f-ad31-9252b18a2bac	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	7eb21507-4e8a-4b5e-ad97-54b4141499d9	BB 0.28g	\N	\N
761b3963-3925-4419-83c1-7c24a7b8763b	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	7eb21507-4e8a-4b5e-ad97-54b4141499d9	CO2 Cartridge 12g	\N	\N
217c3eec-ff31-4c86-89b9-154608a86d5e	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	7eb21507-4e8a-4b5e-ad97-54b4141499d9	Green Gas	\N	\N
a0faa083-9705-44e3-a0e0-2841adbe3db6	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	c87df39a-24bb-4f03-896d-ffe64252e4dc	Flashlight	\N	\N
3c9ef432-3ce6-47fb-96de-663dc776b9a5	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	c87df39a-24bb-4f03-896d-ffe64252e4dc	Foregrip	\N	\N
a4bd628b-d0f0-4ba3-ab48-badc486e731a	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	c87df39a-24bb-4f03-896d-ffe64252e4dc	Magnified Scope	\N	\N
d635a18b-741e-420f-9348-27b10f58ddac	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	c87df39a-24bb-4f03-896d-ffe64252e4dc	Red Dot Sight	\N	\N
337b21de-cbaf-42cd-a53d-bbe41e6b6334	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	c87df39a-24bb-4f03-896d-ffe64252e4dc	Sling	\N	\N
2a43edc1-72fe-49e3-8457-cfda9289e31d	aa950bb6-cb01-41ca-b134-56bb42b730bc	00a23f4e-cd81-44c4-8ef6-3f7a95887327	Test Gear	test	2026-10-30 00:13:52.122886
7b599398-641a-4b94-8728-66ee9415bc4c	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Sear	\N	2026-12-24 18:39:37.085585
3f740382-0702-4691-8c51-5a1a603a3752	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	aae2336e-14a1-4b49-a9b0-a3108abc2428	GBB Pistol Magazine	\N	2026-12-24 18:39:37.085585
7e6141c2-421e-47c9-b256-ee6a5cdcd623	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Hammer Spring	\N	2026-12-24 18:39:37.085585
355175cc-03e2-44eb-9e1a-7f6130ffcf1f	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	6dfc3032-2bf0-4d84-bda4-744fcf72889f	Hop-up Arm	\N	2026-12-24 18:39:37.085585
fbf06ea8-90ca-42f0-abb0-878b3eee3ee1	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	6dfc3032-2bf0-4d84-bda4-744fcf72889f	Rear Sight	\N	2026-12-24 18:39:37.085585
ae58e094-80f1-4698-835d-58a0aa2ebc06	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Nozzle Return Spring	\N	2026-12-24 18:39:37.085585
72ea91dd-1fe7-4564-8c9f-12113f09c499	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	6dfc3032-2bf0-4d84-bda4-744fcf72889f	Front Sight	\N	2026-12-24 18:39:37.085585
16695e63-5e6d-4694-b167-87a46b6143ad	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Valve Knocker	\N	2026-12-24 18:39:37.085585
9dc2015d-7506-45a1-bbc1-a5c28c2dc41b	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	Hammer	\N	2026-12-24 18:39:37.085585
\.


--
-- Data for Name: parts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.parts (id, name, category, unit, created_at, brand, expected_lifespan_days, notes, updated_at, tenant_id, current_stock, minimum_stock, reorder_quantity, category_id, part_type_id, active, retired, retired_at, retirement_reason, manual_daily_usage, manual_reorder_point, catalog_part_id, sold_by_hq, mandatory_from_hq, hq_price) FROM stdin;
2264292d-62cc-4c45-9e0d-10db18668417	Outlet2 Test Gear	Internal Mechanical	\N	2026-07-23 01:58:03.543553	TestBrand	\N	\N	2026-07-25 19:31:12.036862	8417979f-b99b-4df6-b1a8-368f791e81fb	6	1	1	00a23f4e-cd81-44c4-8ef6-3f7a95887327	2a43edc1-72fe-49e3-8457-cfda9289e31d	t	f	\N	\N	\N	\N	\N	f	f	\N
12aa2765-7620-4c75-a0a3-728f72a3c743	Green Gas Test Can	Consumable	\N	2026-07-29 03:04:55.919799	\N	\N	\N	2026-07-29 03:04:57.100695	a720623c-28d9-4d6b-b06b-059397718d18	9	5	100	7eb21507-4e8a-4b5e-ad97-54b4141499d9	217c3eec-ff31-4c86-89b9-154608a86d5e	t	f	\N	\N	\N	\N	\N	f	f	\N
7cd76a8a-f8e5-4a08-8241-9e77e352dc44	Case9 Gas ConvFactor	Consumable	\N	2026-07-29 03:14:36.348235	\N	\N	\N	2026-07-29 03:15:24.570015	a720623c-28d9-4d6b-b06b-059397718d18	0	2	50	7eb21507-4e8a-4b5e-ad97-54b4141499d9	217c3eec-ff31-4c86-89b9-154608a86d5e	t	f	\N	\N	0.5000	\N	\N	f	f	\N
8b6608d4-12f4-4163-a9aa-db8398022fc0	Case2 Clamp Test	Consumable	\N	2026-07-29 03:09:01.346988	\N	\N	\N	2026-07-29 03:09:05.275071	a720623c-28d9-4d6b-b06b-059397718d18	4	2	100	7eb21507-4e8a-4b5e-ad97-54b4141499d9	217c3eec-ff31-4c86-89b9-154608a86d5e	t	f	\N	\N	\N	\N	\N	f	f	\N
44a1f28e-0e90-44b4-aeb1-c073d859ab61	Case5 No Data Test	Consumable	\N	2026-07-29 03:13:40.667105	\N	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	2	50	7eb21507-4e8a-4b5e-ad97-54b4141499d9	217c3eec-ff31-4c86-89b9-154608a86d5e	t	f	\N	\N	\N	\N	\N	f	f	\N
24ba1d61-9bd6-47c0-96f9-fe24f92a2b9b	PART1	Internal Mechanical	\N	2026-06-15 20:29:54.826226	a test	999	Karet gelang	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	\N	t	f	\N	\N	\N	\N	\N	f	f	\N
5923a73d-f915-4be8-b60b-3018df0460bc	a test1	Internal Mechanical	\N	2026-07-02 02:39:03.771415	a brand	11	testing category string insert data	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	10	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	\N	t	f	\N	\N	\N	\N	\N	f	f	\N
edf73423-d3de-4e78-be28-2da4dac6c2ea	V3 CNC Motor Cage	Internal Mechanical	\N	2026-05-16 16:02:31.689262	Generic	1460	Aluminum CNC motor cage	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	d4948cec-a757-4939-a762-918e00922659	t	f	\N	\N	\N	\N	\N	f	f	\N
80517433-57e1-4b4f-8dc1-218232e1d807	Piston 14 Teeth	Internal Mechanical	\N	2026-05-16 16:00:25.826025	SHS	300	14 steel teeth piston	2026-07-25 20:17:38.65929	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	537501df-6c58-4221-bb4e-4c62fc664909	t	f	\N	\N	\N	\N	\N	f	f	\N
578402c0-463a-4716-9368-69b324c3eb9f	Piston Head Mushroom	Internal Mechanical	\N	2026-05-16 16:00:20.66949	SHS	365	Mushroom piston head	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	6485debc-f789-45aa-bebc-af0a8feaf2bf	t	f	\N	\N	\N	\N	\N	f	f	\N
8a0f9d15-2674-4470-9384-e1f8694af039	Piston Head Flat Type	Internal Mechanical	\N	2026-07-02 12:02:47.417101	SHS	720	testing category string insert data	2026-07-03 00:20:00.690273	a720623c-28d9-4d6b-b06b-059397718d18	1	0	10	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	6485debc-f789-45aa-bebc-af0a8feaf2bf	t	f	\N	\N	\N	\N	\N	f	f	\N
f8b74d56-f200-4000-b7b2-54758460d3b2	Enhanced Cylinder 100%	Internal Mechanical	\N	2026-05-16 16:00:02.701912	SHS	900	Silver enhanced cylinder	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	c13693be-65cb-41e3-a99f-163128043e9a	t	f	\N	\N	\N	\N	\N	f	f	\N
9f32205b-f64f-443c-b15f-8388614d387f	Cylinder Head Mushroom	Internal Mechanical	\N	2026-05-16 15:59:56.117256	SHS	720	Mushroom dampening head	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	00cea7eb-694a-4851-9b76-0070a386393a	t	f	\N	\N	\N	\N	\N	f	f	\N
7185d422-f179-4961-8f2b-4fe53ddca6e5	Cylinder Head Mushroom Test 2	Internal Mechanical	\N	2026-07-02 02:22:49.67873	ES H ES	120000	Updated by admin	2026-07-02 04:02:12.300714	a720623c-28d9-4d6b-b06b-059397718d18	0	5	20	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	00cea7eb-694a-4851-9b76-0070a386393a	t	f	\N	\N	\N	\N	\N	f	f	\N
2759fad0-6c63-4f44-b85a-84b1da81db1f	Cylinder Head Mushroom Test 2	Internal Mechanical	\N	2026-07-02 02:36:13.855307	ES H ES	120000	Updated by admin	2026-07-02 04:02:37.070595	a720623c-28d9-4d6b-b06b-059397718d18	0	5	20	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	00cea7eb-694a-4851-9b76-0070a386393a	t	f	\N	\N	\N	\N	\N	f	f	\N
effdc7d8-c961-46e8-9b63-a74fb54f179b	Cylinder Head Mushroom Test 2	Internal Mechanical	\N	2026-07-02 02:23:50.446918	ES H ES	120000	Updated by admin	2026-07-16 16:04:03.769773	a720623c-28d9-4d6b-b06b-059397718d18	0	5	20	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	00cea7eb-694a-4851-9b76-0070a386393a	t	f	\N	\N	\N	\N	\N	f	f	\N
87b10bd9-c598-4a93-9ba3-0800b72d1f77	M110 Spring	Internal Mechanical	\N	2026-05-16 16:00:36.512967	SHS	240	Main gearbox spring	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	c5c06c62-d14e-4333-b267-6719cfd09c34	t	f	\N	\N	\N	\N	\N	f	f	\N
9c7b633b-5918-41e8-a29b-a7131129fad2	Spring Guide X-Type	Internal Mechanical	\N	2026-05-16 16:00:43.585725	CYMA	900	X-shape spring guide	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	1dc1b207-2902-45d9-be6e-6ff1d85923e0	t	f	\N	\N	\N	\N	\N	f	f	\N
8f56faea-f30f-4458-9bbb-d623d518665c	V3 Gearbox Shell QD Silver	Internal Mechanical	\N	2026-05-16 15:59:45.052456	CYMA	1460	Quick detach spring gearbox shell	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	3d824aee-9067-49e7-b4b6-20736dedf177	t	f	\N	\N	\N	\N	\N	f	f	\N
9adfb219-3f23-4377-bddb-844d54977fe7	Gearset 13:1	Internal Mechanical	\N	2026-05-16 16:00:48.620938	SHS	720	High speed gear ratio	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	37c65ca5-ed07-496d-a0f1-4c8623bd56bf	t	f	\N	\N	\N	\N	\N	f	f	\N
567330fb-5b64-4d3c-b818-a4819e541204	Tappet Plate Blue	Internal Mechanical	\N	2026-05-16 16:00:32.468326	SHS	365	Blue reinforced tappet plate	2026-06-29 13:18:04.7152	a720623c-28d9-4d6b-b06b-059397718d18	5	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	19e3d618-f3e2-4469-85b2-30d93ef78554	t	f	\N	\N	\N	\N	\N	f	f	\N
30c816b0-6944-4652-a127-a72a8341b52f	AK Nozzle	Internal Mechanical	\N	2026-05-16 15:59:50.500386	SHS	365	Standard SHS nozzle	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	27fa6205-592c-42f6-a723-72ac8c887aec	t	f	\N	\N	\N	\N	\N	f	f	\N
ba950c28-9454-4f64-9797-62cbe560009c	Standard Trigger	Internal Mechanical	\N	2026-05-16 16:02:36.750191	King Arms	900	Default stock trigger	2026-06-30 13:37:50.95838	a720623c-28d9-4d6b-b06b-059397718d18	10	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	309c54f4-a435-48cd-ad2b-cb9ff5f9a85c	t	f	\N	\N	\N	\N	\N	f	f	\N
a17282cf-e43d-4f5e-ae99-a3cda6a0c832	7mm Bushing	Internal Mechanical	\N	2026-05-16 16:02:12.330687	Generic	900	7mm gearbox bushing	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	a7bb7ae8-2964-454e-bcc5-dd25b45c23d2	t	f	\N	\N	\N	\N	\N	f	f	\N
a5da2586-ced7-4017-a1ad-ac561e9efe0e	Pinion Gear D-Shape	Internal Mechanical	\N	2026-05-16 16:00:54.499132	SHS	540	D-shape motor pinion	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	f0ad6ec0-95ef-4a65-8f3d-7e8a117b6807	t	f	\N	\N	\N	\N	\N	f	f	\N
8a2d4326-c54e-4d9d-bff0-7423d9bf3597	RHOP Custom	External Mechanical	\N	2026-05-16 15:59:38.925835	Custom	365	Custom RHOP by Puji	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	6dfc3032-2bf0-4d84-bda4-744fcf72889f	5e2d9386-0350-4164-a116-12d2090851af	t	f	\N	\N	\N	\N	\N	f	f	\N
6da6cf1c-a8d0-40be-9d86-c5edec443670	Hop-Up Rubber Blue Transparent	External Mechanical	\N	2026-05-16 15:59:26.737927	SHS	180	Standard bucking	2026-07-25 20:17:55.656674	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	6dfc3032-2bf0-4d84-bda4-744fcf72889f	5e2d9386-0350-4164-a116-12d2090851af	t	f	\N	\N	\N	\N	\N	f	f	\N
691ffd3c-ba81-41fa-ba3e-705f00512c2e	Karet Hop-up	External Mechanical	\N	2026-05-20 14:50:49.116263	Mapple Leaf	180	Karet Hop-up Mapple Leaf warna hitam 80 derajat	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	6dfc3032-2bf0-4d84-bda4-744fcf72889f	5e2d9386-0350-4164-a116-12d2090851af	t	f	\N	\N	\N	\N	\N	f	f	\N
42af7a38-00f7-4803-987d-b593d8eed52e	AK Hop-Up Chamber Standard Nylon	External Mechanical	\N	2026-05-16 15:59:20.449324	King Arms	900	Default stock chamber	2026-07-28 15:46:44.29314	a720623c-28d9-4d6b-b06b-059397718d18	6	0	\N	6dfc3032-2bf0-4d84-bda4-744fcf72889f	b61fcae4-693e-4a27-8881-1f4b7560a0e8	t	f	\N	\N	\N	\N	\N	f	f	\N
1d1f6fdf-43cb-4fd6-bc2e-5a9d8991100c	Tight Bore Inner Barrel 50cm	External Mechanical	\N	2026-05-16 15:58:40.392484	PDI	720	Silver tight bore barrel for AK platform	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	6dfc3032-2bf0-4d84-bda4-744fcf72889f	4f5c0a71-96c7-4fc4-87a4-4e226c72c2ea	t	f	\N	\N	\N	\N	\N	f	f	\N
f6b11de1-df0d-4d08-a29d-bb3585d24da0	Brushless Motor Blue	Electrical & Electronic	\N	2026-05-16 16:02:25.731316	SoLink	720	Brushless AEG motor	\N	a720623c-28d9-4d6b-b06b-059397718d18	0	0	\N	81fcaf46-69f5-40a6-909a-cb5e94121a79	53cbc982-b4e3-49e6-8da6-664b24622a06	t	f	\N	\N	\N	\N	\N	f	f	\N
60c1fb01-765a-442e-b315-4ceeb2e0b777	Kestrel MOSFET	Electrical & Electronic	\N	2026-05-16 16:02:17.729149	E-Shooter	720	Electronic trigger MOSFET	2026-07-28 13:48:01.641953	a720623c-28d9-4d6b-b06b-059397718d18	16	0	\N	81fcaf46-69f5-40a6-909a-cb5e94121a79	f1da9760-a68c-4108-8edb-fe8d526e2934	t	f	\N	\N	\N	\N	\N	f	f	\N
316d0ebc-df6e-44d7-b6e3-261d8e364d95	Hi-Capa Recoil Spring	Internal Mechanical	\N	2026-12-24 18:40:42.078672	KJW	180	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:42.129771	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	c5c06c62-d14e-4333-b267-6719cfd09c34	t	f	\N	\N	\N	\N	\N	f	f	\N
2a831d81-751d-4ef9-aaa7-71f9292b8d3c	Hi-Capa Recoil Spring Guide Rod	Internal Mechanical	\N	2026-12-24 18:40:29.20427	KJW	730	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:41.840753	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	1dc1b207-2902-45d9-be6e-6ff1d85923e0	t	f	\N	\N	\N	\N	\N	f	f	\N
f0d2ddd5-790d-4465-a6a4-b9e5072a94e5	Hi-Capa Blowback Housing (red)	Internal Mechanical	\N	2026-12-24 18:40:42.261269	Kung Fu CNC	730	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:42.31515	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	537501df-6c58-4221-bb4e-4c62fc664909	t	f	\N	\N	\N	\N	\N	f	f	\N
899b83ed-280f-42c1-a187-5cbcbb446d1f	Hi-Capa Rear Sight	External Mechanical	\N	2026-12-24 18:40:42.408851	KJW	1095	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:42.449914	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	6dfc3032-2bf0-4d84-bda4-744fcf72889f	fbf06ea8-90ca-42f0-abb0-878b3eee3ee1	t	f	\N	\N	\N	\N	\N	f	f	\N
b407fe51-1476-4d07-a3a4-9a7699e8213d	Hi-Capa Slide	External Mechanical	\N	2026-12-24 18:40:42.54537	KJW	1095	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:42.586375	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	6dfc3032-2bf0-4d84-bda4-744fcf72889f	76c11475-0d77-4c02-a934-8a1279903576	t	f	\N	\N	\N	\N	\N	f	f	\N
8d21a2c6-46b3-44a4-a6a6-fdbe1c2f9ab9	Hi-Capa Outer Barrel (ABS)	External Mechanical	\N	2026-12-24 18:40:42.679938	Tokyo Marui	730	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:42.713626	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	6dfc3032-2bf0-4d84-bda4-744fcf72889f	95bd4531-f6cd-4cd6-a939-4ece26571afa	t	f	\N	\N	\N	\N	\N	f	f	\N
a72072db-6228-40d6-801f-6027fb881a0f	Hi-Capa Inner Barrel (brass)	External Mechanical	\N	2026-12-24 18:40:42.801474	KJW	730	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:42.836646	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	6dfc3032-2bf0-4d84-bda4-744fcf72889f	4f5c0a71-96c7-4fc4-87a4-4e226c72c2ea	t	f	\N	\N	\N	\N	\N	f	f	\N
5c18cbb6-b128-477a-9b60-f031c5dfb12f	Hi-Capa Frame	External Mechanical	\N	2026-12-24 18:40:43.801932	KJW	1825	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.827213	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	6dfc3032-2bf0-4d84-bda4-744fcf72889f	d27f221d-b075-42f3-b3ab-80e60d891d19	t	f	\N	\N	\N	\N	\N	f	f	\N
3c3ae84c-1244-4c50-859d-a95d4b2bd8f1	Hi-Capa Hop-up Bucking	External Mechanical	\N	2026-12-24 18:40:42.916053	KJW	120	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:42.98999	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	6dfc3032-2bf0-4d84-bda4-744fcf72889f	5e2d9386-0350-4164-a116-12d2090851af	t	f	\N	\N	\N	\N	\N	f	f	\N
7c9474cb-9093-436d-aa54-ef6ab80fdd64	Hi-Capa Hop-up Arm	External Mechanical	\N	2026-12-24 18:40:43.072477	KJW	730	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.103278	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	6dfc3032-2bf0-4d84-bda4-744fcf72889f	355175cc-03e2-44eb-9e1a-7f6130ffcf1f	t	f	\N	\N	\N	\N	\N	f	f	\N
41cb650f-30ee-4ce2-b7ac-7a884ef13408	Hi-Capa Hop-up Chamber	External Mechanical	\N	2026-12-24 18:40:43.175113	KJW	730	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.207567	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	6dfc3032-2bf0-4d84-bda4-744fcf72889f	b61fcae4-693e-4a27-8881-1f4b7560a0e8	t	f	\N	\N	\N	\N	\N	f	f	\N
00cd255a-ecc3-4c44-ac18-32e164e57751	Hi-Capa Trigger	Internal Mechanical	\N	2026-12-24 18:40:43.86039	KJW	1095	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.885346	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	309c54f4-a435-48cd-ad2b-cb9ff5f9a85c	t	f	\N	\N	\N	\N	\N	f	f	\N
0d8a6332-6360-4f85-8a9f-cc95f874a536	Hi-Capa Nozzle Return Spring	Internal Mechanical	\N	2026-12-24 18:40:43.273716	Custom made	180	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.305896	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	ae58e094-80f1-4698-835d-58a0aa2ebc06	t	f	\N	\N	\N	\N	\N	f	f	\N
8d1858a6-5e73-4a8c-becd-f5fd383b0752	Hi-Capa Nozzle EDGE (blue)	Internal Mechanical	\N	2026-12-24 18:40:43.381127	EDGE	365	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.41906	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	27fa6205-592c-42f6-a723-72ac8c887aec	t	f	\N	\N	\N	\N	\N	f	f	\N
e117fd96-79fb-4494-94bb-ad4eea0e7750	Hi-Capa Front Sight	External Mechanical	\N	2026-12-24 18:40:43.488483	KJW	1095	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.519402	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	6dfc3032-2bf0-4d84-bda4-744fcf72889f	72ea91dd-1fe7-4564-8c9f-12113f09c499	t	f	\N	\N	\N	\N	\N	f	f	\N
0f9ae974-a71e-4753-aa68-35169233aa34	Hi-Capa Grip	External Mechanical	\N	2026-12-24 18:40:43.9154	KJW	1825	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.939724	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	6dfc3032-2bf0-4d84-bda4-744fcf72889f	c74b3b45-29b6-4198-9b76-fc83a186358a	t	f	\N	\N	\N	\N	\N	f	f	\N
5bff00be-85a1-436c-b61d-16c5d2a04e0e	Hi-Capa Valve Knocker	Internal Mechanical	\N	2026-12-24 18:40:43.552557	KJW	365	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.579536	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	16695e63-5e6d-4694-b167-87a46b6143ad	t	f	\N	\N	\N	\N	\N	f	f	\N
e614540b-70ba-4ebf-b60a-120368ff1fa7	Hi-Capa Hammer	Internal Mechanical	\N	2026-12-24 18:40:43.616574	EnC	730	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.64546	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	9dc2015d-7506-45a1-bbc1-a5c28c2dc41b	t	f	\N	\N	\N	\N	\N	f	f	\N
7fa52d41-42d2-499c-86fc-1e82e6533ecb	Hi-Capa Sear	Internal Mechanical	\N	2026-12-24 18:40:43.682218	EnC	730	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.710863	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	7b599398-641a-4b94-8728-66ee9415bc4c	t	f	\N	\N	\N	\N	\N	f	f	\N
33e5f95d-634b-4a47-869f-ac13b553e084	Hi-Capa GBB Magazine	Magazine	\N	2026-12-24 18:40:43.971595	KJW	365	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.997187	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	aae2336e-14a1-4b49-a9b0-a3108abc2428	3f740382-0702-4691-8c51-5a1a603a3752	t	f	\N	\N	\N	\N	\N	f	f	\N
d4b90842-1f73-49b6-a5d8-a14c0b70f6e7	Hi-Capa Hammer Spring	Internal Mechanical	\N	2026-12-24 18:40:43.745309	KJW	365	Test data: KJW Hi-Capa MKM00227	2026-12-24 18:40:43.769795	a720623c-28d9-4d6b-b06b-059397718d18	0	0	1	1fc395c2-153a-4db2-b7f2-7ea323c4e8ee	7e6141c2-421e-47c9-b256-ee6a5cdcd623	t	f	\N	\N	\N	\N	\N	f	f	\N
\.


--
-- Data for Name: purchase_order_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_order_items (id, po_id, part_id, quantity, price) FROM stdin;
82b6828b-359f-4eb3-90d5-2d110efbed5f	6e3ed986-6464-4df5-8a34-54cf4f61c81f	60c1fb01-765a-442e-b315-4ceeb2e0b777	10	1000000.00
\.


--
-- Data for Name: purchase_order_status_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_order_status_history (id, created_at, updated_at, new_status, previous_status, reason, changed_by, purchase_order_id, automatic, triggered_by, trigger_reference) FROM stdin;
2e69a256-cd48-41bb-b39c-aa6d7ca64304	2026-07-22 17:08:43.924221	2026-07-22 17:08:43.924221	DRAFT	\N	\N	\N	6e3ed986-6464-4df5-8a34-54cf4f61c81f	f	\N	\N
c93b7194-2609-4f99-adb2-1a6636df8d20	2026-07-22 17:10:54.316682	2026-07-22 17:10:54.316682	ORDERED	DRAFT	\N	\N	6e3ed986-6464-4df5-8a34-54cf4f61c81f	f	\N	\N
944ae102-589c-4daa-b24e-bd1e1763ede7	2026-07-22 17:13:28.893032	2026-07-22 17:13:28.893032	RECEIVED	ORDERED	Goods receipt 8cce1259-aca4-4f2e-afde-6953f756626c	\N	6e3ed986-6464-4df5-8a34-54cf4f61c81f	f	\N	\N
\.


--
-- Data for Name: purchase_orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_orders (id, tenant_id, supplier_id, po_number, order_date, status, total_amount, created_at, created_by) FROM stdin;
6e3ed986-6464-4df5-8a34-54cf4f61c81f	a720623c-28d9-4d6b-b06b-059397718d18	a848fd39-cbfc-47f8-a1f4-3771b8556a45	PO-1784714923910	2026-07-22	RECEIVED	10000000.00	2026-07-22 17:08:43.911265	\N
\.


--
-- Data for Name: purchase_request_authorization_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_request_authorization_items (id, authorized_qty, max_value, part_id, pra_id) FROM stdin;
650eaf2e-cded-4dbb-967a-67f67ee8dc7a	100	600000.00	60c1fb01-765a-442e-b315-4ceeb2e0b777	d0ffbfc0-4779-455b-8a0c-38b67dcdad50
87aef6d2-e76d-4f94-9f39-f919bb012139	5	100000000.00	60c1fb01-765a-442e-b315-4ceeb2e0b777	7ef28536-d8b6-43ba-83b3-bde8aa2e6628
b5c86f2d-82ee-4e62-8b6e-7ab456d0b58a	20	100000000.00	60c1fb01-765a-442e-b315-4ceeb2e0b777	cceb6ff3-a586-4795-aabc-00e6bfc36e07
eddc4a42-12af-46ed-aae5-0bb70d57de1d	6	200000.00	42af7a38-00f7-4803-987d-b593d8eed52e	4acc0dfa-37a4-43f2-8331-c70865c616a8
ba4b315d-1b02-4c1e-9390-662524fab034	6	200000.00	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	8ca7fca9-6af3-44a6-a604-df3410663992
\.


--
-- Data for Name: purchase_request_authorization_status_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_request_authorization_status_history (id, created_at, updated_at, new_status, previous_status, reason, changed_by, purchase_request_authorization_id, automatic, triggered_by, trigger_reference) FROM stdin;
3c74b7b9-8048-4ef3-b59c-2598573a7fe2	2026-07-27 16:41:55.69691	2026-07-27 16:41:55.69691	ACTIVE	\N	\N	87526b10-4357-4d4b-a578-de4e1b317d75	d0ffbfc0-4779-455b-8a0c-38b67dcdad50	f	\N	\N
da5080fc-57ab-4fa3-9442-6e3901886a44	2026-07-27 16:41:55.848789	2026-07-27 16:41:55.848789	ACTIVE	\N	\N	87526b10-4357-4d4b-a578-de4e1b317d75	7ef28536-d8b6-43ba-83b3-bde8aa2e6628	f	\N	\N
21e7bf92-7d75-4502-863f-2b370459d0fe	2026-07-27 16:41:55.986225	2026-07-27 16:41:55.986225	ACTIVE	\N	\N	3a6a229b-9797-499c-ba1a-9f48dad36695	cceb6ff3-a586-4795-aabc-00e6bfc36e07	f	\N	\N
305829a4-0077-47a7-96fd-21e789487042	2026-07-27 16:44:47.360465	2026-07-27 16:44:47.360465	FULFILLED	ACTIVE	Recomputed from Realisasi fulfillment	\N	7ef28536-d8b6-43ba-83b3-bde8aa2e6628	f	\N	\N
3e2d3f4d-fcf7-41ff-b047-dbeef0bdd0e4	2026-07-28 15:46:42.098274	2026-07-28 15:46:42.098274	ACTIVE	\N	\N	134b31e0-b277-4bfc-b810-5614f4773684	4acc0dfa-37a4-43f2-8331-c70865c616a8	f	\N	\N
84f8312c-944e-4ca0-83a3-dad47c203642	2026-07-28 15:46:43.179963	2026-07-28 15:46:43.179963	FULFILLED	ACTIVE	Recomputed from Realisasi fulfillment	\N	4acc0dfa-37a4-43f2-8331-c70865c616a8	f	\N	\N
5870e202-0362-4fea-9efd-a4b18b5a5bc3	2026-07-29 03:14:37.2583	2026-07-29 03:14:37.2583	ACTIVE	\N	\N	1af5b908-3a5b-4e98-a2e3-a382bf204c89	8ca7fca9-6af3-44a6-a604-df3410663992	f	\N	\N
2a816fe8-1320-4498-b61e-a9705419d897	2026-07-29 03:14:37.947025	2026-07-29 03:14:37.947025	FULFILLED	ACTIVE	Recomputed from Realisasi fulfillment	\N	8ca7fca9-6af3-44a6-a604-df3410663992	f	\N	\N
\.


--
-- Data for Name: purchase_request_authorizations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_request_authorizations (id, created_at, updated_at, status, approved_by, tenant_id) FROM stdin;
d0ffbfc0-4779-455b-8a0c-38b67dcdad50	2026-07-27 16:41:55.686653	2026-07-27 16:41:55.686653	ACTIVE	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
cceb6ff3-a586-4795-aabc-00e6bfc36e07	2026-07-27 16:41:55.986225	2026-07-27 16:41:55.986225	ACTIVE	3a6a229b-9797-499c-ba1a-9f48dad36695	a720623c-28d9-4d6b-b06b-059397718d18
7ef28536-d8b6-43ba-83b3-bde8aa2e6628	2026-07-27 16:41:55.848789	2026-07-27 16:44:47.360465	FULFILLED	87526b10-4357-4d4b-a578-de4e1b317d75	a720623c-28d9-4d6b-b06b-059397718d18
4acc0dfa-37a4-43f2-8331-c70865c616a8	2026-07-28 15:46:42.093952	2026-07-28 15:46:43.184811	FULFILLED	134b31e0-b277-4bfc-b810-5614f4773684	a720623c-28d9-4d6b-b06b-059397718d18
8ca7fca9-6af3-44a6-a604-df3410663992	2026-07-29 03:14:37.250001	2026-07-29 03:14:37.951602	FULFILLED	1af5b908-3a5b-4e98-a2e3-a382bf204c89	a720623c-28d9-4d6b-b06b-059397718d18
\.


--
-- Data for Name: purchase_request_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_request_items (id, pr_id, part_id, quantity) FROM stdin;
9455109a-0e4f-407d-95dc-c88c2093dcf0	462d1e0d-d5f1-4b3c-8880-af3cc6f20629	60c1fb01-765a-442e-b315-4ceeb2e0b777	2
d6770a7d-c290-4680-b223-9202559ce9cb	77819b5e-68e4-4f37-bc7f-307275246778	60c1fb01-765a-442e-b315-4ceeb2e0b777	100
c06e5160-a86b-40f4-8e06-e0f6a726fca9	2d23c808-971f-4666-b662-b9e0431b937f	60c1fb01-765a-442e-b315-4ceeb2e0b777	5
c43daa42-5ef0-4522-805b-99b4b67774f7	e48a3aa2-4435-44ea-918d-45f87b288df9	60c1fb01-765a-442e-b315-4ceeb2e0b777	20
2b6bd5a3-1352-4d2b-b864-37e9be0124c5	6ccb5178-c123-4808-8af8-3f8761cf8c33	42af7a38-00f7-4803-987d-b593d8eed52e	1
f21618e7-0cd6-493e-8e7d-36722049c986	6dcea281-438e-4872-9287-52336754dc54	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	1
7edf82fb-ecc3-4be0-95e2-69c4bf975865	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	ba950c28-9454-4f64-9797-62cbe560009c	2
e20b2725-127e-4331-ab1f-a755f5dc5fb6	19312aa9-2b9d-4f9b-b599-09f8f1283fc5	7185d422-f179-4961-8f2b-4fe53ddca6e5	2
08db437a-c359-480b-9033-cf67c41b0588	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	80517433-57e1-4b4f-8dc1-218232e1d807	15
2397b8d4-5d6e-4864-942c-76876da48619	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	87b10bd9-c598-4a93-9ba3-0800b72d1f77	15
a63d37f2-72a1-4a6f-98c1-8b5b799767b3	e5a2252d-ad69-4475-83ca-128788343f89	edf73423-d3de-4e78-be28-2da4dac6c2ea	1
844bf8e8-15d4-4dab-bf14-5482fea946fd	e5a2252d-ad69-4475-83ca-128788343f89	8b6608d4-12f4-4163-a9aa-db8398022fc0	2
70410a1b-6870-4413-9e68-6c3ed16c5ca7	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	12aa2765-7620-4c75-a0a3-728f72a3c743	5
5b07e6a8-fa7d-40d0-903e-2a84082576b8	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	42af7a38-00f7-4803-987d-b593d8eed52e	2
da4e5809-6418-44d0-aff4-687f95e12d77	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	a17282cf-e43d-4f5e-ae99-a3cda6a0c832	4
7130d375-404d-4406-89c4-b09650fc197e	bca9e6a9-e74f-4bea-a244-c8bd08bd667f	f6b11de1-df0d-4d08-a29d-bb3585d24da0	2
e100126d-d5af-40aa-b9ee-c3f0d116a436	3bd2909c-6696-4a51-9841-f903719a8bf2	44a1f28e-0e90-44b4-aeb1-c073d859ab61	2
00ed8a7d-a4a7-4340-901b-019833b3d5bd	3bd2909c-6696-4a51-9841-f903719a8bf2	5923a73d-f915-4be8-b60b-3018df0460bc	2
8154470e-83e4-474e-9c31-2102dc1d3433	9e3a25cf-c57b-4548-b51f-dbdce21387e6	42af7a38-00f7-4803-987d-b593d8eed52e	100
3745f6ee-731a-4bf4-ae80-1801b30028ee	b21995ef-6ec8-4027-8870-a45590b0bb52	f6b11de1-df0d-4d08-a29d-bb3585d24da0	1
\.


--
-- Data for Name: purchase_request_status_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_request_status_history (id, created_at, updated_at, new_status, previous_status, reason, changed_by, purchase_request_id) FROM stdin;
21cb33d1-9f95-4dbb-92ea-f02fdcb0f8f3	2026-07-22 16:46:36.473908	2026-07-22 16:46:36.473908	PENDING	\N	\N	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	462d1e0d-d5f1-4b3c-8880-af3cc6f20629
d16bc521-0c0c-4f5d-b406-563f4afa7907	2026-07-22 16:46:56.683454	2026-07-22 16:46:56.683454	APPROVED	PENDING	\N	\N	462d1e0d-d5f1-4b3c-8880-af3cc6f20629
d8d3c54e-d8f0-4f29-a9a3-530f01e6909e	2026-07-22 17:08:43.922578	2026-07-22 17:08:43.922578	ORDERED	APPROVED	Ordered via purchase order PO-1784714923910	\N	462d1e0d-d5f1-4b3c-8880-af3cc6f20629
93f8ca43-c91d-4be5-9826-fc6d92ddd427	2026-07-27 16:38:07.539186	2026-07-27 16:38:07.539186	PENDING	\N	\N	4c15fa8d-df65-49ff-8669-c0bfa2f351cf	77819b5e-68e4-4f37-bc7f-307275246778
de65f0e6-4db2-409c-be97-62e27488e8bf	2026-07-27 16:38:08.021386	2026-07-27 16:38:08.021386	APPROVED	PENDING	\N	\N	77819b5e-68e4-4f37-bc7f-307275246778
edc64201-d534-4c0c-b656-c9f5b6e91950	2026-07-27 16:38:08.253593	2026-07-27 16:38:08.253593	PENDING	\N	\N	4c15fa8d-df65-49ff-8669-c0bfa2f351cf	2d23c808-971f-4666-b662-b9e0431b937f
bcb57720-4e16-4dcd-9e61-7d103f85c8f0	2026-07-27 16:38:08.632625	2026-07-27 16:38:08.632625	APPROVED	PENDING	\N	\N	2d23c808-971f-4666-b662-b9e0431b937f
2c4b1b6f-2001-401f-b697-787c8f7cec89	2026-07-27 16:38:08.824711	2026-07-27 16:38:08.824711	PENDING	\N	\N	4c15fa8d-df65-49ff-8669-c0bfa2f351cf	e48a3aa2-4435-44ea-918d-45f87b288df9
242d9ff8-8d38-4b74-b4b9-96fda9b5e29e	2026-07-27 16:38:09.29506	2026-07-27 16:38:09.29506	APPROVED	PENDING	\N	\N	e48a3aa2-4435-44ea-918d-45f87b288df9
3be8ea27-c14b-4334-ad0c-c58726c761ea	2026-07-28 15:46:41.178835	2026-07-28 15:46:41.178835	PENDING	\N	\N	e8c905e4-a07e-4183-ab47-7a18d0ef64ae	6ccb5178-c123-4808-8af8-3f8761cf8c33
e3f09de2-3268-4bfe-8d1c-4a811d453280	2026-07-28 15:46:41.890992	2026-07-28 15:46:41.890992	APPROVED	PENDING	\N	\N	6ccb5178-c123-4808-8af8-3f8761cf8c33
993c57b7-baf1-4fd3-979c-455daddf352e	2026-07-29 03:14:36.747735	2026-07-29 03:14:36.747735	PENDING	\N	\N	34191b8e-4292-478c-8aa9-92fd41968bd5	6dcea281-438e-4872-9287-52336754dc54
a6961dc0-2a7a-4151-b366-e21546f7fc75	2026-07-29 03:14:37.133649	2026-07-29 03:14:37.133649	APPROVED	PENDING	\N	\N	6dcea281-438e-4872-9287-52336754dc54
b26f736e-98fb-4af2-a809-b96b584f4ed6	2026-11-15 17:51:20.048972	2026-11-15 17:51:20.048972	PENDING	\N	\N	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	19312aa9-2b9d-4f9b-b599-09f8f1283fc5
028db775-92f7-44ca-8d66-9410c072f322	2026-11-15 17:51:31.017821	2026-11-15 17:51:31.017821	PENDING	\N	\N	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2
d7df5450-1ad1-4593-81e5-3c4381163643	2026-11-15 18:22:02.87723	2026-11-15 18:22:02.87723	PENDING	\N	\N	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	e5a2252d-ad69-4475-83ca-128788343f89
26e38ed1-b1e3-4605-9ebf-c7f0ff5dfbd8	2026-11-15 18:26:26.270549	2026-11-15 18:26:26.270549	PENDING	\N	\N	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	bca9e6a9-e74f-4bea-a244-c8bd08bd667f
69a54101-d705-43f2-8a2c-45e95140b09f	2026-11-15 19:16:44.084627	2026-11-15 19:16:44.084627	PENDING	\N	\N	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	3bd2909c-6696-4a51-9841-f903719a8bf2
8e2fb4ef-6b4b-4724-aca0-42254cfceb4a	2026-11-15 19:17:39.976758	2026-11-15 19:17:39.976758	APPROVED	PENDING	\N	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	3bd2909c-6696-4a51-9841-f903719a8bf2
47b321f6-785a-4185-ad8d-44d0bb9738bb	2026-11-15 19:18:30.232719	2026-11-15 19:18:30.232719	APPROVED	PENDING	\N	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	bca9e6a9-e74f-4bea-a244-c8bd08bd667f
65340aee-f90f-40a6-bfbc-a045f20ec72b	2026-11-15 19:19:35.772948	2026-11-15 19:19:35.772948	APPROVED	PENDING	\N	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	e5a2252d-ad69-4475-83ca-128788343f89
86649631-e7b1-40a1-9958-9eec93783609	2026-11-15 19:19:42.11196	2026-11-15 19:19:42.11196	APPROVED	PENDING	\N	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	d95d7b5d-ca2d-4de6-8e58-bf7130f384d2
1f135517-2fe2-452f-b24b-1a6e2fd2f412	2026-11-15 19:19:47.529185	2026-11-15 19:19:47.529185	APPROVED	PENDING	\N	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	19312aa9-2b9d-4f9b-b599-09f8f1283fc5
9de5868c-2aef-4cf6-8def-9fbe1e9fbb3e	2026-11-15 19:32:28.390783	2026-11-15 19:32:28.390783	CANCELLED	APPROVED	nono ya	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	3bd2909c-6696-4a51-9841-f903719a8bf2
edd5e317-1e82-43e4-8c58-399ed3056539	2026-11-15 19:33:10.058127	2026-11-15 19:33:10.058127	PENDING	\N	\N	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	9e3a25cf-c57b-4548-b51f-dbdce21387e6
7c03c1e4-a9c9-41e5-be90-74778be735d4	2026-11-15 19:33:19.963914	2026-11-15 19:33:19.963914	APPROVED	PENDING	\N	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	9e3a25cf-c57b-4548-b51f-dbdce21387e6
cc0be1f4-1abf-4680-a6bc-a165e4b439bd	2026-11-15 19:33:36.963496	2026-11-15 19:33:36.963496	CANCELLED	APPROVED	no no	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	9e3a25cf-c57b-4548-b51f-dbdce21387e6
ea38f2cf-5b95-4e65-aa9b-d3fba62f4788	2026-11-15 19:44:51.994959	2026-11-15 19:44:51.994959	PENDING	\N	\N	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	b21995ef-6ec8-4027-8870-a45590b0bb52
a600c5f0-5168-43e0-b0d8-65b362fb9498	2026-11-15 19:44:58.767481	2026-11-15 19:44:58.767481	APPROVED	PENDING	\N	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	b21995ef-6ec8-4027-8870-a45590b0bb52
\.


--
-- Data for Name: purchase_requests; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_requests (id, tenant_id, requested_by, status, created_at, po_id, pra_id) FROM stdin;
462d1e0d-d5f1-4b3c-8880-af3cc6f20629	a720623c-28d9-4d6b-b06b-059397718d18	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	ORDERED	2026-07-22 16:46:36.458589	6e3ed986-6464-4df5-8a34-54cf4f61c81f	\N
77819b5e-68e4-4f37-bc7f-307275246778	a720623c-28d9-4d6b-b06b-059397718d18	4c15fa8d-df65-49ff-8669-c0bfa2f351cf	AUTHORIZED	2026-07-27 16:38:07.532413	\N	d0ffbfc0-4779-455b-8a0c-38b67dcdad50
2d23c808-971f-4666-b662-b9e0431b937f	a720623c-28d9-4d6b-b06b-059397718d18	4c15fa8d-df65-49ff-8669-c0bfa2f351cf	AUTHORIZED	2026-07-27 16:38:08.25142	\N	7ef28536-d8b6-43ba-83b3-bde8aa2e6628
e48a3aa2-4435-44ea-918d-45f87b288df9	a720623c-28d9-4d6b-b06b-059397718d18	4c15fa8d-df65-49ff-8669-c0bfa2f351cf	AUTHORIZED	2026-07-27 16:38:08.822313	\N	cceb6ff3-a586-4795-aabc-00e6bfc36e07
6ccb5178-c123-4808-8af8-3f8761cf8c33	a720623c-28d9-4d6b-b06b-059397718d18	e8c905e4-a07e-4183-ab47-7a18d0ef64ae	AUTHORIZED	2026-07-28 15:46:41.171623	\N	4acc0dfa-37a4-43f2-8331-c70865c616a8
6dcea281-438e-4872-9287-52336754dc54	a720623c-28d9-4d6b-b06b-059397718d18	34191b8e-4292-478c-8aa9-92fd41968bd5	AUTHORIZED	2026-07-29 03:14:36.746347	\N	8ca7fca9-6af3-44a6-a604-df3410663992
bca9e6a9-e74f-4bea-a244-c8bd08bd667f	a720623c-28d9-4d6b-b06b-059397718d18	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	APPROVED	2026-11-15 18:26:26.26336	\N	\N
e5a2252d-ad69-4475-83ca-128788343f89	a720623c-28d9-4d6b-b06b-059397718d18	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	APPROVED	2026-11-15 18:22:02.872034	\N	\N
d95d7b5d-ca2d-4de6-8e58-bf7130f384d2	a720623c-28d9-4d6b-b06b-059397718d18	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	APPROVED	2026-11-15 17:51:31.01182	\N	\N
19312aa9-2b9d-4f9b-b599-09f8f1283fc5	a720623c-28d9-4d6b-b06b-059397718d18	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	APPROVED	2026-11-15 17:51:20.030419	\N	\N
3bd2909c-6696-4a51-9841-f903719a8bf2	a720623c-28d9-4d6b-b06b-059397718d18	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	CANCELLED	2026-11-15 19:16:44.080489	\N	\N
9e3a25cf-c57b-4548-b51f-dbdce21387e6	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	CANCELLED	2026-11-15 19:33:10.055641	\N	\N
b21995ef-6ec8-4027-8870-a45590b0bb52	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	APPROVED	2026-11-15 19:44:51.991761	\N	\N
\.


--
-- Data for Name: realisasi_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.realisasi_items (id, actual_unit_price, allocated_landed_cost, conversion_factor, purchase_uom, purchased_qty, part_id, pra_item_id, realisasi_id) FROM stdin;
13c84202-caac-426e-b565-a6b26ec29aba	100000.00	100000.00	1.00	pcs	1	60c1fb01-765a-442e-b315-4ceeb2e0b777	b5c86f2d-82ee-4e62-8b6e-7ab456d0b58a	90df729d-d6d6-437f-b98c-bae1fc6d6097
2fcea47f-a705-4055-a20c-f1bcd2ed6b60	100000.00	500000.00	1.00	pcs	5	60c1fb01-765a-442e-b315-4ceeb2e0b777	650eaf2e-cded-4dbb-967a-67f67ee8dc7a	c84f3748-374b-470b-b05f-94e2f7583838
64913e52-1bbd-4fb7-8027-9f39339f250e	100000.00	300000.00	1.00	pcs	3	60c1fb01-765a-442e-b315-4ceeb2e0b777	650eaf2e-cded-4dbb-967a-67f67ee8dc7a	00b03b33-3eb4-41b2-9cf4-a26ec9fdbe88
251fce59-19f7-471d-8963-88681cbd03dd	100000.00	300000.00	1.00	pcs	3	60c1fb01-765a-442e-b315-4ceeb2e0b777	87aef6d2-e76d-4f94-9f39-f919bb012139	5247421a-8533-4ee3-9f12-368603aa4d92
1b9f0883-b49d-4bf9-b807-d91fb8a10441	100000.00	300000.00	1.00	pcs	3	60c1fb01-765a-442e-b315-4ceeb2e0b777	87aef6d2-e76d-4f94-9f39-f919bb012139	9aa060e9-7da2-4b7c-bcf9-727829ae4702
02a2fea5-dcbc-4224-b073-a122a0c71952	100000.00	200000.00	1.00	pcs	2	60c1fb01-765a-442e-b315-4ceeb2e0b777	87aef6d2-e76d-4f94-9f39-f919bb012139	2a7f9efb-17bd-44e8-ab35-fc85e407de74
439fb00f-4e18-431d-a7d0-98a6a853da56	100000.00	100000.00	1.00	pcs	1	60c1fb01-765a-442e-b315-4ceeb2e0b777	b5c86f2d-82ee-4e62-8b6e-7ab456d0b58a	094faa88-a9d3-46dd-a331-5f9b26de8edf
00361917-9b8d-442b-9757-c6f88789a933	100000.00	115000.00	1.00	pcs	1	60c1fb01-765a-442e-b315-4ceeb2e0b777	b5c86f2d-82ee-4e62-8b6e-7ab456d0b58a	872b8a5f-a450-4589-9b1d-9dca44e0e731
413edbbd-a60f-4e4a-9b33-f8f901b93d7f	50000.00	120000.00	1.00	pcs	2	60c1fb01-765a-442e-b315-4ceeb2e0b777	b5c86f2d-82ee-4e62-8b6e-7ab456d0b58a	6d617d66-18ca-4554-82b3-27f326b3d85b
9e05f3d4-d222-420a-bd97-2f98713b4244	50000.00	50000.00	1.00	pcs	1	60c1fb01-765a-442e-b315-4ceeb2e0b777	b5c86f2d-82ee-4e62-8b6e-7ab456d0b58a	acd3bf7a-c597-424b-8636-4d019971c3fa
ae89f761-161d-4cce-9e8a-65674076ab5d	50000.00	50000.00	1.00	pcs	1	60c1fb01-765a-442e-b315-4ceeb2e0b777	b5c86f2d-82ee-4e62-8b6e-7ab456d0b58a	13974068-5861-4ef6-80d3-22f3c794e8fe
80208857-7dcb-4bab-86f9-4f96928ab961	142200.00	142200.00	6.00	paket	1	42af7a38-00f7-4803-987d-b593d8eed52e	eddc4a42-12af-46ed-aae5-0bb70d57de1d	98a97fcb-68da-40a8-aff2-248890e1a91a
fdbd7b90-8d84-4e71-8fee-ef7ad72997e8	90000.00	90000.00	6.00	paket	1	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	ba4b315d-1b02-4c1e-9390-662524fab034	3f247932-6b0a-4344-a242-44f39e2696bf
\.


--
-- Data for Name: realisasi_status_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.realisasi_status_history (id, created_at, updated_at, new_status, previous_status, reason, changed_by, realisasi_id) FROM stdin;
68e472fd-8151-4693-897c-3046e84cd99b	2026-07-27 16:42:14.933017	2026-07-27 16:42:14.933017	APPROVED	\N	\N	87526b10-4357-4d4b-a578-de4e1b317d75	90df729d-d6d6-437f-b98c-bae1fc6d6097
23f66616-ab0d-435c-ad3c-cd16248ab93b	2026-07-27 16:42:15.095754	2026-07-27 16:42:15.095754	APPROVED	\N	\N	87526b10-4357-4d4b-a578-de4e1b317d75	c84f3748-374b-470b-b05f-94e2f7583838
32ea0d97-9d40-4ca0-bd4e-6dd3ec3e86b6	2026-07-27 16:44:02.512533	2026-07-27 16:44:02.512533	PENDING_APPROVAL	\N	Exceeds PRA ceiling, escalated for Owner approval	3a6a229b-9797-499c-ba1a-9f48dad36695	00b03b33-3eb4-41b2-9cf4-a26ec9fdbe88
f59c8d4f-002d-4e4f-bced-4bc3a8a76c0d	2026-07-27 16:44:03.015506	2026-07-27 16:44:03.015506	APPROVED	PENDING_APPROVAL	\N	87526b10-4357-4d4b-a578-de4e1b317d75	00b03b33-3eb4-41b2-9cf4-a26ec9fdbe88
f10f568a-7620-42bb-a8aa-37c9399d9673	2026-07-27 16:44:46.472559	2026-07-27 16:44:46.472559	APPROVED	\N	\N	3a6a229b-9797-499c-ba1a-9f48dad36695	5247421a-8533-4ee3-9f12-368603aa4d92
2457fa4b-28ea-42b2-943f-424f1c19c980	2026-07-27 16:44:46.638197	2026-07-27 16:44:46.638197	PENDING_APPROVAL	\N	Exceeds PRA ceiling, escalated for Owner approval	3a6a229b-9797-499c-ba1a-9f48dad36695	9aa060e9-7da2-4b7c-bcf9-727829ae4702
0eeef51a-622f-402c-bf90-4faedc693155	2026-07-27 16:44:47.054803	2026-07-27 16:44:47.054803	FAILED	PENDING_APPROVAL	Seller cancelled the order, stock ran out	3a6a229b-9797-499c-ba1a-9f48dad36695	9aa060e9-7da2-4b7c-bcf9-727829ae4702
9763464d-4bd9-4d31-933a-71aef287de90	2026-07-27 16:44:47.360465	2026-07-27 16:44:47.360465	APPROVED	\N	\N	3a6a229b-9797-499c-ba1a-9f48dad36695	2a7f9efb-17bd-44e8-ab35-fc85e407de74
1030dc2d-8adb-4f79-9d2b-1fcc337b1763	2026-07-27 16:45:52.448697	2026-07-27 16:45:52.448697	APPROVED	\N	\N	87526b10-4357-4d4b-a578-de4e1b317d75	094faa88-a9d3-46dd-a331-5f9b26de8edf
07eeb71a-f183-4d80-9101-7cfb3251e460	2026-07-27 16:45:52.842618	2026-07-27 16:45:52.842618	SUPERSEDED	APPROVED	Forgot to include shipping cost	87526b10-4357-4d4b-a578-de4e1b317d75	094faa88-a9d3-46dd-a331-5f9b26de8edf
4a685885-be78-462a-9b1f-19bc0cb03d29	2026-07-27 16:45:52.851147	2026-07-27 16:45:52.851147	APPROVED	\N	\N	87526b10-4357-4d4b-a578-de4e1b317d75	872b8a5f-a450-4589-9b1d-9dca44e0e731
b6444e43-5f2f-4255-8225-ff8063a1f169	2026-07-28 12:30:38.274978	2026-07-28 12:30:38.274978	APPROVED	\N	\N	87526b10-4357-4d4b-a578-de4e1b317d75	6d617d66-18ca-4554-82b3-27f326b3d85b
8096aaa8-e7c7-4c78-b836-0593e778ed5c	2026-07-28 13:47:59.684701	2026-07-28 13:47:59.684701	APPROVED	\N	\N	87526b10-4357-4d4b-a578-de4e1b317d75	acd3bf7a-c597-424b-8636-4d019971c3fa
93fe0458-da0a-4279-9828-633f995296ca	2026-07-28 13:48:00.858049	2026-07-28 13:48:00.858049	APPROVED	\N	\N	87526b10-4357-4d4b-a578-de4e1b317d75	13974068-5861-4ef6-80d3-22f3c794e8fe
753acd2f-4096-46d9-b904-c5dd5a2e1e17	2026-07-28 15:46:43.170275	2026-07-28 15:46:43.170275	APPROVED	\N	\N	e8c905e4-a07e-4183-ab47-7a18d0ef64ae	98a97fcb-68da-40a8-aff2-248890e1a91a
07c632aa-0b65-4697-8f12-d7dbbbd99272	2026-07-29 03:14:37.934527	2026-07-29 03:14:37.934527	APPROVED	\N	\N	34191b8e-4292-478c-8aa9-92fd41968bd5	3f247932-6b0a-4344-a242-44f39e2696bf
\.


--
-- Data for Name: realisasis; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.realisasis (id, created_at, updated_at, attachments, channel, external_order_ref, insurance, payment_method, payment_ref, platform_voucher, purchased_at, reimbursed_at, reimbursement_status, retro_purchase_flag, seller_discount, service_fee, shipping, status, subtotal, superseded_reason, total_cost, variance_status, approved_by, created_by, pra_id, reimbursed_to, supersedes_id, supplier_id, tenant_id, reimbursement_method, reimbursement_reference, seller_name) FROM stdin;
90df729d-d6d6-437f-b98c-bae1fc6d6097	2026-07-27 16:42:14.925837	2026-07-27 16:42:14.925837	\N	Tokopedia	SEG-TEST-2	0.00	COMPANY_ACCOUNT	\N	0.00	2026-07-27 16:42:14.925234	\N	NOT_APPLICABLE	f	0.00	0.00	0.00	APPROVED	100000.00	\N	100000.00	WITHIN_CEILING	\N	87526b10-4357-4d4b-a578-de4e1b317d75	cceb6ff3-a586-4795-aabc-00e6bfc36e07	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
c84f3748-374b-470b-b05f-94e2f7583838	2026-07-27 16:42:15.095754	2026-07-27 16:42:15.095754	\N	Tokopedia	A1-WITHIN-CEILING	0.00	COMPANY_ACCOUNT	\N	0.00	2026-07-27 16:42:15.095754	\N	NOT_APPLICABLE	f	0.00	0.00	0.00	APPROVED	500000.00	\N	500000.00	WITHIN_CEILING	\N	87526b10-4357-4d4b-a578-de4e1b317d75	d0ffbfc0-4779-455b-8a0c-38b67dcdad50	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
00b03b33-3eb4-41b2-9cf4-a26ec9fdbe88	2026-07-27 16:44:02.511529	2026-07-27 16:44:03.018215	\N	Shopee	A2-ESCALATED	0.00	PERSONAL_REIMBURSABLE	\N	0.00	2026-07-27 16:44:02.510441	\N	PENDING	f	0.00	0.00	0.00	APPROVED	300000.00	\N	300000.00	ESCALATED	87526b10-4357-4d4b-a578-de4e1b317d75	3a6a229b-9797-499c-ba1a-9f48dad36695	d0ffbfc0-4779-455b-8a0c-38b67dcdad50	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
5247421a-8533-4ee3-9f12-368603aa4d92	2026-07-27 16:44:46.472559	2026-07-27 16:44:46.472559	\N	Tokopedia	B1-OK	0.00	COMPANY_ACCOUNT	\N	0.00	2026-07-27 16:44:46.472559	\N	NOT_APPLICABLE	f	0.00	0.00	0.00	APPROVED	300000.00	\N	300000.00	WITHIN_CEILING	\N	3a6a229b-9797-499c-ba1a-9f48dad36695	7ef28536-d8b6-43ba-83b3-bde8aa2e6628	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
9aa060e9-7da2-4b7c-bcf9-727829ae4702	2026-07-27 16:44:46.638197	2026-07-27 16:44:47.060557	\N	Tokopedia	B2-WILL-FAIL	0.00	COMPANY_ACCOUNT	\N	0.00	2026-07-27 16:44:46.638197	\N	NOT_APPLICABLE	f	0.00	0.00	0.00	FAILED	300000.00	\N	300000.00	ESCALATED	\N	3a6a229b-9797-499c-ba1a-9f48dad36695	7ef28536-d8b6-43ba-83b3-bde8aa2e6628	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
2a7f9efb-17bd-44e8-ab35-fc85e407de74	2026-07-27 16:44:47.360465	2026-07-27 16:44:47.360465	\N	Tokopedia	B3-RETRY-OK	0.00	COMPANY_ACCOUNT	\N	0.00	2026-07-27 16:44:47.360465	\N	NOT_APPLICABLE	f	0.00	0.00	0.00	APPROVED	200000.00	\N	200000.00	WITHIN_CEILING	\N	3a6a229b-9797-499c-ba1a-9f48dad36695	7ef28536-d8b6-43ba-83b3-bde8aa2e6628	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
094faa88-a9d3-46dd-a331-5f9b26de8edf	2026-07-27 16:45:52.448697	2026-07-27 16:45:52.842618	\N	Tokopedia	SUPERSEDE-ORIG	0.00	COMPANY_ACCOUNT	\N	0.00	2026-07-27 16:45:52.448697	\N	NOT_APPLICABLE	f	0.00	0.00	0.00	SUPERSEDED	100000.00	Forgot to include shipping cost	100000.00	WITHIN_CEILING	\N	87526b10-4357-4d4b-a578-de4e1b317d75	cceb6ff3-a586-4795-aabc-00e6bfc36e07	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
872b8a5f-a450-4589-9b1d-9dca44e0e731	2026-07-27 16:45:52.849108	2026-07-27 16:45:52.851985	\N	Tokopedia	SUPERSEDE-ORIG-V2	0.00	COMPANY_ACCOUNT	\N	0.00	2026-07-27 16:45:52.849108	\N	NOT_APPLICABLE	f	0.00	0.00	15000.00	APPROVED	100000.00	\N	115000.00	WITHIN_CEILING	\N	87526b10-4357-4d4b-a578-de4e1b317d75	cceb6ff3-a586-4795-aabc-00e6bfc36e07	\N	094faa88-a9d3-46dd-a331-5f9b26de8edf	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
6d617d66-18ca-4554-82b3-27f326b3d85b	2026-07-28 12:30:38.263104	2026-07-28 12:30:38.263104	\N	Tokopedia	LANDEDCOST-TEST	0.00	COMPANY_ACCOUNT	\N	0.00	2026-07-28 12:30:38.258852	\N	NOT_APPLICABLE	f	0.00	0.00	20000.00	APPROVED	100000.00	\N	120000.00	WITHIN_CEILING	\N	87526b10-4357-4d4b-a578-de4e1b317d75	cceb6ff3-a586-4795-aabc-00e6bfc36e07	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
acd3bf7a-c597-424b-8636-4d019971c3fa	2026-07-28 13:47:59.663082	2026-07-28 13:47:59.663082	\N	Tokopedia	NOATTACH-TEST	0.00	COMPANY_ACCOUNT	\N	0.00	2026-07-28 13:47:59.641676	\N	NOT_APPLICABLE	f	0.00	0.00	0.00	APPROVED	50000.00	\N	50000.00	WITHIN_CEILING	\N	87526b10-4357-4d4b-a578-de4e1b317d75	cceb6ff3-a586-4795-aabc-00e6bfc36e07	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
13974068-5861-4ef6-80d3-22f3c794e8fe	2026-07-28 13:48:00.858049	2026-07-28 13:48:00.858049	https://example.com/receipt.pdf	Tokopedia	WITHATTACH-TEST	0.00	COMPANY_ACCOUNT	\N	0.00	2026-07-28 13:48:00.858049	\N	NOT_APPLICABLE	f	0.00	0.00	0.00	APPROVED	50000.00	\N	50000.00	WITHIN_CEILING	\N	87526b10-4357-4d4b-a578-de4e1b317d75	cceb6ff3-a586-4795-aabc-00e6bfc36e07	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
98a97fcb-68da-40a8-aff2-248890e1a91a	2026-07-28 15:46:43.143009	2026-07-28 15:46:43.143009	http://example.com/receipt.jpg	Tokopedia	CONVTEST-6-1785228402	0.00	COMPANY_ACCOUNT	\N	0.00	2026-07-28 15:46:43.143009	\N	NOT_APPLICABLE	f	0.00	0.00	0.00	APPROVED	142200.00	\N	142200.00	WITHIN_CEILING	\N	e8c905e4-a07e-4183-ab47-7a18d0ef64ae	4acc0dfa-37a4-43f2-8331-c70865c616a8	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
3f247932-6b0a-4344-a242-44f39e2696bf	2026-07-29 03:14:37.934527	2026-07-29 03:14:37.934527	http://example.com/r.jpg	Tokopedia	CASE9-1785269677	0.00	COMPANY_ACCOUNT	\N	0.00	2026-07-29 03:14:37.934527	\N	NOT_APPLICABLE	f	0.00	0.00	0.00	APPROVED	90000.00	\N	90000.00	WITHIN_CEILING	\N	34191b8e-4292-478c-8aa9-92fd41968bd5	8ca7fca9-6af3-44a6-a604-df3410663992	\N	\N	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	\N	\N
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (id, name) FROM stdin;
1	admin
2	technician
3	finance
\.


--
-- Data for Name: service_event_parts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.service_event_parts (id, service_event_id, part_id, quantity, cost) FROM stdin;
\.


--
-- Data for Name: service_events; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.service_events (id, tenant_id, airsoft_unit_id, technician_id, status, description, cost, service_date, created_at, updated_at, action_taken, event_type, issue, next_check_date, notes, work_order_id) FROM stdin;
a8224696-4d2b-4894-bb86-db8678564a51	a720623c-28d9-4d6b-b06b-059397718d18	30273c0e-40b9-4cbe-af69-0943fa3e70ec	\N	OPEN	\N	250000.00	2026-05-13	2026-05-13 19:19:02.790165	2026-05-13 19:19:02.790165	Replaced motor	REPAIR	Motor jammed	\N	Tested stable	\N
b199a3ea-1325-46cf-8cd4-7824c8a9d7fa	a720623c-28d9-4d6b-b06b-059397718d18	30273c0e-40b9-4cbe-af69-0943fa3e70ec	\N	OPEN	\N	250000.00	2026-05-13	2026-05-13 19:30:44.489146	2026-05-13 19:30:44.489146	Replaced motor	REPAIR	Motor jammed	\N	Tested stable	\N
0137bf78-a663-408a-b8b7-6bad2fad7b9a	a720623c-28d9-4d6b-b06b-059397718d18	30273c0e-40b9-4cbe-af69-0943fa3e70ec	\N	OPEN	\N	\N	2026-06-10	2026-06-10 14:20:15.947996	2026-06-10 14:20:15.947996	Replaced V3 Gearbox Shell QD Silver with V3 Gearbox Shell QD Silver	REPAIR	Part replacement	\N	\N	\N
94ca0265-b847-4028-953b-d1ed0cf388ae	a720623c-28d9-4d6b-b06b-059397718d18	30273c0e-40b9-4cbe-af69-0943fa3e70ec	\N	OPEN	\N	\N	2026-06-18	2026-06-18 15:53:27.654098	2026-06-18 15:53:27.654098	Replaced Cylinder Head Mushroom with Cylinder Head Mushroom	REPAIR	Part replacement	\N	\N	\N
61ed5eb3-8e7f-4154-9a74-d488e5911daf	a720623c-28d9-4d6b-b06b-059397718d18	30273c0e-40b9-4cbe-af69-0943fa3e70ec	\N	OPEN	\N	\N	2026-07-03	2026-07-03 00:20:00.581546	2026-07-03 00:20:00.581546	Replaced Piston Head Mushroom with Piston Head Flat Type	REPAIR	Part replacement	\N	\N	\N
\.


--
-- Data for Name: stock_adjustment_status_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_adjustment_status_history (id, created_at, updated_at, new_status, previous_status, reason, changed_by, stock_adjustment_id) FROM stdin;
f5fb17b6-624d-446b-83ae-c4de86b966b0	2026-07-23 18:14:46.273266	2026-07-23 18:14:46.273266	PENDING	\N	\N	8c14cc96-e8e4-47f4-aadf-92ca2ad7d361	686a7956-7df4-4793-a1f7-76965e90a00b
266278fa-bfa1-4c78-bc84-e8b1386b45a9	2026-07-23 18:14:59.019241	2026-07-23 18:14:59.019241	APPROVED	PENDING	\N	2eafb813-ea2f-481f-9e58-9f6b479b3aa2	686a7956-7df4-4793-a1f7-76965e90a00b
f23f32c5-cd1f-45a5-9e45-08d4b8c673c8	2026-07-23 18:15:23.084652	2026-07-23 18:15:23.084652	PENDING	\N	\N	8c14cc96-e8e4-47f4-aadf-92ca2ad7d361	e1f5fd7b-c0b4-495b-bcbf-5632081fda41
1572773b-843d-41a8-9d9c-e16bd9ec73ec	2026-07-23 18:15:23.849894	2026-07-23 18:15:23.849894	REJECTED	PENDING	Recount confirmed original count was correct	2eafb813-ea2f-481f-9e58-9f6b479b3aa2	e1f5fd7b-c0b4-495b-bcbf-5632081fda41
\.


--
-- Data for Name: stock_adjustments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_adjustments (id, created_at, updated_at, quantity, reason, status, part_id, requested_by, tenant_id, self_approved) FROM stdin;
686a7956-7df4-4793-a1f7-76965e90a00b	2026-07-23 18:14:46.266992	2026-07-23 18:14:59.019241	5	Employee forgot to scan 5 units on receipt	APPROVED	2264292d-62cc-4c45-9e0d-10db18668417	8c14cc96-e8e4-47f4-aadf-92ca2ad7d361	8417979f-b99b-4df6-b1a8-368f791e81fb	f
e1f5fd7b-c0b4-495b-bcbf-5632081fda41	2026-07-23 18:15:23.084652	2026-07-23 18:15:23.849894	-3	Miscounted, think 3 fewer	REJECTED	2264292d-62cc-4c45-9e0d-10db18668417	8c14cc96-e8e4-47f4-aadf-92ca2ad7d361	8417979f-b99b-4df6-b1a8-368f791e81fb	f
\.


--
-- Data for Name: stock_movements; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_movements (id, tenant_id, part_id, movement_type, quantity, reference_type, reference_id, created_at, before_stock, after_stock, notes, actor_id) FROM stdin;
0a34c0ea-acf8-4c1d-a673-38af6c5fb7ac	a720623c-28d9-4d6b-b06b-059397718d18	567330fb-5b64-4d3c-b818-a4819e541204	ADJUSTMENT	5	MANUAL	\N	2026-06-29 13:18:04.761572	0	5	restock	\N
9eb4ef6c-0106-4f08-842b-72b316770eb0	a720623c-28d9-4d6b-b06b-059397718d18	ba950c28-9454-4f64-9797-62cbe560009c	PURCHASE	10	MANUAL	\N	2026-06-30 13:37:50.94753	0	10	Purchase from online shope	\N
1cc3dc23-2f39-462f-bc77-97fcaa58ab4d	a720623c-28d9-4d6b-b06b-059397718d18	8a0f9d15-2674-4470-9384-e1f8694af039	PURCHASE	2	MANUAL	\N	2026-07-02 14:57:14.923384	0	2	Purchase from online shope	\N
933dc6e9-c675-4dfb-971c-3921c1e5331f	a720623c-28d9-4d6b-b06b-059397718d18	8a0f9d15-2674-4470-9384-e1f8694af039	MAINTENANCE_USAGE	-1	WORK_ORDER	\N	2026-07-03 00:20:00.689269	2	1	Replacement during maintenance	\N
90b4447b-32b8-425e-a03e-8f8f079d115f	a720623c-28d9-4d6b-b06b-059397718d18	60c1fb01-765a-442e-b315-4ceeb2e0b777	PURCHASE	10	PURCHASE	8cce1259-aca4-4f2e-afde-6953f756626c	2026-07-22 17:13:28.886713	0	10	Goods receipt for PO PO-1784714923910	\N
7a522101-b9e5-4e7a-9d43-47ccff094743	a720623c-28d9-4d6b-b06b-059397718d18	60c1fb01-765a-442e-b315-4ceeb2e0b777	ADJUSTMENT	-10	MANUAL	\N	2026-07-25 17:58:34.966892	10	0	test low stock crossing	\N
598b7446-132e-4a4f-b39c-4a26a1118e42	a720623c-28d9-4d6b-b06b-059397718d18	60c1fb01-765a-442e-b315-4ceeb2e0b777	ADJUSTMENT	0	MANUAL	\N	2026-07-25 17:58:53.917043	0	0	no-op, still at 0	\N
5172851d-c8d9-4ce8-afd9-9124daffbb1c	a720623c-28d9-4d6b-b06b-059397718d18	60c1fb01-765a-442e-b315-4ceeb2e0b777	ADJUSTMENT	3	MANUAL	\N	2026-07-25 17:58:54.067019	0	3	restock a bit but still <= min? min is 0 so 3 crosses back above	\N
eab426c9-df4f-49c4-82bb-ae891f0ce236	a720623c-28d9-4d6b-b06b-059397718d18	60c1fb01-765a-442e-b315-4ceeb2e0b777	PURCHASE	3	PURCHASE	81a85975-08cd-4efa-befd-611a2d7ea876	2026-07-27 16:45:08.836277	10	13	Goods receipt for Realisasi B1-OK	\N
1d3206ed-ed67-46a0-b2b8-69a2e0466338	a720623c-28d9-4d6b-b06b-059397718d18	60c1fb01-765a-442e-b315-4ceeb2e0b777	PURCHASE	2	PURCHASE	4048cc8b-5505-4d53-9598-02c05b889736	2026-07-28 12:30:39.114471	13	15	Goods receipt for Realisasi LANDEDCOST-TEST	\N
3594797f-3d5c-4c39-b246-58398d2ff574	a720623c-28d9-4d6b-b06b-059397718d18	60c1fb01-765a-442e-b315-4ceeb2e0b777	PURCHASE	1	PURCHASE	05cd06f2-7172-4860-a496-d1224fe77b6a	2026-07-28 13:48:01.641049	15	16	Goods receipt for Realisasi WITHATTACH-TEST	\N
5634fa62-ab9f-4f17-9385-2966840f1407	a720623c-28d9-4d6b-b06b-059397718d18	42af7a38-00f7-4803-987d-b593d8eed52e	PURCHASE	6	PURCHASE	17b09ecd-30c1-44c4-a864-5cbddbf9e722	2026-07-28 15:46:44.29314	0	6	Goods receipt for Realisasi CONVTEST-6-1785228402	\N
de9dadf5-e5b9-453c-a568-1feb312282f0	a720623c-28d9-4d6b-b06b-059397718d18	12aa2765-7620-4c75-a0a3-728f72a3c743	ADJUSTMENT	10	MANUAL	\N	2026-07-29 03:04:56.276512	0	10	seed for burn rate test	\N
ab8fed13-b80c-404b-9e7d-7b9b7a4b32f8	a720623c-28d9-4d6b-b06b-059397718d18	12aa2765-7620-4c75-a0a3-728f72a3c743	CONSUMABLE_TAKE	-1	PART_INSTANCE	6030b099-2d2d-4d08-b611-78409759d55f	2026-07-29 03:04:57.100695	10	9	Taken via barcode TESTBURN-1785269096	\N
bc9c6821-534d-4233-9575-ff44162f6dda	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	ADJUSTMENT	16	MANUAL	\N	2026-07-29 03:09:01.694802	0	16	seed	\N
aa9590e6-2006-4751-b89f-de4e0885b11a	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	CONSUMABLE_TAKE	-1	PART_INSTANCE	61dd6557-0f4a-4ff4-96b4-c4ed13eb107f	2026-07-29 03:09:02.062684	16	15	Taken via barcode CASE2-1785269341-1	\N
b396d5f6-0b1a-44c6-bc3a-8043ca839177	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	CONSUMABLE_TAKE	-1	PART_INSTANCE	0472ac70-3a38-475e-b790-04d0c5d3c69f	2026-07-29 03:09:02.341057	15	14	Taken via barcode CASE2-1785269342-2	\N
76b6b19c-33ed-480b-a97d-5d7c1d6a5e4b	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	CONSUMABLE_TAKE	-1	PART_INSTANCE	5defcd8d-56db-43b9-b29a-15a244f903a7	2026-07-29 03:09:02.635115	14	13	Taken via barcode CASE2-1785269342-3	\N
f9abc581-6a88-4282-9d86-a6815a26f2e0	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	CONSUMABLE_TAKE	-1	PART_INSTANCE	f18e2a7f-9277-4992-8219-5bed5a88e320	2026-07-29 03:09:02.918879	13	12	Taken via barcode CASE2-1785269342-4	\N
873c6703-922f-457c-82fc-08737d7a3657	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	CONSUMABLE_TAKE	-1	PART_INSTANCE	364b4983-e722-48c4-805d-edb2c68e4ffe	2026-07-29 03:09:03.198174	12	11	Taken via barcode CASE2-1785269342-5	\N
93f28503-3d98-4a45-a989-3d7358b50054	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	CONSUMABLE_TAKE	-1	PART_INSTANCE	f26ce9ad-7b0d-4b9c-8ade-2177ba232a15	2026-07-29 03:09:03.497301	11	10	Taken via barcode CASE2-1785269343-6	\N
6c9b5b27-b25a-49fc-91e2-dfd06e17f86b	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	CONSUMABLE_TAKE	-1	PART_INSTANCE	2770ec5d-7efe-4c68-8ffb-b14dad26224d	2026-07-29 03:09:03.813977	10	9	Taken via barcode CASE2-1785269343-7	\N
7adfe98b-73f9-4723-9d50-61d3f1731347	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	CONSUMABLE_TAKE	-1	PART_INSTANCE	4544377d-1615-49aa-b622-a2b9171e2aa3	2026-07-29 03:09:04.098435	9	8	Taken via barcode CASE2-1785269343-8	\N
02b79843-4372-4a2f-9200-80c5ec97787b	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	CONSUMABLE_TAKE	-1	PART_INSTANCE	19ef2e75-99f3-4096-98ab-4e9f9adb8ab2	2026-07-29 03:09:04.414011	8	7	Taken via barcode CASE2-1785269344-9	\N
f241d69a-4635-4523-bc15-6f974cfb58d2	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	CONSUMABLE_TAKE	-1	PART_INSTANCE	5099956a-c6c1-4570-97a7-aa5b1974172e	2026-07-29 03:09:04.697253	7	6	Taken via barcode CASE2-1785269344-10	\N
62628fec-743a-4f07-82ff-e7685bf49fee	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	CONSUMABLE_TAKE	-1	PART_INSTANCE	7b96cd21-dee9-4d78-a711-12f1bacf3509	2026-07-29 03:09:04.974752	6	5	Taken via barcode CASE2-1785269344-11	\N
03460cd8-48c0-441e-b293-a0d5d6618b07	a720623c-28d9-4d6b-b06b-059397718d18	8b6608d4-12f4-4163-a9aa-db8398022fc0	CONSUMABLE_TAKE	-1	PART_INSTANCE	f3e17847-471a-4899-83e2-5b828bbd53ae	2026-07-29 03:09:05.275071	5	4	Taken via barcode CASE2-1785269345-12	\N
ffbdbcb9-aa4c-4ba1-aded-a4e7886b7014	a720623c-28d9-4d6b-b06b-059397718d18	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	PURCHASE	6	PURCHASE	470a76f2-965e-42ef-b6fa-739f46debeda	2026-07-29 03:14:38.760436	0	6	Goods receipt for Realisasi CASE9-1785269677	\N
367ef045-a773-4e63-aca8-71ecf885c96b	a720623c-28d9-4d6b-b06b-059397718d18	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	CONSUMABLE_TAKE	-1	PART_INSTANCE	162a646a-27f8-4ca4-90bd-a272f54c6e32	2026-07-29 03:15:05.178937	6	5	Taken via barcode CASE9SCAN-1785269704-1	\N
8eb3dede-674e-4187-a33c-0a5075f0ebc0	a720623c-28d9-4d6b-b06b-059397718d18	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	CONSUMABLE_TAKE	-1	PART_INSTANCE	08a1ca49-9239-4249-aae6-4fa45d47161f	2026-07-29 03:15:05.479405	5	4	Taken via barcode CASE9SCAN-1785269705-2	\N
b143f748-d521-4058-9183-af7fc16b944b	a720623c-28d9-4d6b-b06b-059397718d18	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	CONSUMABLE_TAKE	-1	PART_INSTANCE	1034c71d-0cc0-4c4b-a133-05c2e1e00c11	2026-07-29 03:15:05.779466	4	3	Taken via barcode CASE9SCAN-1785269705-3	\N
c5bacad7-75bf-42c5-9ac6-8c744db7d2c2	a720623c-28d9-4d6b-b06b-059397718d18	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	CONSUMABLE_TAKE	-1	PART_INSTANCE	dd366b7e-5d03-4deb-84fa-83e7faa134e2	2026-07-29 03:15:06.096148	3	2	Taken via barcode CASE9SCAN-1785269705-4	\N
62cfeab1-7669-4af9-a256-15f07327b9ea	a720623c-28d9-4d6b-b06b-059397718d18	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	CONSUMABLE_TAKE	-1	PART_INSTANCE	f13eb6e4-e21d-4e0c-acb9-5afcb68b1634	2026-07-29 03:15:06.413426	2	1	Taken via barcode CASE9SCAN-1785269706-5	\N
13445d06-5e86-4d58-bc22-7e8d51b16637	a720623c-28d9-4d6b-b06b-059397718d18	7cd76a8a-f8e5-4a08-8241-9e77e352dc44	CONSUMABLE_TAKE	-1	PART_INSTANCE	e8b31a1c-6a12-4e42-bb3e-8c001cd7a64b	2026-07-29 03:15:06.72807	1	0	Taken via barcode CASE9SCAN-1785269706-6	\N
53fa8cf3-af24-4aac-90d4-65fca6a84749	a720623c-28d9-4d6b-b06b-059397718d18	2a831d81-751d-4ef9-aaa7-71f9292b8d3c	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:41.765753	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
5e0eece0-265a-41a8-bc25-015cc65df881	a720623c-28d9-4d6b-b06b-059397718d18	2a831d81-751d-4ef9-aaa7-71f9292b8d3c	MAINTENANCE_USAGE	-1	UNIT_INSTALL	94c49f48-c205-46b0-85c7-7fe8833eddff	2026-12-24 18:40:41.877294	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
fb2a77de-6f2f-4cdd-b4ce-1ea8d4ee788e	a720623c-28d9-4d6b-b06b-059397718d18	316d0ebc-df6e-44d7-b6e3-261d8e364d95	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:42.098635	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
b69187d0-4524-4c65-bf42-003e618864c0	a720623c-28d9-4d6b-b06b-059397718d18	316d0ebc-df6e-44d7-b6e3-261d8e364d95	MAINTENANCE_USAGE	-1	UNIT_INSTALL	977799d9-dfae-4dd5-88c8-eb880e70c034	2026-12-24 18:40:42.149678	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
a1f9beb5-27e8-403b-897c-e287cd8b3cce	a720623c-28d9-4d6b-b06b-059397718d18	f0d2ddd5-790d-4465-a6a4-b9e5072a94e5	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:42.285485	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
df41a0cb-ed32-4595-8da0-b2b890e9bcc2	a720623c-28d9-4d6b-b06b-059397718d18	f0d2ddd5-790d-4465-a6a4-b9e5072a94e5	MAINTENANCE_USAGE	-1	UNIT_INSTALL	f19d95c2-3507-4aa4-a03c-e713319610bb	2026-12-24 18:40:42.331276	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
b65e2acd-9c56-44e3-8c2b-420c7bbe961c	a720623c-28d9-4d6b-b06b-059397718d18	899b83ed-280f-42c1-a187-5cbcbb446d1f	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:42.423629	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
dfadc139-d53d-4b90-99be-87248c20bc05	a720623c-28d9-4d6b-b06b-059397718d18	899b83ed-280f-42c1-a187-5cbcbb446d1f	MAINTENANCE_USAGE	-1	UNIT_INSTALL	25787953-abbb-4277-a903-3179e8e5349d	2026-12-24 18:40:42.46532	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
b82d0c72-5244-4481-8bc6-32af3d596785	a720623c-28d9-4d6b-b06b-059397718d18	b407fe51-1476-4d07-a3a4-9a7699e8213d	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:42.560842	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
98acde8c-3781-4ec5-b9ae-fb0f5b414b6e	a720623c-28d9-4d6b-b06b-059397718d18	b407fe51-1476-4d07-a3a4-9a7699e8213d	MAINTENANCE_USAGE	-1	UNIT_INSTALL	00c812ad-840d-44d2-8517-728569cfe295	2026-12-24 18:40:42.60133	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
b6ca53a2-1fc6-43de-9d6e-15b882ec47c6	a720623c-28d9-4d6b-b06b-059397718d18	8d21a2c6-46b3-44a4-a6a6-fdbe1c2f9ab9	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:42.693377	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
6ff52c79-7712-4ea3-a240-a287a08dbd03	a720623c-28d9-4d6b-b06b-059397718d18	8d21a2c6-46b3-44a4-a6a6-fdbe1c2f9ab9	MAINTENANCE_USAGE	-1	UNIT_INSTALL	f0c10aeb-f6aa-4202-91c3-2e20a1762158	2026-12-24 18:40:42.726274	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
8a998c91-2b87-4434-9278-63521c161ad3	a720623c-28d9-4d6b-b06b-059397718d18	a72072db-6228-40d6-801f-6027fb881a0f	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:42.813028	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
2e4b3d07-47c5-45f3-b6f5-0fa0d1cff4d4	a720623c-28d9-4d6b-b06b-059397718d18	a72072db-6228-40d6-801f-6027fb881a0f	MAINTENANCE_USAGE	-1	UNIT_INSTALL	d8687d4b-eb7a-49bd-a62e-1215aac4b8fe	2026-12-24 18:40:42.849349	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
d13edd17-e743-4b38-89a1-35ac0df9b520	a720623c-28d9-4d6b-b06b-059397718d18	3c3ae84c-1244-4c50-859d-a95d4b2bd8f1	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:42.965974	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
9267accc-a5c8-4d18-bd21-48e3f8da79f8	a720623c-28d9-4d6b-b06b-059397718d18	3c3ae84c-1244-4c50-859d-a95d4b2bd8f1	MAINTENANCE_USAGE	-1	UNIT_INSTALL	5ef430b0-55c7-4077-9235-90d08eaf3e01	2026-12-24 18:40:43.005356	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
067a3ca2-bdaf-47c5-b945-a07886899f2a	a720623c-28d9-4d6b-b06b-059397718d18	7c9474cb-9093-436d-aa54-ef6ab80fdd64	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.083771	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
11c74293-8160-4d89-915b-ac29bd34b829	a720623c-28d9-4d6b-b06b-059397718d18	7c9474cb-9093-436d-aa54-ef6ab80fdd64	MAINTENANCE_USAGE	-1	UNIT_INSTALL	0227f4e4-425e-48c2-af5a-83a08487f7d5	2026-12-24 18:40:43.112295	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
d830318f-82d2-4718-a4e4-2ea7a20f2c57	a720623c-28d9-4d6b-b06b-059397718d18	41cb650f-30ee-4ce2-b7ac-7a884ef13408	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.187285	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
36f3fab1-52f8-4d18-83e6-8c2f7a309729	a720623c-28d9-4d6b-b06b-059397718d18	41cb650f-30ee-4ce2-b7ac-7a884ef13408	MAINTENANCE_USAGE	-1	UNIT_INSTALL	672ab5f2-581b-44e0-b3b4-88a55f16bfba	2026-12-24 18:40:43.216725	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
6c58c11e-bb07-437b-879e-27bc8044afe2	a720623c-28d9-4d6b-b06b-059397718d18	0d8a6332-6360-4f85-8a9f-cc95f874a536	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.285715	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
442872d9-069c-45a1-9a7f-0b4eb3cd27aa	a720623c-28d9-4d6b-b06b-059397718d18	0d8a6332-6360-4f85-8a9f-cc95f874a536	MAINTENANCE_USAGE	-1	UNIT_INSTALL	44a82f90-34bb-4326-8c32-3d6ac17e0ec3	2026-12-24 18:40:43.315708	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
83a3eb10-6799-465b-b211-7cf353f56384	a720623c-28d9-4d6b-b06b-059397718d18	8d1858a6-5e73-4a8c-becd-f5fd383b0752	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.397466	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
2c6fed3e-5b00-41b4-ae3f-b14c0386b104	a720623c-28d9-4d6b-b06b-059397718d18	8d1858a6-5e73-4a8c-becd-f5fd383b0752	MAINTENANCE_USAGE	-1	UNIT_INSTALL	cb7304fe-8887-4b4c-9744-86692c1d51f8	2026-12-24 18:40:43.428922	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
27df28c3-57b6-4384-9816-c9376beb76dc	a720623c-28d9-4d6b-b06b-059397718d18	e117fd96-79fb-4494-94bb-ad4eea0e7750	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.502243	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
0542585f-0d07-493f-82b5-b48f42565c5c	a720623c-28d9-4d6b-b06b-059397718d18	e117fd96-79fb-4494-94bb-ad4eea0e7750	MAINTENANCE_USAGE	-1	UNIT_INSTALL	b42f05b4-374e-4b63-8112-dbc93a41085f	2026-12-24 18:40:43.52704	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
7b489c4e-83b9-4a6c-b2d1-60b03c36bc8e	a720623c-28d9-4d6b-b06b-059397718d18	5bff00be-85a1-436c-b61d-16c5d2a04e0e	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.563574	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
4f27ab93-3073-4e15-92be-0004eb113bf2	a720623c-28d9-4d6b-b06b-059397718d18	5bff00be-85a1-436c-b61d-16c5d2a04e0e	MAINTENANCE_USAGE	-1	UNIT_INSTALL	441fceed-db8c-4afd-b74b-9ff5d8233659	2026-12-24 18:40:43.588176	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
bb7a8ce6-7f0e-45cb-8dbc-4aa3c6221b5b	a720623c-28d9-4d6b-b06b-059397718d18	e614540b-70ba-4ebf-b60a-120368ff1fa7	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.628648	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
18588171-1e6c-4aab-856a-3d19e38cd7cc	a720623c-28d9-4d6b-b06b-059397718d18	e614540b-70ba-4ebf-b60a-120368ff1fa7	MAINTENANCE_USAGE	-1	UNIT_INSTALL	d0c8c9ac-c988-49f6-a930-a4283730c9c8	2026-12-24 18:40:43.653984	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
d21c146d-5266-4d3c-8093-93e7eade025d	a720623c-28d9-4d6b-b06b-059397718d18	7fa52d41-42d2-499c-86fc-1e82e6533ecb	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.692921	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
f96eb59a-1428-48d5-ac59-1e5a6fd20129	a720623c-28d9-4d6b-b06b-059397718d18	7fa52d41-42d2-499c-86fc-1e82e6533ecb	MAINTENANCE_USAGE	-1	UNIT_INSTALL	3100525c-4071-46a5-bf9d-9495fe501c3b	2026-12-24 18:40:43.718675	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
4a383711-cc66-44ab-a5c7-eb163557668f	a720623c-28d9-4d6b-b06b-059397718d18	d4b90842-1f73-49b6-a5d8-a14c0b70f6e7	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.754771	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
5c233a99-44c7-4681-a7d7-dff7bb7cceed	a720623c-28d9-4d6b-b06b-059397718d18	d4b90842-1f73-49b6-a5d8-a14c0b70f6e7	MAINTENANCE_USAGE	-1	UNIT_INSTALL	087870ec-e005-43a7-b00e-854177c43243	2026-12-24 18:40:43.776465	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
d067351c-a404-43de-8e54-7f5df484f55c	a720623c-28d9-4d6b-b06b-059397718d18	5c18cbb6-b128-477a-9b60-f031c5dfb12f	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.811227	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
5b0c421c-f11f-4811-8d6d-6aabdda0352b	a720623c-28d9-4d6b-b06b-059397718d18	5c18cbb6-b128-477a-9b60-f031c5dfb12f	MAINTENANCE_USAGE	-1	UNIT_INSTALL	fae951b8-324f-431b-86ff-146878253c6b	2026-12-24 18:40:43.834375	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
fae93dda-5645-410c-a811-c944cc243034	a720623c-28d9-4d6b-b06b-059397718d18	00cd255a-ecc3-4c44-ac18-32e164e57751	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.870486	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
8c83f66e-988c-4508-89ca-f4ece3479a32	a720623c-28d9-4d6b-b06b-059397718d18	00cd255a-ecc3-4c44-ac18-32e164e57751	MAINTENANCE_USAGE	-1	UNIT_INSTALL	c60eb93e-cdea-4926-a7eb-e0ac76943fbf	2026-12-24 18:40:43.890863	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
f5be2a1d-d763-48a7-878d-7bd813bb7d25	a720623c-28d9-4d6b-b06b-059397718d18	0f9ae974-a71e-4753-aa68-35169233aa34	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.924429	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
f73abbd9-f0be-48b3-9c30-e9849afbfa7b	a720623c-28d9-4d6b-b06b-059397718d18	0f9ae974-a71e-4753-aa68-35169233aa34	MAINTENANCE_USAGE	-1	UNIT_INSTALL	a8729b4c-b000-4194-8051-aae4751b4aa9	2026-12-24 18:40:43.946542	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
e8f6aca9-52f7-4181-9747-6e991aefeefa	a720623c-28d9-4d6b-b06b-059397718d18	33e5f95d-634b-4a47-869f-ac13b553e084	PURCHASE	1	MANUAL	\N	2026-12-24 18:40:43.982693	0	1	Data repair: Test data: stock for fitting to MKM00227 (Test data: stock for fitting to MKM00227)	7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa
d573c67a-c827-48bd-8a73-535fc0adbd39	a720623c-28d9-4d6b-b06b-059397718d18	33e5f95d-634b-4a47-869f-ac13b553e084	MAINTENANCE_USAGE	-1	UNIT_INSTALL	6218c723-4db7-4fa9-9e7b-8100e4aaed3e	2026-12-24 18:40:44.004092	1	0	Installed on KJW Hi-Capa	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c
\.


--
-- Data for Name: suppliers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.suppliers (id, name, contact, created_at, tenant_id, franchise_centre) FROM stdin;
7489e73a-5322-4c79-a62a-5664bc11e2f1	Airsoft Parts Wholesale Testing	tanugraha.richard@gmail.com	2026-07-22 16:40:00.60652	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	f
92e738e4-6472-4e1f-b506-c3f363eb8335	Megah Sport Jalang	tanugraha.richard@gmail.com	2026-07-22 16:40:21.311716	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	f
b21c060c-d948-43ae-a53c-b602fe4f6a14	Firly Similikiti	tanugraha.richard@gmail.com	2026-07-22 16:40:39.147172	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	f
aa23366f-5536-4962-962b-ccffdbcdbb6e	Hosana Halleluyah Airsoft	tanugraha.richard@gmail.com	2026-07-22 16:40:58.942557	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	f
c99d08f7-7774-482e-8537-eeb734a4f4ca	Logan tot	tanugraha.richard@gmail.com	2026-07-22 16:41:20.305128	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	f
a848fd39-cbfc-47f8-a1f4-3771b8556a45	Tokopedia	tanugraha.richard@gmail.com	2026-07-22 17:06:08.597423	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	f
b8c9640d-0458-4f87-b26f-8a3de871d247	HQ BANDUNG	\N	2026-10-22 12:14:41.936889	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	t
\.


--
-- Data for Name: tenants; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tenants (id, name, created_at, updated_at, code, active, parent_id, monthly_purchase_budget) FROM stdin;
aa950bb6-cb01-41ca-b134-56bb42b730bc	Franchise HQ	2026-07-23 01:57:11.510081	2026-07-23 01:57:11.510081	FRANCHISE_HQ	t	\N	\N
8417979f-b99b-4df6-b1a8-368f791e81fb	Outlet 2	2026-07-23 01:57:23.362166	2026-07-23 01:57:23.362166	OUTLET_2	t	aa950bb6-cb01-41ca-b134-56bb42b730bc	\N
d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	HQ BANDUNG	2026-10-22 12:14:41.936889	2026-10-22 12:14:41.936889	HQ_BANDUNG	t	\N	\N
a720623c-28d9-4d6b-b06b-059397718d18	Blitz Tactical	2026-05-06 22:29:27.571254	2026-10-22 12:14:41.936889	BLITZ_BDG	t	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	\N
\.


--
-- Data for Name: uploads; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.uploads (id, created_at, updated_at, tenant_id, uploaded_by, purpose, object_key, content_type, size_bytes, attached_type, attached_id, attached_at) FROM stdin;
64c430f0-8ffc-47e6-b9c5-49ffd66f3229	2026-12-24 18:40:41.958479	2026-12-24 18:40:41.958479	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	PART_PHOTO	a720623c-28d9-4d6b-b06b-059397718d18/part_photo/64c430f0-8ffc-47e6-b9c5-49ffd66f3229	image/jpeg	31029	PART	2a831d81-751d-4ef9-aaa7-71f9292b8d3c	2026-12-24 18:40:42.036685
55bb4524-bbdf-40d2-af30-82c2b8c0fa66	2026-12-24 18:40:42.191154	2026-12-24 18:40:42.191154	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	PART_PHOTO	a720623c-28d9-4d6b-b06b-059397718d18/part_photo/55bb4524-bbdf-40d2-af30-82c2b8c0fa66	image/jpeg	38506	PART	316d0ebc-df6e-44d7-b6e3-261d8e364d95	2026-12-24 18:40:42.233291
7f223ae1-bc2b-496b-84c3-73d3c64220ec	2026-12-24 18:40:42.366635	2026-12-24 18:40:42.366635	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	PART_PHOTO	a720623c-28d9-4d6b-b06b-059397718d18/part_photo/7f223ae1-bc2b-496b-84c3-73d3c64220ec	image/jpeg	32530	PART	f0d2ddd5-790d-4465-a6a4-b9e5072a94e5	2026-12-24 18:40:42.388177
67bfc4dc-5462-47e7-821e-df2e4e28f159	2026-12-24 18:40:42.502585	2026-12-24 18:40:42.502585	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	PART_PHOTO	a720623c-28d9-4d6b-b06b-059397718d18/part_photo/67bfc4dc-5462-47e7-821e-df2e4e28f159	image/jpeg	21695	PART	899b83ed-280f-42c1-a187-5cbcbb446d1f	2026-12-24 18:40:42.524341
387acf24-9ae3-459b-b3aa-ad37d4f05b3e	2026-12-24 18:40:42.634996	2026-12-24 18:40:42.634996	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	PART_PHOTO	a720623c-28d9-4d6b-b06b-059397718d18/part_photo/387acf24-9ae3-459b-b3aa-ad37d4f05b3e	image/jpeg	38098	PART	b407fe51-1476-4d07-a3a4-9a7699e8213d	2026-12-24 18:40:42.659546
45087e1b-88e0-4b7d-9a10-deef286cad27	2026-12-24 18:40:42.757624	2026-12-24 18:40:42.757624	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	PART_PHOTO	a720623c-28d9-4d6b-b06b-059397718d18/part_photo/45087e1b-88e0-4b7d-9a10-deef286cad27	image/jpeg	23708	PART	8d21a2c6-46b3-44a4-a6a6-fdbe1c2f9ab9	2026-12-24 18:40:42.779399
19e0bce9-b45f-4ae1-b223-f092a3e19fcc	2026-12-24 18:40:42.878954	2026-12-24 18:40:42.878954	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	PART_PHOTO	a720623c-28d9-4d6b-b06b-059397718d18/part_photo/19e0bce9-b45f-4ae1-b223-f092a3e19fcc	image/jpeg	40393	PART	a72072db-6228-40d6-801f-6027fb881a0f	2026-12-24 18:40:42.897923
ed470a30-90ff-4b61-9054-e9b7ebb79111	2026-12-24 18:40:43.034762	2026-12-24 18:40:43.034762	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	PART_PHOTO	a720623c-28d9-4d6b-b06b-059397718d18/part_photo/ed470a30-90ff-4b61-9054-e9b7ebb79111	image/jpeg	26705	PART	3c3ae84c-1244-4c50-859d-a95d4b2bd8f1	2026-12-24 18:40:43.055212
8cdf57f5-ff0a-44f1-a1a1-6527505b307a	2026-12-24 18:40:43.138431	2026-12-24 18:40:43.138431	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	PART_PHOTO	a720623c-28d9-4d6b-b06b-059397718d18/part_photo/8cdf57f5-ff0a-44f1-a1a1-6527505b307a	image/jpeg	36861	PART	7c9474cb-9093-436d-aa54-ef6ab80fdd64	2026-12-24 18:40:43.158436
0e6db267-1812-4efd-978d-47d217641fe5	2026-12-24 18:40:43.241622	2026-12-24 18:40:43.241622	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	PART_PHOTO	a720623c-28d9-4d6b-b06b-059397718d18/part_photo/0e6db267-1812-4efd-978d-47d217641fe5	image/jpeg	36884	PART	41cb650f-30ee-4ce2-b7ac-7a884ef13408	2026-12-24 18:40:43.259933
072ce2d3-4916-41f5-af48-22a1a10a0315	2026-12-24 18:40:43.345072	2026-12-24 18:40:43.345072	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	PART_PHOTO	a720623c-28d9-4d6b-b06b-059397718d18/part_photo/072ce2d3-4916-41f5-af48-22a1a10a0315	image/jpeg	21911	PART	0d8a6332-6360-4f85-8a9f-cc95f874a536	2026-12-24 18:40:43.364408
d1884e94-5191-4cc4-8e0d-ee1295d9dbb5	2026-12-24 18:40:43.45567	2026-12-24 18:40:43.45567	a720623c-28d9-4d6b-b06b-059397718d18	77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	PART_PHOTO	a720623c-28d9-4d6b-b06b-059397718d18/part_photo/d1884e94-5191-4cc4-8e0d-ee1295d9dbb5	image/jpeg	18372	PART	8d1858a6-5e73-4a8c-becd-f5fd383b0752	2026-12-24 18:40:43.472994
\.


--
-- Data for Name: user_profiles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_profiles (user_id, tenant_id, full_name, is_hq, created_at) FROM stdin;
\.


--
-- Data for Name: user_roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_roles (user_id, role_id) FROM stdin;
9be6bef2-2d9c-4cf6-870a-0fde06951139	2
00b23ffe-f73e-4299-893c-7f43213d6c90	2
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, email, password_hash, full_name, created_at, updated_at, role, tenant_id, scope, active, deactivated_at, deactivated_by, deactivation_reason, must_change_password, password_changed_at) FROM stdin;
9be6bef2-2d9c-4cf6-870a-0fde06951139	puji@test.com	$2a$10$VMsqFX.C.Gk9ujTfZSah3.wfxIwNKn2hhEXyWem8gtwXOhWiu6pgy	Puji	2026-06-04 14:14:05.016785	2026-06-04 14:14:05.016785	TECHNICIAN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
00b23ffe-f73e-4299-893c-7f43213d6c90	dian@test.com	$2a$10$YwrU1kNsFlYgkktH0fRUY.pE2e5HWPH1NwnJHXqmaTfgVPj4pFPe2	Dian	2026-06-04 14:28:15.496131	2026-06-04 14:28:15.496131	TECHNICIAN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
fcfd3668-3ce8-447f-bc26-7fc2ebbd6055	outlet2@test.com	$2a$10$n6K97KtdJk82Yo416KnvwemalEfOgZgwuEt4SKc2n0DK4CHLnzfwi	Outlet Two User	2026-07-23 01:57:31.383262	2026-07-23 01:57:31.383262	OPERATOR	8417979f-b99b-4df6-b1a8-368f791e81fb	\N	t	\N	\N	\N	f	\N
8c14cc96-e8e4-47f4-aadf-92ca2ad7d361	operator_test@test.com	$2a$10$yOkPWCSTnS8RNoLvfn8XNuJGA1Y6DOLM7r19x0Bu661Mb.JPnmz0C	Operator Test	2026-07-23 18:08:30.288626	2026-07-23 18:08:30.288626	OPERATOR	8417979f-b99b-4df6-b1a8-368f791e81fb	\N	t	\N	\N	\N	f	\N
0712b260-ab30-4f13-a8ef-2245041d6472	blitz_regress_test@test.com	$2a$10$YlBnZgQ8ZZsX/pLd2pmRjOvSQzP3ynLWdiZN7Mtj7c/sTaTAkcmIy	Blitz Regress	2026-07-23 18:16:26.877666	2026-07-23 18:16:26.877666	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
c7e45822-a5fd-446a-8971-66eb0a6c1825	hq@test.com	$2a$10$ImoWOUgyO0IyMrLyPmtWieKUQwe4B5n8/GpOcp6wyGZy3zmNiATC6	HQ User	2026-07-23 01:57:31.599675	2026-07-23 01:57:31.599675	OPERATOR	aa950bb6-cb01-41ca-b134-56bb42b730bc	\N	t	\N	\N	\N	f	\N
2eafb813-ea2f-481f-9e58-9f6b479b3aa2	owner_test@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Owner Test	2026-07-23 18:08:29.987782	2026-07-23 18:12:05.427637	ADMIN	aa950bb6-cb01-41ca-b134-56bb42b730bc	OWNER	t	\N	\N	\N	f	\N
7ddb4b41-a4c8-495f-a7f3-6d8877ad5cfa	admin@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Admin	2026-05-07 13:41:46.115045	2026-07-25 19:27:52.148607	ADMIN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
8118bfca-0404-44e0-984b-36653ec6557c	barcodetest@test.com	$2a$10$Dt2yr3zrysCHz47MU/HrEuq/dbtUuefAFp9LmUolaoCYhBQ.Uqio6	Barcode Tester	2026-07-27 14:39:53.163472	2026-07-27 14:39:53.163472	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
4c15fa8d-df65-49ff-8669-c0bfa2f351cf	pra_requester@test.com	$2a$10$t2/wtJG0dSLCCgVIUyzcROQ3TMbBZx/K1DmaIlD4u00JheJKpQx/O	Field PIC	2026-07-27 16:34:29.059787	2026-07-27 16:34:29.059787	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
f822e88d-6dfa-4bba-9c11-5fb5c1315b6f	pra_approver@test.com	$2a$10$lsfpN1KWkcoTnX6rEICD/OhngR3sl.yEwmrsi7AkBKFGRJywi0sCe	Finance PIC	2026-07-27 16:34:29.340112	2026-07-27 16:34:29.340112	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
d0a4f811-81ce-4342-9366-0245635b41ab	pra_receiver@test.com	$2a$10$Lpv4iKA40n8a6gfADYBjY..Ub1qDjeiCC4lVT99MMElQsPJWRQyfa	Warehouse Receiver	2026-07-27 16:34:29.522707	2026-07-27 16:34:29.522707	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
8a44e08a-1944-480f-bc4d-adf96b01ba9b	pra_admin@test.com	$2a$10$D1cVR7ICcIin6yx7oo6fnOURXAB3I7MitruVhQ7phzT2jmU3CjL/u	Admin	2026-07-27 16:34:29.702434	2026-07-27 16:34:29.702434	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
87526b10-4357-4d4b-a578-de4e1b317d75	pra_owner@test.com	$2a$10$/tF1gr0.TWWqLpGW80eEIuvqCdB0awGLpvEII.4hrNmXkzPt95f7G	Owner PIC	2026-07-27 16:36:30.381336	2026-07-27 16:36:30.381336	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
3a6a229b-9797-499c-ba1a-9f48dad36695	pra_manager@test.com	$2a$10$weHe.95in9pZvhsvUx9EM./BLc61LuKVwY1SRPa8qtCInROagufIa	Manager PIC	2026-07-27 16:36:30.666046	2026-07-27 16:36:30.666046	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	MANAGER	t	\N	\N	\N	f	\N
b21f5996-8310-41f8-8d9e-e111e4cd5d43	conv_owner@test.com	$2a$10$.o6WqH1DeOSe3vni/gxZH.yAJTPT5gNYcyKG2T4B9ek0SexYXNw6u	Conv Owner	2026-07-28 15:45:10.636121	2026-07-28 15:45:10.636121	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
17dd129d-2a27-49b5-9f54-37701a3112bc	conv_creator@test.com	$2a$10$YTOrKONI8..EUmT0QvJ.I.H6GGxR/uPI1rHCxvOCumLaEe3r3W9ia	Conv Creator	2026-07-28 15:45:11.121638	2026-07-28 15:45:11.121638	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
2b06de7a-dd37-492a-be55-717acf93cba1	conv_receiver@test.com	$2a$10$tOcUIOR.ljm36o9iQWJue.5DLPuzAGmaaK8OqCsjdIoTljukI3576	Conv Receiver	2026-07-28 15:45:11.536096	2026-07-28 15:45:11.536096	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
134b31e0-b277-4bfc-b810-5614f4773684	conv_owner2@test.com	$2a$10$ZMd9mEO7F7GcD74GU8KGren4wBm4fol84UZlnTnsYq2gHhVktfYSG	Conv Owner2	2026-07-28 15:46:35.679502	2026-07-28 15:46:35.679502	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
e8c905e4-a07e-4183-ab47-7a18d0ef64ae	conv_creator2@test.com	$2a$10$EmAgkv.cafgpc3Ucy40QnOchdzvmdf.9fFBWfPTDhAioWU.JGbAJe	Conv Creator2	2026-07-28 15:46:36.19465	2026-07-28 15:46:36.19465	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
f214a3fd-8a02-4999-b8c1-f77ae229479f	conv_receiver2@test.com	$2a$10$a0km8FGEE9O4p6WufXKWkOIoyVDvvBWFNqf9ldHEDKHBbgp3qlRmq	Conv Receiver2	2026-07-28 15:46:36.885159	2026-07-28 15:46:36.885159	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
fef4d477-75fe-4e13-bd8f-0ec411290794	burnratetest1@test.com	$2a$10$aA4NRP8kfhtI12Fq3BSrK.ftg7PKcHoyEqE6udc2Jx/UwJXatkiKC	Burn Rate Test	2026-07-29 03:00:38.13481	2026-07-29 03:00:38.13481	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
1d05f4e5-bf04-4f9b-8596-38caf45812a7	burnratetest2@test.com	$2a$10$35qVNc8ha2q7cCXEHsdz4eOM.v8F8oOo/pSGQTWsZiN/dkT4nqqhC	Burn Rate Test 2	2026-07-29 03:04:55.107501	2026-07-29 03:04:55.107501	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
6f010108-3575-4bbf-814c-f8d0d10d0e8c	case2test@test.com	$2a$10$gBhhCPdBvQlL7nx1SOsqOuzE8TEhbbpxacqdM/9rEQDIaM1FJsnmq	Case2 Test	2026-07-29 03:09:00.570311	2026-07-29 03:09:00.570311	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
1aafd97c-5b3b-442b-9d35-d11ba8b19d7b	case5test@test.com	$2a$10$MYNFnCPUsCbRBpH.8aYmQel2FKROGp7AO4sKVw64NwpN6qbaHP632	Case5 Test	2026-07-29 03:13:40.525042	2026-07-29 03:13:40.525042	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
1af5b908-3a5b-4e98-a2e3-a382bf204c89	case9_owner@test.com	$2a$10$qQmPAr7xcCOwC5Syw6EfwerSNqeuRhyzEepapUWfx050PNl5lu4r2	Case9 Owner	2026-07-29 03:14:33.936667	2026-07-29 03:14:33.936667	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
34191b8e-4292-478c-8aa9-92fd41968bd5	case9_creator@test.com	$2a$10$FdYyZo9Rl5aU5BYMvrcX1uy4Fmzitp36qcF0.JvendrUENIG7NHOu	Case9 Creator	2026-07-29 03:14:34.315012	2026-07-29 03:14:34.315012	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
f61772db-2411-4c27-8424-00eb883ad1c5	case9_receiver@test.com	$2a$10$x1tx4loTzGR.oWIBWtPwZeGHgMeiqCeGQTqczezf5Lyx/nzO7NH4m	Case9 Receiver	2026-07-29 03:14:34.702601	2026-07-29 03:14:34.702601	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
9843a514-68b4-4262-be58-ab0ab4cc4bf7	tanugraha.richard@gmail.com	!	Richard Tanugraha	2026-10-22 18:44:40.198227	2026-10-22 18:44:40.198227	ADMIN	d99ac2f5-2ebd-4a75-98d4-96e2df4f6e65	PRINCIPAL	t	\N	\N	\N	f	\N
5bbd7fac-66d3-47ad-97f8-11d5b27ec56e	admin1@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Admin 1	2026-11-15 17:26:16.219983	\N	ADMIN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
59fde712-27d4-4e83-a628-12cdaddc9902	admin6@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Admin 6	2026-11-15 17:27:51.916591	\N	ADMIN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
da5d7235-c9ff-4b3a-b083-8d12621a9dde	admin9@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Admin 9	2026-11-15 17:27:51.916591	\N	ADMIN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
a9d8945f-e267-4485-bf36-b94bc37459de	admin7@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Admin 7	2026-11-15 17:27:51.916591	\N	ADMIN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
7fac2dfb-3e74-4b3f-91ec-182a556a4abd	admin5@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Admin 5	2026-11-15 17:27:51.916591	\N	ADMIN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
996c4d02-7477-43f8-946c-f28b967524a2	admin10@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Admin 10	2026-11-15 17:27:51.916591	\N	ADMIN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
13c043fd-b3ea-4609-b141-cb21490c41df	admin2@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Admin 2	2026-11-15 17:27:51.916591	\N	ADMIN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
9fd276a4-de65-4925-a665-9fc9c567c192	admin8@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Admin 8	2026-11-15 17:27:51.916591	\N	ADMIN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
66bf3c79-388f-41fd-b59f-422b8d9ac6af	admin4@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Admin 4	2026-11-15 17:27:51.916591	\N	ADMIN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
fec1ecde-fca0-4e6f-88e7-3b634b7ed630	admin3@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Admin 3	2026-11-15 17:27:51.916591	\N	ADMIN	a720623c-28d9-4d6b-b06b-059397718d18	\N	t	\N	\N	\N	f	\N
77effca4-3ffe-4b2d-ba9f-747c3a3ed17c	owner@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Test Owner	2026-11-15 17:54:16.770485	2026-11-15 17:54:16.770485	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
19f7d6b4-5707-4ef0-94fb-80b66247a05f	owner1@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Test Owner 1	2026-11-15 19:04:52.326873	2026-11-15 19:04:52.326873	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
f3c98105-682a-43b6-8174-e79718cb6b9c	owner2@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Test Owner 2	2026-11-15 19:04:52.326873	2026-11-15 19:04:52.326873	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
bfaacd78-7c31-422d-a859-64a113286f3b	owner3@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Test Owner 3	2026-11-15 19:04:52.326873	2026-11-15 19:04:52.326873	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
1922acf2-3a92-430b-95ba-ec95dc9b2c0b	owner4@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Test Owner 4	2026-11-15 19:04:52.326873	2026-11-15 19:04:52.326873	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
6fa7546a-d9c2-4c84-8b6b-65d000007de6	owner5@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Test Owner 5	2026-11-15 19:04:52.326873	2026-11-15 19:04:52.326873	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
47b205ff-bb38-457f-8ed4-3f13cb39dd2b	owner6@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Test Owner 6	2026-11-15 19:04:52.326873	2026-11-15 19:04:52.326873	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
02b21768-a958-4deb-b5a8-f98e5c1fe7cf	owner7@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Test Owner 7	2026-11-15 19:04:52.326873	2026-11-15 19:04:52.326873	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
ee211bff-1387-4258-9042-60f2e84b60db	owner8@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Test Owner 8	2026-11-15 19:04:52.326873	2026-11-15 19:04:52.326873	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
c8252eb6-dce7-45b4-8e4f-a937d88433e9	owner9@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Test Owner 9	2026-11-15 19:04:52.326873	2026-11-15 19:04:52.326873	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
03a813cf-ac29-484c-834d-68bee7fbeb85	owner10@test.com	$2a$10$38A.SwVw0wN.u031.IcE4Og3dAqYCRUAu4E1PQmUd8GJBQCio.yby	Test Owner 10	2026-11-15 19:04:52.326873	2026-11-15 19:04:52.326873	OPERATOR	a720623c-28d9-4d6b-b06b-059397718d18	OWNER	t	\N	\N	\N	f	\N
\.


--
-- Data for Name: work_orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.work_orders (id, completed_date, created_at, description, priority, status, target_date, title, updated_at, airsoft_unit_id, assigned_technician_id, tenant_id, assigned_at, completed_at, started_at, airsoft_unit_part_id, maintenance_schedule_id) FROM stdin;
4e2264f5-d26e-4973-bf1f-eecec83d7fe9	2026-06-05	2026-06-05 21:12:22.68589	Cylinder showing abnormal wear	HIGH	COMPLETED	2026-05-01	Test overdue	2026-06-05 21:14:59.293533	30273c0e-40b9-4cbe-af69-0943fa3e70ec	9be6bef2-2d9c-4cf6-870a-0fde06951139	a720623c-28d9-4d6b-b06b-059397718d18	\N	2026-06-24 11:55:47.929463	\N	\N	\N
168339f7-053e-4b7d-956e-9dc291566b31	\N	2026-06-26 14:49:08.658093	Routine inspection of gearbox and compression system	HIGH	COMPLETED	2026-06-25	Scheduled Maintenance - Monthly Inspection	2026-06-26 14:52:21.291437	30273c0e-40b9-4cbe-af69-0943fa3e70ec	\N	a720623c-28d9-4d6b-b06b-059397718d18	\N	2026-06-26 14:52:21.288123	\N	\N	579227cf-47bf-4fab-bd7b-7b3e956eb25c
1189beaa-9e4f-431f-907d-5dfe41e2d99c	\N	2026-07-02 14:32:50.780994	Spacer destroy	HIGH	IN_PROGRESS	2026-06-20	Replace cylinder head	2026-07-02 15:37:45.222598	30273c0e-40b9-4cbe-af69-0943fa3e70ec	9be6bef2-2d9c-4cf6-870a-0fde06951139	a720623c-28d9-4d6b-b06b-059397718d18	2026-07-02 14:33:47.502384	\N	2026-07-02 15:37:45.220071	\N	\N
ca2bdcfd-f14a-40d9-84d7-afbe545183dd	2026-06-18	2026-06-04 14:40:04.078719	Cylinder showing abnormal wear	HIGH	COMPLETED	2026-06-10	Inspect cylinder assembly	2026-06-18 15:53:27.75713	30273c0e-40b9-4cbe-af69-0943fa3e70ec	9be6bef2-2d9c-4cf6-870a-0fde06951139	a720623c-28d9-4d6b-b06b-059397718d18	\N	2026-06-18 15:53:27.748902	\N	\N	\N
6d0bd70f-4bda-444a-b579-1d9238c2de32	2026-06-18	2026-06-15 20:06:35.695172	Cylinder Head failed inspection	HIGH	COMPLETED	2026-06-20	Replace Cylinder Head	2026-06-18 15:53:27.75713	30273c0e-40b9-4cbe-af69-0943fa3e70ec	9be6bef2-2d9c-4cf6-870a-0fde06951139	a720623c-28d9-4d6b-b06b-059397718d18	2026-06-15 20:06:35.679194	2026-06-18 15:53:27.748902	\N	d92b4a2f-f53f-4967-b668-1be4bbaf1865	\N
62d05b28-c188-4ee1-bf71-bbd2b410fc15	\N	2026-06-04 11:24:54.474527	Gearbox shell marked FAILED during inspection	CRITICAL	ASSIGNED	2026-06-15	Replace failed gearbox shell	2026-06-19 13:53:54.348462	30273c0e-40b9-4cbe-af69-0943fa3e70ec	9be6bef2-2d9c-4cf6-870a-0fde06951139	a720623c-28d9-4d6b-b06b-059397718d18	2026-06-19 13:53:54.326537	\N	\N	\N	\N
f739903e-c97c-4178-9a3f-9993d6a4817d	\N	2026-06-20 02:28:15.282547	Trigger snap during usage	HIGH	IN_PROGRESS	2026-06-20	Replace Trigger	2026-06-23 17:29:32.053819	30273c0e-40b9-4cbe-af69-0943fa3e70ec	9be6bef2-2d9c-4cf6-870a-0fde06951139	a720623c-28d9-4d6b-b06b-059397718d18	2026-06-23 15:38:18.815877	\N	2026-06-23 17:22:00.142915	\N	\N
\.


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 3, true);


--
-- Name: airsoft_models airsoft_models_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.airsoft_models
    ADD CONSTRAINT airsoft_models_pkey PRIMARY KEY (id);


--
-- Name: airsoft_unit_parts airsoft_unit_parts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.airsoft_unit_parts
    ADD CONSTRAINT airsoft_unit_parts_pkey PRIMARY KEY (id);


--
-- Name: airsoft_units airsoft_units_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.airsoft_units
    ADD CONSTRAINT airsoft_units_pkey PRIMARY KEY (id);


--
-- Name: airsoft_units airsoft_units_serial_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.airsoft_units
    ADD CONSTRAINT airsoft_units_serial_number_key UNIQUE (serial_number);


--
-- Name: barcode_allocations barcode_allocations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.barcode_allocations
    ADD CONSTRAINT barcode_allocations_pkey PRIMARY KEY (id);


--
-- Name: barcode_counters barcode_counters_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.barcode_counters
    ADD CONSTRAINT barcode_counters_pkey PRIMARY KEY (id);


--
-- Name: expenses expenses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: goods_receipt_items goods_receipt_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT goods_receipt_items_pkey PRIMARY KEY (id);


--
-- Name: goods_receipts goods_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_pkey PRIMARY KEY (id);


--
-- Name: maintenance_rule maintenance_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_rule
    ADD CONSTRAINT maintenance_rule_pkey PRIMARY KEY (id);


--
-- Name: maintenance_rule maintenance_rule_tenant_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_rule
    ADD CONSTRAINT maintenance_rule_tenant_id_key UNIQUE (tenant_id);


--
-- Name: maintenance_schedules maintenance_schedules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_schedules
    ADD CONSTRAINT maintenance_schedules_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: part_categories part_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_categories
    ADD CONSTRAINT part_categories_pkey PRIMARY KEY (id);


--
-- Name: part_condition_history part_condition_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_condition_history
    ADD CONSTRAINT part_condition_history_pkey PRIMARY KEY (id);


--
-- Name: part_instances part_instances_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_instances
    ADD CONSTRAINT part_instances_pkey PRIMARY KEY (id);


--
-- Name: part_type part_type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_type
    ADD CONSTRAINT part_type_pkey PRIMARY KEY (id);


--
-- Name: parts parts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.parts
    ADD CONSTRAINT parts_pkey PRIMARY KEY (id);


--
-- Name: purchase_order_items purchase_order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_items
    ADD CONSTRAINT purchase_order_items_pkey PRIMARY KEY (id);


--
-- Name: purchase_order_status_history purchase_order_status_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_status_history
    ADD CONSTRAINT purchase_order_status_history_pkey PRIMARY KEY (id);


--
-- Name: purchase_orders purchase_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_pkey PRIMARY KEY (id);


--
-- Name: purchase_orders purchase_orders_po_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_po_number_key UNIQUE (po_number);


--
-- Name: purchase_request_authorization_items purchase_request_authorization_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_authorization_items
    ADD CONSTRAINT purchase_request_authorization_items_pkey PRIMARY KEY (id);


--
-- Name: purchase_request_authorization_status_history purchase_request_authorization_status_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_authorization_status_history
    ADD CONSTRAINT purchase_request_authorization_status_history_pkey PRIMARY KEY (id);


--
-- Name: purchase_request_authorizations purchase_request_authorizations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_authorizations
    ADD CONSTRAINT purchase_request_authorizations_pkey PRIMARY KEY (id);


--
-- Name: purchase_request_items purchase_request_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_items
    ADD CONSTRAINT purchase_request_items_pkey PRIMARY KEY (id);


--
-- Name: purchase_request_status_history purchase_request_status_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_status_history
    ADD CONSTRAINT purchase_request_status_history_pkey PRIMARY KEY (id);


--
-- Name: purchase_requests purchase_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_requests
    ADD CONSTRAINT purchase_requests_pkey PRIMARY KEY (id);


--
-- Name: realisasi_items realisasi_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasi_items
    ADD CONSTRAINT realisasi_items_pkey PRIMARY KEY (id);


--
-- Name: realisasi_status_history realisasi_status_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasi_status_history
    ADD CONSTRAINT realisasi_status_history_pkey PRIMARY KEY (id);


--
-- Name: realisasis realisasis_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasis
    ADD CONSTRAINT realisasis_pkey PRIMARY KEY (id);


--
-- Name: roles roles_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_key UNIQUE (name);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: service_event_parts service_event_parts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_event_parts
    ADD CONSTRAINT service_event_parts_pkey PRIMARY KEY (id);


--
-- Name: service_events service_events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_events
    ADD CONSTRAINT service_events_pkey PRIMARY KEY (id);


--
-- Name: stock_adjustment_status_history stock_adjustment_status_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_adjustment_status_history
    ADD CONSTRAINT stock_adjustment_status_history_pkey PRIMARY KEY (id);


--
-- Name: stock_adjustments stock_adjustments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_adjustments
    ADD CONSTRAINT stock_adjustments_pkey PRIMARY KEY (id);


--
-- Name: stock_movements stock_movements_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_pkey PRIMARY KEY (id);


--
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (id);


--
-- Name: tenants tenants_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenants
    ADD CONSTRAINT tenants_pkey PRIMARY KEY (id);


--
-- Name: part_instances uk7vaco1nuxw8mit69lrh43x3f0; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_instances
    ADD CONSTRAINT uk7vaco1nuxw8mit69lrh43x3f0 UNIQUE (barcode);


--
-- Name: realisasis ukreeu382n59mscn02aqx7gumv9; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasis
    ADD CONSTRAINT ukreeu382n59mscn02aqx7gumv9 UNIQUE (external_order_ref);


--
-- Name: uploads uploads_object_key_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.uploads
    ADD CONSTRAINT uploads_object_key_key UNIQUE (object_key);


--
-- Name: uploads uploads_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.uploads
    ADD CONSTRAINT uploads_pkey PRIMARY KEY (id);


--
-- Name: tenants uq_tenants_code; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenants
    ADD CONSTRAINT uq_tenants_code UNIQUE (code);


--
-- Name: user_profiles user_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_profiles
    ADD CONSTRAINT user_profiles_pkey PRIMARY KEY (user_id);


--
-- Name: user_roles user_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_pkey PRIMARY KEY (user_id, role_id);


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
-- Name: work_orders work_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.work_orders
    ADD CONSTRAINT work_orders_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: idx_expenses_tenant_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_expenses_tenant_date ON public.expenses USING btree (tenant_id, expense_date);


--
-- Name: uploads_attached_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX uploads_attached_idx ON public.uploads USING btree (attached_type, attached_id);


--
-- Name: uploads_unattached_created_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX uploads_unattached_created_idx ON public.uploads USING btree (created_at) WHERE (attached_type IS NULL);


--
-- Name: uq_parts_one_link_per_store; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_parts_one_link_per_store ON public.parts USING btree (tenant_id, catalog_part_id) WHERE (catalog_part_id IS NOT NULL);


--
-- Name: uq_suppliers_one_franchise_centre; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_suppliers_one_franchise_centre ON public.suppliers USING btree (tenant_id) WHERE franchise_centre;


--
-- Name: airsoft_units airsoft_units_model_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.airsoft_units
    ADD CONSTRAINT airsoft_units_model_id_fkey FOREIGN KEY (model_id) REFERENCES public.airsoft_models(id);


--
-- Name: airsoft_units airsoft_units_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.airsoft_units
    ADD CONSTRAINT airsoft_units_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: expenses expenses_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: expenses expenses_reimbursed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_reimbursed_by_fkey FOREIGN KEY (reimbursed_by) REFERENCES public.users(id);


--
-- Name: expenses expenses_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: expenses expenses_voided_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_voided_by_fkey FOREIGN KEY (voided_by) REFERENCES public.users(id);


--
-- Name: parts fk13acitugkoo5g9ss0ngj15t14; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.parts
    ADD CONSTRAINT fk13acitugkoo5g9ss0ngj15t14 FOREIGN KEY (category_id) REFERENCES public.part_categories(id);


--
-- Name: realisasis fk13h7g35yes0peocbk4uevo0ix; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasis
    ADD CONSTRAINT fk13h7g35yes0peocbk4uevo0ix FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id);


--
-- Name: airsoft_unit_parts fk26981xf284bogtjrssllnapsv; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.airsoft_unit_parts
    ADD CONSTRAINT fk26981xf284bogtjrssllnapsv FOREIGN KEY (airsoft_unit_id) REFERENCES public.airsoft_units(id);


--
-- Name: goods_receipts fk39swwl7dbtcofspprw5qd5kk6; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT fk39swwl7dbtcofspprw5qd5kk6 FOREIGN KEY (realisasi_id) REFERENCES public.realisasis(id);


--
-- Name: stock_adjustment_status_history fk3klt5m29wubne4hru54wnd9yf; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_adjustment_status_history
    ADD CONSTRAINT fk3klt5m29wubne4hru54wnd9yf FOREIGN KEY (changed_by) REFERENCES public.users(id);


--
-- Name: purchase_order_status_history fk3n175i6n7wkefq1rlfgmqqcrc; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_status_history
    ADD CONSTRAINT fk3n175i6n7wkefq1rlfgmqqcrc FOREIGN KEY (purchase_order_id) REFERENCES public.purchase_orders(id);


--
-- Name: maintenance_schedules fk50pih82e61w6ms8l73o7tyfwr; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_schedules
    ADD CONSTRAINT fk50pih82e61w6ms8l73o7tyfwr FOREIGN KEY (airsoft_unit_id) REFERENCES public.airsoft_units(id);


--
-- Name: tenants fk6kkrj1ji0mc4ylqg5upgpi8wy; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenants
    ADD CONSTRAINT fk6kkrj1ji0mc4ylqg5upgpi8wy FOREIGN KEY (parent_id) REFERENCES public.tenants(id);


--
-- Name: parts fk75haw46vt0ryrli40csd4etcm; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.parts
    ADD CONSTRAINT fk75haw46vt0ryrli40csd4etcm FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: stock_adjustment_status_history fk7gf0dkaox07gn89fvo76qfg8g; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_adjustment_status_history
    ADD CONSTRAINT fk7gf0dkaox07gn89fvo76qfg8g FOREIGN KEY (stock_adjustment_id) REFERENCES public.stock_adjustments(id);


--
-- Name: airsoft_unit_parts fk7gx66p2hgu9017gbqso63k0lk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.airsoft_unit_parts
    ADD CONSTRAINT fk7gx66p2hgu9017gbqso63k0lk FOREIGN KEY (part_id) REFERENCES public.parts(id);


--
-- Name: stock_adjustments fk7oc03k8fxf5fnoyyyy9i93tex; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_adjustments
    ADD CONSTRAINT fk7oc03k8fxf5fnoyyyy9i93tex FOREIGN KEY (requested_by) REFERENCES public.users(id);


--
-- Name: realisasis fk90tep8m7qbon8xcpfu3qxmpvx; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasis
    ADD CONSTRAINT fk90tep8m7qbon8xcpfu3qxmpvx FOREIGN KEY (supersedes_id) REFERENCES public.realisasis(id);


--
-- Name: realisasi_status_history fk97vec3ke62q7q55ddcfk2gydo; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasi_status_history
    ADD CONSTRAINT fk97vec3ke62q7q55ddcfk2gydo FOREIGN KEY (changed_by) REFERENCES public.users(id);


--
-- Name: purchase_request_authorizations fk9b6mj4msv76dh045d58hibwi6; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_authorizations
    ADD CONSTRAINT fk9b6mj4msv76dh045d58hibwi6 FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: purchase_request_authorization_items fk9bdtdg9ekxt54m7357rlj15a7; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_authorization_items
    ADD CONSTRAINT fk9bdtdg9ekxt54m7357rlj15a7 FOREIGN KEY (part_id) REFERENCES public.parts(id);


--
-- Name: goods_receipt_items fk9untxautwqxlbcrkedk33lec6; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT fk9untxautwqxlbcrkedk33lec6 FOREIGN KEY (realisasi_item_id) REFERENCES public.realisasi_items(id);


--
-- Name: maintenance_rule fk_maintenance_rule_tenants; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_rule
    ADD CONSTRAINT fk_maintenance_rule_tenants FOREIGN KEY (tenant_id) REFERENCES public.tenants(id) ON DELETE CASCADE;


--
-- Name: part_type fk_part_type_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_type
    ADD CONSTRAINT fk_part_type_category FOREIGN KEY (category_id) REFERENCES public.part_categories(id);


--
-- Name: part_type fk_part_type_tenant; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_type
    ADD CONSTRAINT fk_part_type_tenant FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: users fk_users_deactivated_by; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_users_deactivated_by FOREIGN KEY (deactivated_by) REFERENCES public.users(id);


--
-- Name: users fk_users_tenant; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_users_tenant FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: work_orders fk_work_order_part; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.work_orders
    ADD CONSTRAINT fk_work_order_part FOREIGN KEY (airsoft_unit_part_id) REFERENCES public.airsoft_unit_parts(id);


--
-- Name: purchase_requests fka2o5vo90i5q19ema982rh46vs; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_requests
    ADD CONSTRAINT fka2o5vo90i5q19ema982rh46vs FOREIGN KEY (po_id) REFERENCES public.purchase_orders(id);


--
-- Name: realisasi_status_history fka46pcn8l8kxsdoybttem9csoy; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasi_status_history
    ADD CONSTRAINT fka46pcn8l8kxsdoybttem9csoy FOREIGN KEY (realisasi_id) REFERENCES public.realisasis(id);


--
-- Name: purchase_request_authorization_status_history fkar6extq5tpb347teftdydpjc2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_authorization_status_history
    ADD CONSTRAINT fkar6extq5tpb347teftdydpjc2 FOREIGN KEY (purchase_request_authorization_id) REFERENCES public.purchase_request_authorizations(id);


--
-- Name: realisasi_items fkb49toxl6bxuwwixwu2v4tij9s; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasi_items
    ADD CONSTRAINT fkb49toxl6bxuwwixwu2v4tij9s FOREIGN KEY (pra_item_id) REFERENCES public.purchase_request_authorization_items(id);


--
-- Name: purchase_order_status_history fkcfnwnc5qu6jnpd19v1txdems9; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_status_history
    ADD CONSTRAINT fkcfnwnc5qu6jnpd19v1txdems9 FOREIGN KEY (changed_by) REFERENCES public.users(id);


--
-- Name: parts fkcn1p10lsqimdl17dgmubk1m0w; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.parts
    ADD CONSTRAINT fkcn1p10lsqimdl17dgmubk1m0w FOREIGN KEY (part_type_id) REFERENCES public.part_type(id);


--
-- Name: work_orders fkd9scw824lbjgyoeqro0kub419; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.work_orders
    ADD CONSTRAINT fkd9scw824lbjgyoeqro0kub419 FOREIGN KEY (maintenance_schedule_id) REFERENCES public.maintenance_schedules(id);


--
-- Name: stock_adjustments fkdi22c1aybptbuh4yp02nro7e5; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_adjustments
    ADD CONSTRAINT fkdi22c1aybptbuh4yp02nro7e5 FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: purchase_request_status_history fke0lhcbetncj98ul5kv9w506yl; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_status_history
    ADD CONSTRAINT fke0lhcbetncj98ul5kv9w506yl FOREIGN KEY (changed_by) REFERENCES public.users(id);


--
-- Name: stock_adjustments fkeoxthwcbjvh6w4uohtjnt5bb0; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_adjustments
    ADD CONSTRAINT fkeoxthwcbjvh6w4uohtjnt5bb0 FOREIGN KEY (part_id) REFERENCES public.parts(id);


--
-- Name: part_instances fkfsb0q829p1x6k451fqcchy6k4; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_instances
    ADD CONSTRAINT fkfsb0q829p1x6k451fqcchy6k4 FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: work_orders fkg1ne1vjc9mn32q0n4bippl31h; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.work_orders
    ADD CONSTRAINT fkg1ne1vjc9mn32q0n4bippl31h FOREIGN KEY (airsoft_unit_id) REFERENCES public.airsoft_units(id);


--
-- Name: part_condition_history fkgcxfikqp60rq9phyuqnnij5mk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_condition_history
    ADD CONSTRAINT fkgcxfikqp60rq9phyuqnnij5mk FOREIGN KEY (airsoft_unit_part_id) REFERENCES public.airsoft_unit_parts(id);


--
-- Name: part_instances fkgn0do9i9ys7thu7p28h6skbf8; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_instances
    ADD CONSTRAINT fkgn0do9i9ys7thu7p28h6skbf8 FOREIGN KEY (taken_by) REFERENCES public.users(id);


--
-- Name: realisasis fkgsl5bis106cxc284xb8o72a2f; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasis
    ADD CONSTRAINT fkgsl5bis106cxc284xb8o72a2f FOREIGN KEY (pra_id) REFERENCES public.purchase_request_authorizations(id);


--
-- Name: work_orders fkh0d5ub1jwbp08sn44daqvhlky; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.work_orders
    ADD CONSTRAINT fkh0d5ub1jwbp08sn44daqvhlky FOREIGN KEY (assigned_technician_id) REFERENCES public.users(id);


--
-- Name: suppliers fkh74geoqfe4ber25w1u7b1w70n; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT fkh74geoqfe4ber25w1u7b1w70n FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: barcode_allocations fkhjlj3o9w8i7ny5oeoevfi58ip; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.barcode_allocations
    ADD CONSTRAINT fkhjlj3o9w8i7ny5oeoevfi58ip FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: purchase_request_status_history fki9r4p6sm35b89criodrm0ehuw; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_status_history
    ADD CONSTRAINT fki9r4p6sm35b89criodrm0ehuw FOREIGN KEY (purchase_request_id) REFERENCES public.purchase_requests(id);


--
-- Name: purchase_request_authorization_items fkixinp0te1c1hr9m7ymvh7hfrc; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_authorization_items
    ADD CONSTRAINT fkixinp0te1c1hr9m7ymvh7hfrc FOREIGN KEY (pra_id) REFERENCES public.purchase_request_authorizations(id);


--
-- Name: barcode_allocations fkjpj0et4af4khjequcm7hppqpg; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.barcode_allocations
    ADD CONSTRAINT fkjpj0et4af4khjequcm7hppqpg FOREIGN KEY (issued_to) REFERENCES public.users(id);


--
-- Name: realisasis fkmjggvsdgeto5rrnj55clxe8o6; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasis
    ADD CONSTRAINT fkmjggvsdgeto5rrnj55clxe8o6 FOREIGN KEY (approved_by) REFERENCES public.users(id);


--
-- Name: part_categories fkmsnbynj1f3nml6k5dxw19892r; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_categories
    ADD CONSTRAINT fkmsnbynj1f3nml6k5dxw19892r FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: realisasis fkmuvafrqnmfkg3kkh626kylofu; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasis
    ADD CONSTRAINT fkmuvafrqnmfkg3kkh626kylofu FOREIGN KEY (reimbursed_to) REFERENCES public.users(id);


--
-- Name: work_orders fko0w91m27jrono6u6lfrbnhgm4; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.work_orders
    ADD CONSTRAINT fko0w91m27jrono6u6lfrbnhgm4 FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: purchase_request_authorizations fko6vcr55nanfvvs51141mthare; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_authorizations
    ADD CONSTRAINT fko6vcr55nanfvvs51141mthare FOREIGN KEY (approved_by) REFERENCES public.users(id);


--
-- Name: realisasi_items fkppkdnx0934f6d824s3gvgpswa; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasi_items
    ADD CONSTRAINT fkppkdnx0934f6d824s3gvgpswa FOREIGN KEY (realisasi_id) REFERENCES public.realisasis(id);


--
-- Name: realisasi_items fkpxydu09g3f90kyi0r17ou4nwe; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasi_items
    ADD CONSTRAINT fkpxydu09g3f90kyi0r17ou4nwe FOREIGN KEY (part_id) REFERENCES public.parts(id);


--
-- Name: part_instances fkq5ptqyjx50eyfav7xju869j97; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_instances
    ADD CONSTRAINT fkq5ptqyjx50eyfav7xju869j97 FOREIGN KEY (part_id) REFERENCES public.parts(id);


--
-- Name: purchase_request_authorization_status_history fkqdfgovp1qjcuumkglcgavrq2m; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_authorization_status_history
    ADD CONSTRAINT fkqdfgovp1qjcuumkglcgavrq2m FOREIGN KEY (changed_by) REFERENCES public.users(id);


--
-- Name: purchase_requests fkqdvlxlcyllarlkpynmqkc128k; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_requests
    ADD CONSTRAINT fkqdvlxlcyllarlkpynmqkc128k FOREIGN KEY (pra_id) REFERENCES public.purchase_request_authorizations(id);


--
-- Name: notifications fkqjegl56prrnbxmjq7q8k5mav; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fkqjegl56prrnbxmjq7q8k5mav FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: part_instances fkrox47tibsqlfyymf40fqr3e6v; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.part_instances
    ADD CONSTRAINT fkrox47tibsqlfyymf40fqr3e6v FOREIGN KEY (installed_unit_part_id) REFERENCES public.airsoft_unit_parts(id);


--
-- Name: realisasis fks0wolh6gyvs648o9c0uixie1f; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasis
    ADD CONSTRAINT fks0wolh6gyvs648o9c0uixie1f FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: airsoft_unit_parts fksb56o3tgxtp901gninci2wh4n; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.airsoft_unit_parts
    ADD CONSTRAINT fksb56o3tgxtp901gninci2wh4n FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: realisasis fksbe7igucp4tx4ybgmlsfos3vj; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.realisasis
    ADD CONSTRAINT fksbe7igucp4tx4ybgmlsfos3vj FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: service_events fksy234hpbjpgwi6rfhmmi2utde; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_events
    ADD CONSTRAINT fksy234hpbjpgwi6rfhmmi2utde FOREIGN KEY (work_order_id) REFERENCES public.work_orders(id);


--
-- Name: notifications fkt8ievafor22iuvg5sd4p7lhbk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fkt8ievafor22iuvg5sd4p7lhbk FOREIGN KEY (recipient_user_id) REFERENCES public.users(id);


--
-- Name: maintenance_schedules fktb243ksmtva1b5qfpca8lbplk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_schedules
    ADD CONSTRAINT fktb243ksmtva1b5qfpca8lbplk FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: goods_receipt_items goods_receipt_items_part_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT goods_receipt_items_part_id_fkey FOREIGN KEY (part_id) REFERENCES public.parts(id);


--
-- Name: goods_receipt_items goods_receipt_items_receipt_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT goods_receipt_items_receipt_id_fkey FOREIGN KEY (receipt_id) REFERENCES public.goods_receipts(id) ON DELETE CASCADE;


--
-- Name: goods_receipts goods_receipts_po_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_po_id_fkey FOREIGN KEY (po_id) REFERENCES public.purchase_orders(id);


--
-- Name: goods_receipts goods_receipts_received_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_received_by_fkey FOREIGN KEY (received_by) REFERENCES public.users(id);


--
-- Name: goods_receipts goods_receipts_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: parts parts_catalog_part_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.parts
    ADD CONSTRAINT parts_catalog_part_id_fkey FOREIGN KEY (catalog_part_id) REFERENCES public.parts(id);


--
-- Name: purchase_order_status_history po_status_history_triggered_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_status_history
    ADD CONSTRAINT po_status_history_triggered_by_fkey FOREIGN KEY (triggered_by) REFERENCES public.users(id);


--
-- Name: purchase_request_authorization_status_history pra_status_history_triggered_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_authorization_status_history
    ADD CONSTRAINT pra_status_history_triggered_by_fkey FOREIGN KEY (triggered_by) REFERENCES public.users(id);


--
-- Name: purchase_order_items purchase_order_items_part_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_items
    ADD CONSTRAINT purchase_order_items_part_id_fkey FOREIGN KEY (part_id) REFERENCES public.parts(id);


--
-- Name: purchase_order_items purchase_order_items_po_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_items
    ADD CONSTRAINT purchase_order_items_po_id_fkey FOREIGN KEY (po_id) REFERENCES public.purchase_orders(id) ON DELETE CASCADE;


--
-- Name: purchase_orders purchase_orders_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: purchase_orders purchase_orders_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id);


--
-- Name: purchase_orders purchase_orders_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: purchase_request_items purchase_request_items_part_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_items
    ADD CONSTRAINT purchase_request_items_part_id_fkey FOREIGN KEY (part_id) REFERENCES public.parts(id);


--
-- Name: purchase_request_items purchase_request_items_pr_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_request_items
    ADD CONSTRAINT purchase_request_items_pr_id_fkey FOREIGN KEY (pr_id) REFERENCES public.purchase_requests(id) ON DELETE CASCADE;


--
-- Name: purchase_requests purchase_requests_requested_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_requests
    ADD CONSTRAINT purchase_requests_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES public.users(id);


--
-- Name: purchase_requests purchase_requests_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_requests
    ADD CONSTRAINT purchase_requests_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: service_event_parts service_event_parts_part_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_event_parts
    ADD CONSTRAINT service_event_parts_part_id_fkey FOREIGN KEY (part_id) REFERENCES public.parts(id);


--
-- Name: service_event_parts service_event_parts_service_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_event_parts
    ADD CONSTRAINT service_event_parts_service_event_id_fkey FOREIGN KEY (service_event_id) REFERENCES public.service_events(id) ON DELETE CASCADE;


--
-- Name: service_events service_events_airsoft_unit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_events
    ADD CONSTRAINT service_events_airsoft_unit_id_fkey FOREIGN KEY (airsoft_unit_id) REFERENCES public.airsoft_units(id);


--
-- Name: service_events service_events_technician_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_events
    ADD CONSTRAINT service_events_technician_id_fkey FOREIGN KEY (technician_id) REFERENCES public.users(id);


--
-- Name: service_events service_events_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_events
    ADD CONSTRAINT service_events_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: stock_movements stock_movements_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.users(id);


--
-- Name: stock_movements stock_movements_part_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_part_id_fkey FOREIGN KEY (part_id) REFERENCES public.parts(id);


--
-- Name: stock_movements stock_movements_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: uploads uploads_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.uploads
    ADD CONSTRAINT uploads_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: uploads uploads_uploaded_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.uploads
    ADD CONSTRAINT uploads_uploaded_by_fkey FOREIGN KEY (uploaded_by) REFERENCES public.users(id);


--
-- Name: user_profiles user_profiles_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_profiles
    ADD CONSTRAINT user_profiles_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants(id);


--
-- Name: user_profiles user_profiles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_profiles
    ADD CONSTRAINT user_profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_roles user_roles_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: user_roles user_roles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict o04p8AN1ZGmh0qYnDjJegh5LEXnamuxUCuzuv0czAz19URPj7jpxBOUNsh6j0Po

