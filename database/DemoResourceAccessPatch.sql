-- Idempotent resource-grant tables for demo volumes restored from pre-Phase-2 snapshot.
BEGIN;
CREATE TABLE IF NOT EXISTS user_branch_access (
    id uuid NOT NULL CONSTRAINT pk_user_branch_access PRIMARY KEY,
    tenant_id uuid NOT NULL,
    user_id uuid NOT NULL,
    branch_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_user_branch_access_unique_tenant_id_user_id_branch_id
    ON user_branch_access (tenant_id, user_id, branch_id);
CREATE TABLE IF NOT EXISTS user_warehouse_access (
    id uuid NOT NULL CONSTRAINT pk_user_warehouse_access PRIMARY KEY,
    tenant_id uuid NOT NULL,
    user_id uuid NOT NULL,
    warehouse_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_user_warehouse_access_unique_tenant_id_user_id_warehous
    ON user_warehouse_access (tenant_id, user_id, warehouse_id);
COMMIT;
