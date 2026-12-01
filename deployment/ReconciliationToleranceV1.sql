BEGIN;
CREATE TABLE IF NOT EXISTS reconciliation_tolerances (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    tolerance_code character varying(40) NOT NULL,
    tolerance_name character varying(150) NOT NULL,
    amount_tolerance numeric(18,4) NOT NULL DEFAULT 0,
    percent_tolerance numeric(9,4) NOT NULL DEFAULT 0,
    status character varying(20) NOT NULL DEFAULT 'Active',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_reconciliation_tolerances PRIMARY KEY (id),
    CONSTRAINT uq_reconciliation_tolerances_code UNIQUE (tenant_id, company_id, tolerance_code),
    CONSTRAINT ck_reconciliation_tolerances_status CHECK (status IN ('Active', 'Inactive'))
);
CREATE TABLE IF NOT EXISTS advanced_reconciliation_rules (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    rule_code character varying(40) NOT NULL,
    rule_name character varying(150) NOT NULL,
    match_basis character varying(40) NOT NULL DEFAULT 'SettlementTxnId',
    tolerance_id uuid NULL REFERENCES reconciliation_tolerances(id),
    prefer_exact_match boolean NOT NULL DEFAULT true,
    status character varying(20) NOT NULL DEFAULT 'Active',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_advanced_reconciliation_rules PRIMARY KEY (id),
    CONSTRAINT uq_advanced_reconciliation_rules_code UNIQUE (tenant_id, company_id, rule_code),
    CONSTRAINT ck_advanced_reconciliation_rules_status CHECK (status IN ('Active', 'Inactive')),
    CONSTRAINT ck_advanced_reconciliation_rules_basis CHECK (match_basis IN ('SettlementTxnId', 'SettlementReference', 'AmountWindow'))
);
COMMIT;