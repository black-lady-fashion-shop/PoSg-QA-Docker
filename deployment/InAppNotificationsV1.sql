CREATE TABLE IF NOT EXISTS in_app_notifications (
    id uuid NOT NULL CONSTRAINT pk_in_app_notifications PRIMARY KEY,
    tenant_id uuid NOT NULL,
    user_id uuid NOT NULL,
    title varchar(200) NOT NULL,
    body varchar(2000) NOT NULL DEFAULT '',
    exception_case_id uuid NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    read_at timestamptz NULL
);

CREATE INDEX IF NOT EXISTS ix_in_app_notifications_user_unread
    ON in_app_notifications (tenant_id, user_id, read_at);

ALTER TABLE in_app_notifications OWNER TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON in_app_notifications TO posg_app;

CREATE UNIQUE INDEX IF NOT EXISTS uq_in_app_notifications_case_user
    ON in_app_notifications (tenant_id, user_id, exception_case_id)
    WHERE exception_case_id IS NOT NULL;