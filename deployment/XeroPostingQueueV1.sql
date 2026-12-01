BEGIN;
CREATE TABLE IF NOT EXISTS xero_posting_items (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    xero_connection_id uuid NOT NULL REFERENCES xero_connections(id),
    sales_invoice_id uuid NOT NULL,
    posting_batch_id uuid NOT NULL,
    document_number character varying(80) NOT NULL,
    total_amount numeric(18,4) NOT NULL,
    post_status character varying(20) NOT NULL DEFAULT 'Queued',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_xero_posting_items PRIMARY KEY (id),
    CONSTRAINT ck_xero_posting_items_status CHECK (post_status IN ('Queued', 'Posted', 'Failed'))
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_xero_posting_items_open_invoice
    ON xero_posting_items (tenant_id, sales_invoice_id)
    WHERE post_status = 'Queued';
COMMIT;
