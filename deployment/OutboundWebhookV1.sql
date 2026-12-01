BEGIN;
CREATE TABLE IF NOT EXISTS outbound_webhook_subscriptions (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    subscription_code character varying(40) NOT NULL,
    destination_url character varying(500) NOT NULL,
    secret_ciphertext text NOT NULL,
    allowed_event_types text NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Active',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_outbound_webhook_subscriptions PRIMARY KEY (id),
    CONSTRAINT uq_outbound_webhook_subscriptions_code UNIQUE (tenant_id, company_id, subscription_code),
    CONSTRAINT ck_outbound_webhook_subscriptions_status CHECK (status IN ('Active', 'Inactive'))
);
CREATE TABLE IF NOT EXISTS outbound_webhook_deliveries (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    subscription_id uuid NOT NULL REFERENCES outbound_webhook_subscriptions(id),
    event_type character varying(80) NOT NULL,
    idempotency_key character varying(200) NOT NULL,
    payload text NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Pending',
    attempt_count smallint NOT NULL DEFAULT 0,
    last_error character varying(2000) NULL,
    created_at timestamp with time zone NOT NULL,
    delivered_at timestamp with time zone NULL,
    CONSTRAINT pk_outbound_webhook_deliveries PRIMARY KEY (id),
    CONSTRAINT uq_outbound_webhook_deliveries_event UNIQUE (tenant_id, subscription_id, idempotency_key),
    CONSTRAINT ck_outbound_webhook_deliveries_status CHECK (status IN ('Pending', 'Delivered', 'Failed', 'Dead'))
);
COMMIT;