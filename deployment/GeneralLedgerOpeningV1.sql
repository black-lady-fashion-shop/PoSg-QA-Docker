BEGIN;

CREATE TABLE IF NOT EXISTS gl_opening_postings (
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    journal_id uuid NOT NULL UNIQUE,
    evidence_reference varchar(160) NOT NULL CHECK (btrim(evidence_reference) <> ''),
    input_hash varchar(64) NOT NULL,
    PRIMARY KEY (tenant_id, company_id),
    FOREIGN KEY (tenant_id, company_id, journal_id) REFERENCES gl_journals(tenant_id, company_id, id)
);

GRANT SELECT, INSERT ON gl_opening_postings TO posg_app;

COMMIT;
