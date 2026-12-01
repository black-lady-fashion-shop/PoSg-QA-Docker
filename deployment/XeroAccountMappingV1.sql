BEGIN;
CREATE TABLE IF NOT EXISTS xero_account_mappings (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    xero_connection_id uuid NOT NULL REFERENCES xero_connections(id),
    mapping_kind character varying(40) NOT NULL,
    external_account_id character varying(80) NOT NULL,
    external_account_name character varying(150) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    CONSTRAINT pk_xero_account_mappings PRIMARY KEY (id),
    CONSTRAINT ck_xero_account_mapping_kind CHECK (mapping_kind IN ('AccountsReceivable', 'SalesRevenue', 'SalesTaxPayable'))
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_xero_account_mappings_kind
    ON xero_account_mappings (tenant_id, xero_connection_id, mapping_kind);
COMMIT;
