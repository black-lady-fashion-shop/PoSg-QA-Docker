BEGIN;
CREATE TABLE IF NOT EXISTS woocommerce_stores (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL REFERENCES integration_channels(id),
    site_url character varying(200) NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Active',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    CONSTRAINT pk_woocommerce_stores PRIMARY KEY (id),
    CONSTRAINT uq_woocommerce_stores_site UNIQUE (tenant_id, site_url),
    CONSTRAINT uq_woocommerce_stores_channel UNIQUE (tenant_id, integration_channel_id),
    CONSTRAINT ck_woocommerce_stores_status CHECK (status IN ('Active', 'Disconnected'))
);
COMMIT;
