BEGIN;
CREATE TABLE IF NOT EXISTS xero_posting_errors (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    xero_posting_item_id uuid NOT NULL REFERENCES xero_posting_items(id),
    posting_batch_id uuid NOT NULL,
    error_code character varying(40) NOT NULL,
    error_message character varying(2000) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_xero_posting_errors PRIMARY KEY (id)
);
CREATE INDEX IF NOT EXISTS ix_xero_posting_errors_tenant_company_created
    ON xero_posting_errors (tenant_id, company_id, created_at DESC);
COMMIT;
