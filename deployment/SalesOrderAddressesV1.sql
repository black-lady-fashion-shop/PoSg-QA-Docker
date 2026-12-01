BEGIN;
ALTER TABLE sales_orders ADD COLUMN IF NOT EXISTS billing_address_id uuid NULL;
ALTER TABLE sales_orders ADD COLUMN IF NOT EXISTS shipping_address_id uuid NULL;
COMMIT;
