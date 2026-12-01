BEGIN;
CREATE TABLE IF NOT EXISTS fiscal_years (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    fiscal_year_code character varying(20) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    status character varying(40) NOT NULL,
    created_at timestamptz NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_fiscal_years PRIMARY KEY (id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_fiscal_years_company_code ON fiscal_years (tenant_id, company_id, fiscal_year_code);
CREATE TABLE IF NOT EXISTS company_locale_profiles (
    company_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    date_format character varying(40) NOT NULL,
    updated_at timestamptz NULL,
    updated_by uuid NULL,
    CONSTRAINT pk_company_locale_profiles PRIMARY KEY (company_id)
);
CREATE TABLE IF NOT EXISTS company_document_formats (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    document_family character varying(40) NOT NULL,
    prefix character varying(30) NOT NULL,
    suffix character varying(30) NULL,
    padding integer NOT NULL,
    reset_policy character varying(40) NOT NULL,
    status character varying(40) NOT NULL,
    created_at timestamptz NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_company_document_formats PRIMARY KEY (id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_company_document_formats_family ON company_document_formats (tenant_id, company_id, document_family);
COMMIT;
