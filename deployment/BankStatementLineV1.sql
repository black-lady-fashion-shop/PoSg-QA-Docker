BEGIN;
CREATE TABLE IF NOT EXISTS bank_statement_lines (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    bank_account_id uuid NOT NULL REFERENCES bank_accounts(id),
    statement_batch_id uuid NOT NULL REFERENCES sync_jobs(id),
    external_line_id character varying(200) NOT NULL,
    line_date date NOT NULL,
    amount numeric(18,6) NOT NULL,
    currency_id uuid NOT NULL,
    description_text character varying(500) NULL,
    match_status character varying(20) NOT NULL DEFAULT 'Unmatched',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_bank_statement_lines PRIMARY KEY (id),
    CONSTRAINT uq_bank_statement_lines_line UNIQUE (tenant_id, bank_account_id, external_line_id),
    CONSTRAINT ck_bank_statement_lines_status CHECK (match_status IN ('Unmatched', 'Matched', 'Ignored')),
    CONSTRAINT ck_bank_statement_lines_amount CHECK (amount <> 0)
);
COMMIT;
