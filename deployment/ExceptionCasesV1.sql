-- Bootstrap exception_cases for volumes restored before this table shipped.
CREATE TABLE IF NOT EXISTS exception_cases (
    id uuid NOT NULL CONSTRAINT pk_exception_cases PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NULL,
    case_type varchar(80) NOT NULL DEFAULT '',
    severity varchar(40) NOT NULL DEFAULT 'Warning',
    status varchar(40) NOT NULL DEFAULT 'Open',
    title varchar(200) NOT NULL DEFAULT '',
    description text NULL,
    assigned_to uuid NULL,
    related_entity_type varchar(80) NULL,
    related_entity_id uuid NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    resolved_at timestamptz NULL,
    resolved_by uuid NULL,
    resolution_reason text NULL,
    due_date date NULL,
    revision integer NOT NULL DEFAULT 0
);

ALTER TABLE exception_cases OWNER TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON exception_cases TO posg_app;