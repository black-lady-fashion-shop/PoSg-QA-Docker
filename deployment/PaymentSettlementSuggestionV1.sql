BEGIN;
ALTER TABLE payment_settlement_lines DROP CONSTRAINT IF EXISTS ck_payment_settlement_lines_status;
ALTER TABLE payment_settlement_lines ADD CONSTRAINT ck_payment_settlement_lines_status CHECK (match_status IN ('Unmatched', 'Suggested', 'Matched', 'Ignored'));
CREATE TABLE IF NOT EXISTS payment_settlement_suggestions (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    settlement_line_id uuid NOT NULL REFERENCES payment_settlement_lines(id),
    sales_invoice_id uuid NOT NULL,
    match_basis character varying(40) NOT NULL,
    confidence smallint NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Suggested',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_payment_settlement_suggestions PRIMARY KEY (id),
    CONSTRAINT uq_payment_settlement_suggestions_line UNIQUE (settlement_line_id),
    CONSTRAINT ck_payment_settlement_suggestions_status CHECK (status IN ('Suggested', 'Accepted', 'Rejected'))
);
COMMIT;
