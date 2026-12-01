BEGIN;
CREATE TABLE IF NOT EXISTS payment_terms (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    term_code character varying(50) NOT NULL,
    term_name character varying(150) NOT NULL,
    due_days integer NOT NULL,
    status character varying(40) NOT NULL,
    CONSTRAINT pk_payment_terms PRIMARY KEY (id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_payment_terms_company_code ON payment_terms (tenant_id, company_id, term_code);
CREATE TABLE IF NOT EXISTS credit_terms (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    term_code character varying(50) NOT NULL,
    term_name character varying(150) NOT NULL,
    description character varying(500) NULL,
    status character varying(40) NOT NULL,
    CONSTRAINT pk_credit_terms PRIMARY KEY (id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_credit_terms_company_code ON credit_terms (tenant_id, company_id, term_code);
ALTER TABLE customers ADD COLUMN IF NOT EXISTS credit_term_id uuid NULL;
COMMIT;
