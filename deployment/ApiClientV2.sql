BEGIN;
CREATE TABLE IF NOT EXISTS api_request_logs (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    client_id uuid NOT NULL REFERENCES api_clients(id),
    route character varying(200) NOT NULL,
    method character varying(10) NOT NULL,
    status_code integer NOT NULL,
    duration_ms integer NOT NULL,
    token_hint character varying(8) NULL,
    created_at timestamp with time zone NOT NULL,
    CONSTRAINT pk_api_request_logs PRIMARY KEY (id)
);
CREATE INDEX IF NOT EXISTS ix_api_request_logs_client_created ON api_request_logs (client_id, created_at DESC);
CREATE TABLE IF NOT EXISTS api_rate_limit_windows (
    client_id uuid NOT NULL REFERENCES api_clients(id),
    window_key character varying(48) NOT NULL,
    request_count integer NOT NULL,
    window_started_at timestamp with time zone NOT NULL,
    CONSTRAINT pk_api_rate_limit_windows PRIMARY KEY (client_id, window_key)
);
COMMIT;