BEGIN;

DO $PoSg$
BEGIN
    IF to_regclass('public.carriers') IS NOT NULL
       AND to_regclass('public.shipping_methods') IS NOT NULL
       AND to_regclass('public.shipments') IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_shipments_carrier') THEN
        ALTER TABLE shipments
            ADD CONSTRAINT fk_shipments_carrier
            FOREIGN KEY (tenant_id, carrier_id)
            REFERENCES carriers (tenant_id, id);
    END IF;

    IF to_regclass('public.shipping_methods') IS NOT NULL
       AND to_regclass('public.shipments') IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_shipments_shipping_method') THEN
        ALTER TABLE shipments
            ADD CONSTRAINT fk_shipments_shipping_method
            FOREIGN KEY (shipping_method_id)
            REFERENCES shipping_methods (id);
    END IF;
END $PoSg$;

COMMIT;