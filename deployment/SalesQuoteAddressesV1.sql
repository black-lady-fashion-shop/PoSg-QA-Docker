BEGIN;
ALTER TABLE sales_quotes ADD COLUMN IF NOT EXISTS billing_address_id uuid NULL;
ALTER TABLE sales_quotes ADD COLUMN IF NOT EXISTS shipping_address_id uuid NULL;
ALTER TABLE sales_quotes ADD COLUMN IF NOT EXISTS updated_at timestamp with time zone NULL;
ALTER TABLE sales_quotes ADD COLUMN IF NOT EXISTS updated_by uuid NULL;
COMMIT;