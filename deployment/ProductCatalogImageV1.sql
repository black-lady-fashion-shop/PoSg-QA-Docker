BEGIN;
CREATE TABLE IF NOT EXISTS product_catalog_images (
    product_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    image_file_name character varying(120) NOT NULL,
    image_content_type character varying(80) NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT now(),
    updated_by uuid NULL,
    CONSTRAINT pk_product_catalog_images PRIMARY KEY (product_id)
);
COMMIT;
