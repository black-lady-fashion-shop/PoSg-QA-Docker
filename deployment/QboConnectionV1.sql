BEGIN;
CREATE TABLE IF NOT EXISTS qbo_connections (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    realm_id character varying(32) NOT NULL,
    connection_label character varying(150) NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Active',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    CONSTRAINT pk_qbo_connections PRIMARY KEY (id),
    CONSTRAINT uq_qbo_connections_realm UNIQUE (tenant_id, realm_id),
    CONSTRAINT ck_qbo_connections_status CHECK (status IN ('Active', 'Disconnected'))
);
COMMIT;
