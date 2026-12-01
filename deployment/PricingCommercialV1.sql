BEGIN;
CREATE TABLE IF NOT EXISTS price_lists (
    id uuid PRIMARY KEY, tenant_id uuid NOT NULL, company_id uuid NOT NULL,
    currency_id uuid, price_list_code varchar(50) NOT NULL, price_list_name varchar(150) NOT NULL,
    effective_from date NOT NULL, effective_to date, status varchar(40) NOT NULL DEFAULT 'Active',
    created_at timestamptz NOT NULL DEFAULT now(), created_by uuid, updated_at timestamptz, updated_by uuid,
    is_deleted boolean NOT NULL DEFAULT false
);
CREATE TABLE IF NOT EXISTS price_list_lines (
    id uuid PRIMARY KEY, tenant_id uuid NOT NULL, price_list_id uuid NOT NULL,
    product_id uuid NOT NULL, uom_id uuid NOT NULL, unit_price numeric(19,6) NOT NULL,
    min_quantity numeric(18,6) NOT NULL DEFAULT 0, effective_from date NOT NULL, effective_to date,
    status varchar(40) NOT NULL DEFAULT 'Active'
);
CREATE TABLE IF NOT EXISTS customer_product_prices (
    id uuid PRIMARY KEY,tenant_id uuid NOT NULL,company_id uuid NOT NULL,customer_id uuid NOT NULL,
    product_id uuid NOT NULL,uom_id uuid NOT NULL,unit_price numeric(19,6) NOT NULL,
    min_quantity numeric(18,6) NOT NULL DEFAULT 0,effective_from date NOT NULL,effective_to date,
    status varchar(40) NOT NULL DEFAULT 'Active'
);
CREATE TABLE IF NOT EXISTS customer_price_assignments (
    id uuid PRIMARY KEY,tenant_id uuid NOT NULL,company_id uuid NOT NULL,customer_id uuid NOT NULL,
    price_list_id uuid NOT NULL,effective_from date NOT NULL,effective_to date,
    priority integer NOT NULL DEFAULT 100,status varchar(40) NOT NULL DEFAULT 'Active'
);

CREATE TABLE IF NOT EXISTS discount_rules (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    rule_code character varying(50) NOT NULL,
    rule_name character varying(150) NOT NULL,
    discount_type character varying(40) NOT NULL,
    discount_value numeric(19,6) NOT NULL,
    effective_from date NOT NULL,
    effective_to date NULL,
    status character varying(40) NOT NULL,
    created_at timestamptz NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_discount_rules PRIMARY KEY (id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_discount_rules_company_code ON discount_rules (tenant_id, company_id, rule_code);
COMMIT;
