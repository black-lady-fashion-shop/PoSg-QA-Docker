BEGIN;
ALTER TABLE company_communication_profiles
    ADD COLUMN IF NOT EXISTS ui_theme_preset character varying(32) NOT NULL DEFAULT 'default',
    ADD COLUMN IF NOT EXISTS ui_layout character varying(32) NOT NULL DEFAULT 'grouped-nav',
    ADD COLUMN IF NOT EXISTS ui_density character varying(16) NOT NULL DEFAULT 'comfortable';
COMMIT;