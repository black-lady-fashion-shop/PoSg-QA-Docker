-- One-time provision for existing PostgreSQL databases. New test databases use EnsureCreated.
BEGIN;
CREATE TABLE IF NOT EXISTS product_uom_conversions (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    product_id uuid NOT NULL,
    base_uom_id uuid NOT NULL,
    alternate_uom_id uuid NOT NULL,
    factor_to_base numeric(18,6) NOT NULL,
    status character varying(40) NOT NULL,
    created_at timestamp with time zone NOT NULL DEFAULT now(),
    created_by uuid NULL,
    CONSTRAINT pk_product_uom_conversions PRIMARY KEY (id),
    CONSTRAINT fk_product_uom_conversions_product FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE RESTRICT,
    CONSTRAINT fk_product_uom_conversions_base_uom FOREIGN KEY (base_uom_id) REFERENCES units_of_measure (id) ON DELETE RESTRICT,
    CONSTRAINT fk_product_uom_conversions_alternate_uom FOREIGN KEY (alternate_uom_id) REFERENCES units_of_measure (id) ON DELETE RESTRICT
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_product_uom_conversions_product_alternate ON product_uom_conversions (tenant_id, product_id, alternate_uom_id);
COMMIT;
