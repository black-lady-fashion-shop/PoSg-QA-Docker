CREATE TABLE IF NOT EXISTS channel_provider_price_observations (
    id uuid NOT NULL CONSTRAINT pk_channel_provider_price_observations PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL,
    product_id uuid NOT NULL,
    currency_id uuid NOT NULL,
    provider_system varchar(40) NOT NULL,
    external_variant_ref varchar(120) NOT NULL DEFAULT '',
    observed_unit_price numeric(18,6) NOT NULL,
    currency_code varchar(10) NOT NULL DEFAULT '',
    observed_at timestamptz NOT NULL,
    idempotency_key varchar(200) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_channel_provider_price_obs_idempotency UNIQUE (tenant_id, idempotency_key)
);

CREATE INDEX IF NOT EXISTS ix_channel_provider_price_obs_scope
    ON channel_provider_price_observations (tenant_id, company_id, integration_channel_id, product_id, observed_at DESC);

CREATE TABLE IF NOT EXISTS channel_price_override_events (
    id uuid NOT NULL CONSTRAINT pk_channel_price_override_events PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL,
    product_id uuid NOT NULL,
    currency_id uuid NOT NULL,
    provider_system varchar(40) NOT NULL,
    external_variant_ref varchar(120) NOT NULL DEFAULT '',
    baseline_unit_price numeric(18,6) NOT NULL,
    override_unit_price numeric(18,6) NOT NULL,
    override_reason varchar(500) NOT NULL DEFAULT '',
    recorded_at timestamptz NOT NULL,
    idempotency_key varchar(200) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_channel_price_override_events_idempotency UNIQUE (tenant_id, idempotency_key)
);

CREATE INDEX IF NOT EXISTS ix_channel_price_override_events_scope
    ON channel_price_override_events (tenant_id, company_id, integration_channel_id, product_id, recorded_at DESC);