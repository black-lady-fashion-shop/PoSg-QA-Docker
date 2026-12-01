CREATE TABLE IF NOT EXISTS channel_price_policies (
    id uuid NOT NULL CONSTRAINT pk_channel_price_policies PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL REFERENCES integration_channels(id),
    is_enabled boolean NOT NULL DEFAULT false,
    currency_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_at timestamptz NULL,
    updated_by uuid NULL,
    CONSTRAINT uq_channel_price_policies_channel UNIQUE (tenant_id, integration_channel_id)
);

CREATE TABLE IF NOT EXISTS channel_price_policy_products (
    id uuid NOT NULL CONSTRAINT pk_channel_price_policy_products PRIMARY KEY,
    tenant_id uuid NOT NULL,
    policy_id uuid NOT NULL REFERENCES channel_price_policies(id),
    product_id uuid NOT NULL,
    is_included boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_channel_price_policy_product UNIQUE (policy_id, product_id)
);

CREATE TABLE IF NOT EXISTS channel_price_exports (
    id uuid NOT NULL CONSTRAINT pk_channel_price_exports PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL,
    product_id uuid NOT NULL,
    currency_id uuid NOT NULL,
    external_sku varchar(120) NOT NULL DEFAULT '',
    unit_price numeric(19,6) NOT NULL,
    status varchar(20) NOT NULL DEFAULT 'Pending',
    attempt_count int NOT NULL DEFAULT 0,
    idempotency_key varchar(200) NOT NULL,
    error_message varchar(2000) NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz NULL,
    CONSTRAINT uq_channel_price_exports_idempotency UNIQUE (tenant_id, idempotency_key)
);

CREATE TABLE IF NOT EXISTS channel_price_sync_errors (
    id uuid NOT NULL CONSTRAINT pk_channel_price_sync_errors PRIMARY KEY,
    tenant_id uuid NOT NULL,
    export_id uuid NOT NULL REFERENCES channel_price_exports(id),
    message varchar(2000) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS ix_channel_price_exports_status ON channel_price_exports (tenant_id, integration_channel_id, status);

ALTER TABLE channel_price_policies OWNER TO posg_app;
ALTER TABLE channel_price_policy_products OWNER TO posg_app;
ALTER TABLE channel_price_exports OWNER TO posg_app;
ALTER TABLE channel_price_sync_errors OWNER TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON channel_price_policies TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON channel_price_policy_products TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON channel_price_exports TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON channel_price_sync_errors TO posg_app;