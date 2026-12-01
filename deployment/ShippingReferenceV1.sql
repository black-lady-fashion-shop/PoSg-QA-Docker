BEGIN;

CREATE TABLE IF NOT EXISTS carriers (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL REFERENCES tenants(id),
    carrier_code varchar(50) NOT NULL,
    carrier_name varchar(150) NOT NULL,
    status varchar(40) NOT NULL DEFAULT 'Active',
    CONSTRAINT uq_carriers_tenant_id UNIQUE (tenant_id, id),
    CONSTRAINT uq_carriers_tenant_code UNIQUE (tenant_id, carrier_code)
);

CREATE TABLE IF NOT EXISTS shipping_methods (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL REFERENCES tenants(id),
    carrier_id uuid NULL,
    method_code varchar(50) NOT NULL,
    method_name varchar(150) NOT NULL,
    status varchar(40) NOT NULL DEFAULT 'Active',
    CONSTRAINT uq_shipping_methods_tenant_code UNIQUE (tenant_id, method_code),
    CONSTRAINT fk_shipping_methods_carrier FOREIGN KEY (tenant_id, carrier_id)
        REFERENCES carriers (tenant_id, id)
);

GRANT SELECT, INSERT, UPDATE, DELETE ON carriers TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON shipping_methods TO posg_app;

COMMIT;