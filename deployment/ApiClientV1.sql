BEGIN;
CREATE TABLE IF NOT EXISTS api_clients (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    client_code character varying(40) NOT NULL,
    client_name character varying(150) NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Active',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    CONSTRAINT pk_api_clients PRIMARY KEY (id),
    CONSTRAINT uq_api_clients_code UNIQUE (tenant_id, company_id, client_code),
    CONSTRAINT ck_api_clients_status CHECK (status IN ('Active', 'Revoked'))
);
CREATE TABLE IF NOT EXISTS api_access_tokens (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    client_id uuid NOT NULL REFERENCES api_clients(id),
    token_hint character varying(8) NOT NULL,
    token_ciphertext text NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Active',
    created_at timestamp with time zone NOT NULL,
    revoked_at timestamp with time zone NULL,
    CONSTRAINT pk_api_access_tokens PRIMARY KEY (id),
    CONSTRAINT ck_api_access_tokens_status CHECK (status IN ('Active', 'Revoked'))
);
COMMIT;