BEGIN;
CREATE TABLE IF NOT EXISTS reconciliation_match_groups (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    bank_statement_line_id uuid NOT NULL REFERENCES bank_statement_lines(id),
    currency_id uuid NOT NULL,
    bank_amount numeric(18,4) NOT NULL,
    matched_amount numeric(18,4) NOT NULL,
    residual_amount numeric(18,4) NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Confirmed',
    reason character varying(500) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_reconciliation_match_groups PRIMARY KEY (id),
    CONSTRAINT uq_reconciliation_match_groups_bank_line UNIQUE (bank_statement_line_id),
    CONSTRAINT ck_reconciliation_match_groups_status CHECK (status IN ('Confirmed'))
);
CREATE TABLE IF NOT EXISTS reconciliation_match_group_items (
    id uuid NOT NULL,
    group_id uuid NOT NULL REFERENCES reconciliation_match_groups(id),
    settlement_line_id uuid NOT NULL REFERENCES payment_settlement_lines(id),
    allocated_amount numeric(18,4) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    CONSTRAINT pk_reconciliation_match_group_items PRIMARY KEY (id),
    CONSTRAINT uq_reconciliation_match_group_items_settlement UNIQUE (settlement_line_id)
);
COMMIT;