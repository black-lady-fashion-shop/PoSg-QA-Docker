BEGIN;
CREATE TABLE IF NOT EXISTS bank_accounts (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    account_code character varying(80) NOT NULL,
    account_name character varying(150) NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Active',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    CONSTRAINT pk_bank_accounts PRIMARY KEY (id),
    CONSTRAINT uq_bank_accounts_code UNIQUE (tenant_id, account_code),
    CONSTRAINT ck_bank_accounts_status CHECK (status IN ('Active', 'Disconnected'))
);
COMMIT;
