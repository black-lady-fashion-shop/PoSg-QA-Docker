BEGIN;
CREATE TABLE IF NOT EXISTS party_addresses (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    party_id uuid NOT NULL,
    address_type character varying(40) NOT NULL,
    address_line1 character varying(250) NOT NULL,
    address_line2 character varying(250) NULL,
    city character varying(100) NULL,
    state_region character varying(100) NULL,
    postal_code character varying(30) NULL,
    country_code character(2) NULL,
    is_primary boolean NOT NULL DEFAULT false,
    created_at timestamp with time zone NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    is_deleted boolean NOT NULL DEFAULT false,
    CONSTRAINT pk_party_addresses PRIMARY KEY (id)
);
COMMIT;
