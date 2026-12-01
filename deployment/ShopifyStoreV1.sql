BEGIN;
CREATE TABLE IF NOT EXISTS shopify_stores (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL REFERENCES integration_channels(id),
    shop_domain character varying(200) NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Active',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    CONSTRAINT pk_shopify_stores PRIMARY KEY (id),
    CONSTRAINT uq_shopify_stores_domain UNIQUE (tenant_id, shop_domain),
    CONSTRAINT uq_shopify_stores_channel UNIQUE (tenant_id, integration_channel_id),
    CONSTRAINT ck_shopify_stores_status CHECK (status IN ('Active', 'Disconnected'))
);
COMMIT;
