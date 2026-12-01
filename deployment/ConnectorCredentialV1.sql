BEGIN;
CREATE TABLE IF NOT EXISTS connector_credentials (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    connector_type_id uuid NOT NULL REFERENCES connector_types(id),
    credential_kind character varying(40) NOT NULL,
    ciphertext text NOT NULL,
    hint character varying(8) NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Active',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    revoked_at timestamp with time zone NULL,
    CONSTRAINT pk_connector_credentials PRIMARY KEY (id),
    CONSTRAINT ck_connector_credentials_kind CHECK (credential_kind IN ('ApiKey', 'ClientSecret', 'AccessToken', 'WebhookSecret')),
    CONSTRAINT ck_connector_credentials_status CHECK (status IN ('Active', 'Revoked'))
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_connector_credentials_active_kind
    ON connector_credentials (tenant_id, connector_type_id, credential_kind)
    WHERE status = 'Active';
CREATE TABLE IF NOT EXISTS connector_sync_settings (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    connector_type_id uuid NOT NULL REFERENCES connector_types(id),
    direction character varying(20) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    CONSTRAINT pk_connector_sync_settings PRIMARY KEY (id),
    CONSTRAINT uq_connector_sync_settings_connector UNIQUE (tenant_id, connector_type_id),
    CONSTRAINT ck_connector_sync_direction CHECK (direction IN ('Off', 'Inbound', 'Outbound', 'Both'))
);
COMMIT;
