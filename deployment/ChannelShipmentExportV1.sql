CREATE TABLE IF NOT EXISTS channel_shipment_exports (
    id uuid NOT NULL CONSTRAINT pk_channel_shipment_exports PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL REFERENCES integration_channels(id),
    shipment_id uuid NOT NULL,
    external_order_id varchar(120) NOT NULL,
    tracking_number varchar(200) NOT NULL DEFAULT '',
    status varchar(20) NOT NULL DEFAULT 'Pending',
    attempt_count int NOT NULL DEFAULT 0,
    idempotency_key varchar(200) NOT NULL,
    external_fulfillment_ref varchar(200) NULL,
    error_message varchar(2000) NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz NULL,
    CONSTRAINT uq_channel_shipment_exports_idempotency UNIQUE (tenant_id, idempotency_key)
);

CREATE INDEX IF NOT EXISTS ix_channel_shipment_exports_status ON channel_shipment_exports (tenant_id, integration_channel_id, status);

ALTER TABLE channel_shipment_exports OWNER TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON channel_shipment_exports TO posg_app;