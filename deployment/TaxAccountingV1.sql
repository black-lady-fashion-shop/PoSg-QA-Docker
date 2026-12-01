BEGIN;

CREATE TABLE IF NOT EXISTS tax_rate_versions (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    tax_code_id uuid NOT NULL REFERENCES tax_codes(id),
    jurisdiction varchar(64) NOT NULL,
    effective_from date NOT NULL,
    effective_to date,
    rate numeric(12,8) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid,
    UNIQUE (tenant_id, company_id, tax_code_id, jurisdiction, effective_from),
    CHECK (effective_to IS NULL OR effective_to >= effective_from)
);

CREATE TABLE IF NOT EXISTS posted_tax_entries (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    source_event_type varchar(48) NOT NULL,
    source_event_id uuid NOT NULL,
    source_line_id uuid NOT NULL,
    tax_code_id uuid NOT NULL REFERENCES tax_codes(id),
    rate_version_id uuid REFERENCES tax_rate_versions(id),
    posting_date date NOT NULL,
    jurisdiction varchar(64) NOT NULL,
    direction varchar(16) NOT NULL CHECK (direction IN ('Output','Input')),
    tax_component varchar(24) NOT NULL DEFAULT 'STANDARD',
    taxable_base numeric(19,4) NOT NULL,
    tax_amount numeric(19,4) NOT NULL,
    recoverable_amount numeric(19,4) NOT NULL DEFAULT 0,
    currency_id uuid NOT NULL,
    original_entry_id uuid,
    journal_id uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid,
    UNIQUE (tenant_id, company_id, source_event_type, source_event_id, source_line_id, tax_code_id, tax_component)
);

CREATE INDEX IF NOT EXISTS ix_posted_tax_entries_company_date
    ON posted_tax_entries (tenant_id, company_id, posting_date);
CREATE INDEX IF NOT EXISTS ix_posted_tax_entries_jurisdiction
    ON posted_tax_entries (tenant_id, company_id, jurisdiction, posting_date);

COMMIT;