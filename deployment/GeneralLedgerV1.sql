BEGIN;

CREATE TABLE IF NOT EXISTS gl_accounts (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    code varchar(32) NOT NULL,
    name varchar(160) NOT NULL,
    account_type varchar(16) NOT NULL CHECK (account_type IN ('Asset','Liability','Equity','Revenue','Expense')),
    control_kind varchar(24),
    active boolean NOT NULL DEFAULT true,
    UNIQUE (tenant_id, company_id, id),
    UNIQUE (tenant_id, company_id, code)
);

CREATE TABLE IF NOT EXISTS gl_periods (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    fiscal_year_id uuid NOT NULL REFERENCES fiscal_years(id),
    start_date date NOT NULL,
    end_date date NOT NULL CHECK (end_date >= start_date),
    status varchar(16) NOT NULL CHECK (status IN ('Open','Closed')),
    closed_at timestamptz,
    closed_by uuid,
    UNIQUE (tenant_id, company_id, id),
    UNIQUE (tenant_id, company_id, start_date)
);

CREATE TABLE IF NOT EXISTS gl_posting_rules (
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    event_type varchar(48) NOT NULL,
    rule_version integer NOT NULL CHECK (rule_version > 0),
    effective_from date NOT NULL,
    component_key varchar(32) NOT NULL,
    required boolean NOT NULL DEFAULT true,
    debit_account_id uuid NOT NULL,
    credit_account_id uuid NOT NULL,
    PRIMARY KEY (tenant_id, company_id, event_type, rule_version, component_key),
    CHECK (debit_account_id <> credit_account_id),
    FOREIGN KEY (tenant_id, company_id, debit_account_id) REFERENCES gl_accounts(tenant_id, company_id, id),
    FOREIGN KEY (tenant_id, company_id, credit_account_id) REFERENCES gl_accounts(tenant_id, company_id, id)
);

CREATE TABLE IF NOT EXISTS gl_journals (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    period_id uuid NOT NULL,
    posting_date date NOT NULL,
    currency_id uuid NOT NULL REFERENCES currencies(id),
    base_currency_id uuid NOT NULL REFERENCES currencies(id),
    posted_at timestamptz NOT NULL,
    posted_by uuid NOT NULL,
    UNIQUE (tenant_id, company_id, id),
    FOREIGN KEY (tenant_id, company_id, period_id) REFERENCES gl_periods(tenant_id, company_id, id)
);

CREATE TABLE IF NOT EXISTS gl_journal_lines (
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    journal_id uuid NOT NULL,
    line_no integer NOT NULL CHECK (line_no > 0),
    account_id uuid NOT NULL,
    side char(1) NOT NULL CHECK (side IN ('D','C')),
    amount numeric(19,4) NOT NULL CHECK (amount > 0),
    base_amount numeric(19,4) NOT NULL CHECK (base_amount > 0),
    branch_id uuid REFERENCES branches(id),
    PRIMARY KEY (tenant_id, company_id, journal_id, line_no),
    FOREIGN KEY (tenant_id, company_id, journal_id) REFERENCES gl_journals(tenant_id, company_id, id),
    FOREIGN KEY (tenant_id, company_id, account_id) REFERENCES gl_accounts(tenant_id, company_id, id)
);

CREATE TABLE IF NOT EXISTS gl_posting_events (
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    event_type varchar(48) NOT NULL,
    source_id uuid NOT NULL,
    source_version integer NOT NULL CHECK (source_version > 0),
    payload_hash varchar(64) NOT NULL,
    journal_id uuid NOT NULL,
    rule_version integer NOT NULL CHECK (rule_version > 0),
    PRIMARY KEY (tenant_id, company_id, event_type, source_id, source_version),
    UNIQUE (tenant_id, company_id, journal_id),
    FOREIGN KEY (tenant_id, company_id, journal_id) REFERENCES gl_journals(tenant_id, company_id, id)
);

CREATE INDEX IF NOT EXISTS ix_gl_journals_company_date ON gl_journals (tenant_id, company_id, posting_date);
CREATE INDEX IF NOT EXISTS ix_gl_journal_lines_company_account ON gl_journal_lines (tenant_id, company_id, account_id);

GRANT SELECT, INSERT, UPDATE ON gl_accounts, gl_periods, gl_posting_rules TO posg_app;
GRANT SELECT, INSERT ON gl_journals, gl_journal_lines, gl_posting_events TO posg_app;

COMMIT;
