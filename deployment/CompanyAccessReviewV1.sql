-- Idempotent so a later Deployment script can still run when this table already exists.
BEGIN;
CREATE TABLE IF NOT EXISTS user_company_access (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    user_id uuid NOT NULL,
    company_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL DEFAULT now(),
    created_by uuid NULL,
    CONSTRAINT pk_user_company_access PRIMARY KEY (id),
    CONSTRAINT fk_user_company_access_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id) ON DELETE RESTRICT,
    CONSTRAINT fk_user_company_access_user FOREIGN KEY (user_id) REFERENCES identity_users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_user_company_access_company FOREIGN KEY (company_id) REFERENCES companies (id) ON DELETE RESTRICT
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_user_company_access_tenant_user_company ON user_company_access (tenant_id, user_id, company_id);
CREATE INDEX IF NOT EXISTS "IX_user_company_access_company_id" ON user_company_access (company_id);
CREATE INDEX IF NOT EXISTS "IX_user_company_access_user_id" ON user_company_access (user_id);
COMMIT;
