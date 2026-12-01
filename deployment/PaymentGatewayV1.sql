BEGIN;
CREATE TABLE IF NOT EXISTS payment_gateways (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    gateway_code character varying(80) NOT NULL,
    gateway_name character varying(150) NOT NULL,
    status character varying(20) NOT NULL DEFAULT 'Active',
    created_at timestamp with time zone NOT NULL,
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    CONSTRAINT pk_payment_gateways PRIMARY KEY (id),
    CONSTRAINT uq_payment_gateways_code UNIQUE (tenant_id, gateway_code),
    CONSTRAINT ck_payment_gateways_status CHECK (status IN ('Active', 'Disconnected'))
);
COMMIT;
