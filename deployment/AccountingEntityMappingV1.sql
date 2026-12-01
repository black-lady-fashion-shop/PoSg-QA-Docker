BEGIN;
CREATE TABLE IF NOT EXISTS qbo_entity_mappings (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    qbo_connection_id uuid NOT NULL REFERENCES qbo_connections(id),
    mapping_kind character varying(20) NOT NULL,
    internal_entity_id uuid NOT NULL,
    external_entity_id character varying(80) NOT NULL,
    external_entity_name character varying(150) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    CONSTRAINT pk_qbo_entity_mappings PRIMARY KEY (id),
    CONSTRAINT ck_qbo_entity_mapping_kind CHECK (mapping_kind IN ('Customer', 'Item', 'TaxCode'))
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_qbo_entity_mappings_internal
    ON qbo_entity_mappings (tenant_id, qbo_connection_id, mapping_kind, internal_entity_id);
CREATE TABLE IF NOT EXISTS xero_entity_mappings (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    xero_connection_id uuid NOT NULL REFERENCES xero_connections(id),
    mapping_kind character varying(20) NOT NULL,
    internal_entity_id uuid NOT NULL,
    external_entity_id character varying(80) NOT NULL,
    external_entity_name character varying(150) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    CONSTRAINT pk_xero_entity_mappings PRIMARY KEY (id),
    CONSTRAINT ck_xero_entity_mapping_kind CHECK (mapping_kind IN ('Customer', 'Item', 'TaxCode'))
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_xero_entity_mappings_internal
    ON xero_entity_mappings (tenant_id, xero_connection_id, mapping_kind, internal_entity_id);
COMMIT;
