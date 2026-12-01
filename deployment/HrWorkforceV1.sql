BEGIN;

CREATE TABLE IF NOT EXISTS hr_departments (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    code varchar(32) NOT NULL,
    name varchar(160) NOT NULL,
    active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid,
    UNIQUE (tenant_id, company_id, code)
);

CREATE TABLE IF NOT EXISTS hr_positions (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    department_id uuid NOT NULL REFERENCES hr_departments(id),
    code varchar(32) NOT NULL,
    title varchar(120) NOT NULL,
    active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid,
    UNIQUE (tenant_id, company_id, department_id, code)
);

CREATE TABLE IF NOT EXISTS hr_employees (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    employee_no varchar(32) NOT NULL,
    display_name varchar(160) NOT NULL,
    user_id uuid,
    status varchar(16) NOT NULL DEFAULT 'Active',
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid,
    UNIQUE (tenant_id, company_id, employee_no)
);

CREATE TABLE IF NOT EXISTS hr_employment_history (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    employee_id uuid NOT NULL REFERENCES hr_employees(id),
    position_id uuid NOT NULL REFERENCES hr_positions(id),
    branch_id uuid NOT NULL,
    warehouse_id uuid,
    start_date date NOT NULL,
    end_date date,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid,
    CHECK (end_date IS NULL OR end_date >= start_date)
);

CREATE INDEX IF NOT EXISTS ix_hr_employment_employee_dates
    ON hr_employment_history (tenant_id, company_id, employee_id, start_date);

CREATE TABLE IF NOT EXISTS hr_shifts (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    code varchar(32) NOT NULL,
    start_time time NOT NULL,
    end_time time NOT NULL,
    timezone varchar(64) NOT NULL DEFAULT 'Asia/Karachi',
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid,
    UNIQUE (tenant_id, company_id, code)
);

CREATE TABLE IF NOT EXISTS hr_shift_assignments (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    employee_id uuid NOT NULL REFERENCES hr_employees(id),
    shift_id uuid NOT NULL REFERENCES hr_shifts(id),
    work_date date NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid,
    UNIQUE (tenant_id, company_id, employee_id, work_date, shift_id)
);

CREATE TABLE IF NOT EXISTS hr_attendance_records (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    employee_id uuid NOT NULL REFERENCES hr_employees(id),
    shift_assignment_id uuid REFERENCES hr_shift_assignments(id),
    check_in timestamptz NOT NULL,
    check_out timestamptz,
    approved_minutes integer,
    status varchar(16) NOT NULL DEFAULT 'Open',
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid
);

CREATE INDEX IF NOT EXISTS ix_hr_attendance_employee
    ON hr_attendance_records (tenant_id, company_id, employee_id, check_in);

CREATE TABLE IF NOT EXISTS hr_leave_requests (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    employee_id uuid NOT NULL REFERENCES hr_employees(id),
    leave_type varchar(24) NOT NULL,
    starts_on date NOT NULL,
    ends_on date NOT NULL,
    units numeric(9,4) NOT NULL,
    status varchar(16) NOT NULL DEFAULT 'Draft',
    approver_id uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid,
    CHECK (ends_on >= starts_on)
);

CREATE TABLE IF NOT EXISTS hr_leave_entries (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    employee_id uuid NOT NULL REFERENCES hr_employees(id),
    leave_type varchar(24) NOT NULL,
    effective_date date NOT NULL,
    signed_units numeric(9,4) NOT NULL,
    source_request_id uuid REFERENCES hr_leave_requests(id),
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid
);

COMMIT;