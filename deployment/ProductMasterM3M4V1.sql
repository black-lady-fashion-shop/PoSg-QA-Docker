BEGIN;
CREATE TABLE IF NOT EXISTS tax_codes (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    tax_code character varying(50) NOT NULL,
    tax_name character varying(150) NOT NULL,
    rate numeric(9,6) NOT NULL DEFAULT 0,
    tax_type character varying(40) NOT NULL,
    status character varying(40) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    is_deleted boolean NOT NULL DEFAULT false,
    CONSTRAINT pk_tax_codes PRIMARY KEY (id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_tax_codes_company_code ON tax_codes (tenant_id, company_id, tax_code);
ALTER TABLE products ADD COLUMN IF NOT EXISTS tax_code_id uuid NULL;
ALTER TABLE customers ADD COLUMN IF NOT EXISTS sales_rep_user_id uuid NULL;
CREATE TABLE IF NOT EXISTS product_reorder_rules (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    product_id uuid NOT NULL,
    warehouse_id uuid NOT NULL,
    min_quantity numeric(18,6) NOT NULL DEFAULT 0,
    max_quantity numeric(18,6) NULL,
    reorder_quantity numeric(18,6) NULL,
    status character varying(40) NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_product_reorder_rules PRIMARY KEY (id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_product_reorder_rules_product_warehouse ON product_reorder_rules (tenant_id, company_id, product_id, warehouse_id);
COMMIT;
