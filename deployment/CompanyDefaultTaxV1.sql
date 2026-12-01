BEGIN;
ALTER TABLE companies ADD COLUMN IF NOT EXISTS default_tax_code_id uuid NULL;
COMMIT;
