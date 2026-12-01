BEGIN;
ALTER TABLE bank_statement_lines DROP CONSTRAINT IF EXISTS ck_bank_statement_lines_status;
ALTER TABLE bank_statement_lines ADD CONSTRAINT ck_bank_statement_lines_status CHECK (match_status IN ('Unmatched', 'Suggested', 'Matched', 'Ignored'));
CREATE TABLE IF NOT EXISTS bank_statement_suggestions (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    bank_statement_line_id uuid NOT NULL REFERENCES bank_statement_lines(id),
    settlement_line_id uuid NOT NULL REFERENCES payment_settlement_lines(id),
    match_basis character varying(40) NOT NULL,
    confidence smallint NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Suggested',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_bank_statement_suggestions PRIMARY KEY (id),
    CONSTRAINT uq_bank_statement_suggestions_line UNIQUE (bank_statement_line_id),
    CONSTRAINT ck_bank_statement_suggestions_status CHECK (status IN ('Suggested', 'Accepted', 'Rejected'))
);
COMMIT;
