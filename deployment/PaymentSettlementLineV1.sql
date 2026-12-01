BEGIN;
CREATE TABLE IF NOT EXISTS payment_settlement_lines (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    payment_gateway_id uuid NOT NULL REFERENCES payment_gateways(id),
    settlement_batch_id uuid NOT NULL REFERENCES sync_jobs(id),
    external_txn_id character varying(200) NOT NULL,
    settlement_date date NOT NULL,
    gross_amount numeric(18,6) NOT NULL,
    fee_amount numeric(18,6) NOT NULL,
    net_amount numeric(18,6) NOT NULL,
    currency_id uuid NOT NULL,
    reference_text character varying(500) NULL,
    match_status character varying(20) NOT NULL DEFAULT 'Unmatched',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_payment_settlement_lines PRIMARY KEY (id),
    CONSTRAINT uq_payment_settlement_lines_txn UNIQUE (tenant_id, payment_gateway_id, external_txn_id),
    CONSTRAINT ck_payment_settlement_lines_status CHECK (match_status IN ('Unmatched', 'Matched', 'Ignored')),
    CONSTRAINT ck_payment_settlement_lines_amounts CHECK (gross_amount > 0 AND fee_amount >= 0 AND net_amount > 0 AND gross_amount = fee_amount + net_amount)
);
COMMIT;
