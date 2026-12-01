-- One-time provision for existing PostgreSQL databases.
BEGIN;
CREATE TABLE IF NOT EXISTS party_categories (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    category_code character varying(50) NOT NULL,
    category_name character varying(150) NOT NULL,
    status character varying(40) NOT NULL,
    CONSTRAINT pk_party_categories PRIMARY KEY (id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_party_categories_company_code ON party_categories (tenant_id, company_id, category_code);
CREATE TABLE IF NOT EXISTS party_contacts (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    party_id uuid NOT NULL,
    contact_name character varying(150) NOT NULL,
    job_title character varying(100) NULL,
    email character varying(255) NULL,
    phone character varying(80) NULL,
    is_primary boolean NOT NULL DEFAULT false,
    status character varying(40) NOT NULL,
    created_at timestamp with time zone NOT NULL DEFAULT now(),
    created_by uuid NULL,
    CONSTRAINT pk_party_contacts PRIMARY KEY (id)
);
ALTER TABLE parties ADD COLUMN IF NOT EXISTS category_id uuid NULL;
COMMIT;
