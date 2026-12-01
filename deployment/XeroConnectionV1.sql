BEGIN;
CREATE TABLE IF NOT EXISTS xero_connections (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    xero_tenant_id character varying(64) NOT NULL,
    connection_label character varying(150) NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Active',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    CONSTRAINT pk_xero_connections PRIMARY KEY (id),
    CONSTRAINT uq_xero_connections_tenant UNIQUE (tenant_id, xero_tenant_id),
    CONSTRAINT ck_xero_connections_status CHECK (status IN ('Active', 'Disconnected'))
);
COMMIT;
