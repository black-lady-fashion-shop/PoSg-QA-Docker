CREATE TABLE IF NOT EXISTS channel_inventory_policies (
    id uuid NOT NULL CONSTRAINT pk_channel_inventory_policies PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL REFERENCES integration_channels(id),
    is_enabled boolean NOT NULL DEFAULT false,
    stock_buffer numeric(19,6) NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_at timestamptz NULL,
    updated_by uuid NULL,
    CONSTRAINT uq_channel_inventory_policies_channel UNIQUE (tenant_id, integration_channel_id)
);

CREATE TABLE IF NOT EXISTS channel_inventory_policy_warehouses (
    id uuid NOT NULL CONSTRAINT pk_channel_inventory_policy_warehouses PRIMARY KEY,
    tenant_id uuid NOT NULL,
    policy_id uuid NOT NULL REFERENCES channel_inventory_policies(id),
    warehouse_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_channel_inventory_policy_wh UNIQUE (policy_id, warehouse_id)
);

CREATE TABLE IF NOT EXISTS channel_inventory_policy_products (
    id uuid NOT NULL CONSTRAINT pk_channel_inventory_policy_products PRIMARY KEY,
    tenant_id uuid NOT NULL,
    policy_id uuid NOT NULL REFERENCES channel_inventory_policies(id),
    product_id uuid NOT NULL,
    is_included boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_channel_inventory_policy_product UNIQUE (policy_id, product_id)
);

CREATE TABLE IF NOT EXISTS channel_inventory_exports (
    id uuid NOT NULL CONSTRAINT pk_channel_inventory_exports PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL,
    product_id uuid NOT NULL,
    warehouse_id uuid NULL,
    external_ref varchar(120) NOT NULL DEFAULT '',
    export_quantity int NOT NULL DEFAULT 0,
    status varchar(20) NOT NULL DEFAULT 'Pending',
    attempt_count int NOT NULL DEFAULT 0,
    idempotency_key varchar(200) NOT NULL,
    error_message varchar(2000) NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz NULL,
    CONSTRAINT uq_channel_inventory_exports_idempotency UNIQUE (tenant_id, idempotency_key)
);

CREATE TABLE IF NOT EXISTS channel_inventory_sync_errors (
    id uuid NOT NULL CONSTRAINT pk_channel_inventory_sync_errors PRIMARY KEY,
    tenant_id uuid NOT NULL,
    export_id uuid NOT NULL REFERENCES channel_inventory_exports(id),
    message varchar(2000) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS ix_channel_inventory_exports_status ON channel_inventory_exports (tenant_id, integration_channel_id, status);

ALTER TABLE channel_inventory_policies OWNER TO posg_app;
ALTER TABLE channel_inventory_policy_warehouses OWNER TO posg_app;
ALTER TABLE channel_inventory_policy_products OWNER TO posg_app;
ALTER TABLE channel_inventory_exports OWNER TO posg_app;
ALTER TABLE channel_inventory_sync_errors OWNER TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON channel_inventory_policies TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON channel_inventory_policy_warehouses TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON channel_inventory_policy_products TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON channel_inventory_exports TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON channel_inventory_sync_errors TO posg_app;