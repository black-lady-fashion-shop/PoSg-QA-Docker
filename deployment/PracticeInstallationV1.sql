-- Practice / training install registry (Sample Data Wizard).
CREATE TABLE IF NOT EXISTS practice_installations (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    owner_user_id uuid NULL,
    install_kind varchar(40) NOT NULL,
    public_session_key varchar(80) NULL,
    pack_id varchar(120) NOT NULL,
    pack_version varchar(40) NOT NULL,
    profile_card varchar(40) NOT NULL DEFAULT 'wholesale',
    status varchar(40) NOT NULL,
    chapters_json text NOT NULL DEFAULT '[]',
    record_keys_json text NOT NULL DEFAULT '{}',
    anchor_sales_order_id uuid NULL,
    anchor_sales_invoice_id uuid NULL,
    created_at timestamptz NOT NULL,
    expires_at timestamptz NULL,
    verified_at timestamptz NULL,
    last_error text NULL,
    install_lock_token varchar(80) NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_practice_installations_tenant_company
    ON practice_installations (tenant_id, company_id);

CREATE UNIQUE INDEX IF NOT EXISTS uq_practice_installations_public_session
    ON practice_installations (public_session_key)
    WHERE public_session_key IS NOT NULL;

CREATE INDEX IF NOT EXISTS ix_practice_installations_tenant_status
    ON practice_installations (tenant_id, status);