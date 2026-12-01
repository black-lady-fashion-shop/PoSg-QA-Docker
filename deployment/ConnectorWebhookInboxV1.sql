BEGIN;
CREATE TABLE IF NOT EXISTS connector_webhook_inbox (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    idempotency_key character varying(200) NOT NULL,
    event_type character varying(40) NOT NULL,
    payload text NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Received',
    sync_job_id uuid NULL REFERENCES sync_jobs(id),
    staged_job_id uuid NULL,
    retry_count integer NOT NULL DEFAULT 0,
    error_message character varying(2000) NULL,
    created_at timestamp with time zone NOT NULL,
    processed_at timestamp with time zone NULL,
    CONSTRAINT pk_connector_webhook_inbox PRIMARY KEY (id),
    CONSTRAINT ck_connector_webhook_inbox_status CHECK (status IN ('Received', 'Processing', 'Succeeded', 'Failed', 'Duplicate'))
);
CREATE INDEX IF NOT EXISTS ix_connector_webhook_inbox_tenant_created
    ON connector_webhook_inbox (tenant_id, created_at DESC);
CREATE TABLE IF NOT EXISTS sync_idempotency_keys (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    scope character varying(40) NOT NULL,
    idempotency_key character varying(200) NOT NULL,
    result_entity_type character varying(40) NOT NULL,
    result_entity_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    CONSTRAINT pk_sync_idempotency_keys PRIMARY KEY (id),
    CONSTRAINT uq_sync_idempotency_keys UNIQUE (tenant_id, scope, idempotency_key)
);
COMMIT;
