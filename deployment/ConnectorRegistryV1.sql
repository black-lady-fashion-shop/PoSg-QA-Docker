BEGIN;
CREATE TABLE IF NOT EXISTS connector_types (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    connector_code character varying(40) NOT NULL,
    connector_name character varying(150) NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Enabled',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    is_deleted boolean NOT NULL DEFAULT false,
    CONSTRAINT pk_connector_types PRIMARY KEY (id),
    CONSTRAINT uq_connector_types_tenant_code UNIQUE (tenant_id, connector_code),
    CONSTRAINT ck_connector_types_status CHECK (status IN ('Enabled', 'Disabled'))
);
COMMIT;
