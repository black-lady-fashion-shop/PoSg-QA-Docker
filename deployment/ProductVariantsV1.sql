BEGIN;
CREATE TABLE IF NOT EXISTS product_variants (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    parent_product_id uuid NOT NULL,
    variant_product_id uuid NOT NULL,
    variant_label character varying(120) NULL,
    status character varying(40) NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_product_variants PRIMARY KEY (id),
    CONSTRAINT uq_product_variants_parent_variant UNIQUE (parent_product_id, variant_product_id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_product_variants_active_variant
    ON product_variants (tenant_id, variant_product_id)
    WHERE status = 'Active';
COMMIT;
