BEGIN;

CREATE TABLE IF NOT EXISTS gl_manual_drafts (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL REFERENCES companies(id),
    posting_date date NOT NULL,
    currency_id uuid NOT NULL REFERENCES currencies(id),
    memo varchar(500) NOT NULL CHECK (btrim(memo) <> ''),
    status varchar(16) NOT NULL CHECK (status IN ('Draft', 'Submitted', 'Approved')),
    created_by uuid NOT NULL,
    created_at timestamptz NOT NULL,
    submitted_by uuid,
    submitted_at timestamptz,
    approved_by uuid,
    approved_at timestamptz,
    UNIQUE (tenant_id, company_id, id),
    CHECK ((submitted_by IS NOT NULL) = (submitted_at IS NOT NULL)),
    CHECK ((approved_by IS NOT NULL) = (approved_at IS NOT NULL)),
    CHECK ((status IN ('Submitted', 'Approved')) = (submitted_at IS NOT NULL)),
    CHECK ((status = 'Approved') = (approved_at IS NOT NULL)),
    CHECK (approved_by IS NULL OR (approved_by <> created_by AND approved_by <> submitted_by))
);

CREATE TABLE IF NOT EXISTS gl_manual_draft_lines (
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    draft_id uuid NOT NULL,
    line_no integer NOT NULL CHECK (line_no > 0),
    account_id uuid NOT NULL,
    side char(1) NOT NULL CHECK (side IN ('D', 'C')),
    amount numeric(19,4) NOT NULL CHECK (amount > 0),
    PRIMARY KEY (tenant_id, company_id, draft_id, line_no),
    FOREIGN KEY (tenant_id, company_id, draft_id) REFERENCES gl_manual_drafts(tenant_id, company_id, id),
    FOREIGN KEY (tenant_id, company_id, account_id) REFERENCES gl_accounts(tenant_id, company_id, id)
);

CREATE INDEX IF NOT EXISTS ix_gl_manual_drafts_company_created
    ON gl_manual_drafts (tenant_id, company_id, created_at DESC, id);

GRANT SELECT, INSERT ON gl_manual_drafts, gl_manual_draft_lines TO posg_app;
GRANT UPDATE (status, submitted_by, submitted_at, approved_by, approved_at) ON gl_manual_drafts TO posg_app;

COMMIT;
