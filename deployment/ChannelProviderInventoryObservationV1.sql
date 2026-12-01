CREATE TABLE IF NOT EXISTS channel_provider_inventory_observations (
    id uuid NOT NULL CONSTRAINT pk_channel_provider_inventory_observations PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL,
    product_id uuid NOT NULL,
    warehouse_id uuid NULL,
    provider_system varchar(40) NOT NULL,
    external_item_ref varchar(120) NOT NULL DEFAULT '',
    external_location_ref varchar(120) NOT NULL DEFAULT '',
    observed_quantity numeric(18,6) NOT NULL,
    uom_code varchar(20) NOT NULL DEFAULT 'EA',
    observed_at timestamptz NOT NULL,
    idempotency_key varchar(200) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_channel_provider_inv_obs_idempotency UNIQUE (tenant_id, idempotency_key)
);

CREATE INDEX IF NOT EXISTS ix_channel_provider_inv_obs_scope
    ON channel_provider_inventory_observations (tenant_id, company_id, integration_channel_id, product_id, warehouse_id, observed_at DESC);