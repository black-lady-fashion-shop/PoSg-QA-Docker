-- Bootstrap inventory month-end close tables for QA/demo DBs (posg_app cannot CREATE in public).
GRANT CREATE ON SCHEMA public TO posg_app;
CREATE TABLE IF NOT EXISTS inventory_close_signoffs (
    id uuid PRIMARY KEY,
    snapshot_date date NOT NULL,
    evidence_status varchar(40) NOT NULL,
    prepared_by varchar(200) NULL,
    reviewed_by varchar(200) NULL,
    signoff_note varchar(1000) NULL,
    is_locked boolean NOT NULL DEFAULT false,
    locked_at timestamp with time zone NULL,
    locked_by varchar(255) NULL,
    unlocked_at timestamp with time zone NULL,
    unlocked_by varchar(255) NULL,
    lock_note varchar(1000) NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);

ALTER TABLE inventory_close_signoffs ADD COLUMN IF NOT EXISTS is_locked boolean NOT NULL DEFAULT false;
ALTER TABLE inventory_close_signoffs ADD COLUMN IF NOT EXISTS locked_at timestamp with time zone NULL;
ALTER TABLE inventory_close_signoffs ADD COLUMN IF NOT EXISTS locked_by varchar(255) NULL;
ALTER TABLE inventory_close_signoffs ADD COLUMN IF NOT EXISTS unlocked_at timestamp with time zone NULL;
ALTER TABLE inventory_close_signoffs ADD COLUMN IF NOT EXISTS unlocked_by varchar(255) NULL;
ALTER TABLE inventory_close_signoffs ADD COLUMN IF NOT EXISTS lock_note varchar(1000) NULL;

CREATE UNIQUE INDEX IF NOT EXISTS ux_inventory_close_signoffs_snapshot_date
    ON inventory_close_signoffs (snapshot_date);

CREATE TABLE IF NOT EXISTS inventory_close_signoff_audits (
    id uuid PRIMARY KEY,
    snapshot_date date NOT NULL,
    inventory_close_signoff_id uuid NULL,
    old_evidence_status varchar(40) NOT NULL,
    new_evidence_status varchar(40) NOT NULL,
    prepared_by varchar(200) NULL,
    reviewed_by varchar(200) NULL,
    signoff_note varchar(1000) NULL,
    changed_at timestamp with time zone NOT NULL,
    actor_user_name varchar(255) NULL,
    remote_ip_address varchar(80) NULL,
    user_agent varchar(500) NULL,
    message text NULL
);

CREATE INDEX IF NOT EXISTS ix_inventory_close_signoff_audits_snapshot_time
    ON inventory_close_signoff_audits (snapshot_date, changed_at);

CREATE TABLE IF NOT EXISTS inventory_close_evidence_archives (
    id uuid PRIMARY KEY,
    snapshot_date date NOT NULL,
    evidence_status varchar(40) NOT NULL,
    prepared_by varchar(200) NULL,
    reviewed_by varchar(200) NULL,
    is_locked boolean NOT NULL DEFAULT false,
    locked_at timestamp with time zone NULL,
    locked_by varchar(255) NULL,
    balance_rows integer NOT NULL,
    stock_value numeric NOT NULL,
    total_exception_rows integer NOT NULL,
    draft_adjustments integer NOT NULL,
    draft_transfers integer NOT NULL,
    ledger_movements integer NOT NULL,
    archived_at timestamp with time zone NOT NULL,
    archived_by varchar(255) NULL,
    archive_status varchar(40) NOT NULL,
    archive_note varchar(1000) NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_inventory_close_evidence_archives_snapshot_date
    ON inventory_close_evidence_archives (snapshot_date);

CREATE INDEX IF NOT EXISTS ix_inventory_close_evidence_archives_archived_at
    ON inventory_close_evidence_archives (archived_at);

ALTER TABLE inventory_close_signoffs OWNER TO posg_app;
ALTER TABLE inventory_close_signoff_audits OWNER TO posg_app;
ALTER TABLE inventory_close_evidence_archives OWNER TO posg_app;

GRANT SELECT, INSERT, UPDATE, DELETE ON inventory_close_signoffs TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON inventory_close_signoff_audits TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON inventory_close_evidence_archives TO posg_app;