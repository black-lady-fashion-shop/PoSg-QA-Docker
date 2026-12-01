BEGIN;
ALTER TABLE purchase_orders ADD COLUMN IF NOT EXISTS billing_address_id uuid NULL;
ALTER TABLE purchase_orders ADD COLUMN IF NOT EXISTS shipping_address_id uuid NULL;
ALTER TABLE supplier_bills ADD COLUMN IF NOT EXISTS billing_address_id uuid NULL;
COMMIT;
