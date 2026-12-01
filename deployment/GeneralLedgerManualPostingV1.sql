BEGIN;

CREATE TABLE IF NOT EXISTS gl_manual_postings (
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    draft_id uuid PRIMARY KEY,
    journal_id uuid NOT NULL UNIQUE,
    UNIQUE (tenant_id, company_id, journal_id),
    FOREIGN KEY (tenant_id, company_id, draft_id) REFERENCES gl_manual_drafts(tenant_id, company_id, id),
    FOREIGN KEY (tenant_id, company_id, journal_id) REFERENCES gl_journals(tenant_id, company_id, id)
);

CREATE TABLE IF NOT EXISTS gl_manual_reversals (
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    original_journal_id uuid PRIMARY KEY,
    reversal_journal_id uuid NOT NULL UNIQUE,
    reason varchar(500) NOT NULL CHECK (btrim(reason) <> ''),
    CHECK (original_journal_id <> reversal_journal_id),
    FOREIGN KEY (tenant_id, company_id, original_journal_id) REFERENCES gl_manual_postings(tenant_id, company_id, journal_id),
    FOREIGN KEY (tenant_id, company_id, reversal_journal_id) REFERENCES gl_journals(tenant_id, company_id, id)
);

GRANT SELECT, INSERT ON gl_manual_postings, gl_manual_reversals TO posg_app;

COMMIT;
