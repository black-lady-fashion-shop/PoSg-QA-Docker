BEGIN;

CREATE UNIQUE INDEX IF NOT EXISTS uq_bank_accounts_scope_id ON bank_accounts (tenant_id, company_id, id);

CREATE TABLE IF NOT EXISTS bank_book_accounts (
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    bank_account_id uuid NOT NULL,
    gl_account_id uuid NOT NULL,
    currency_id uuid NOT NULL REFERENCES currencies(id),
    PRIMARY KEY (tenant_id, company_id, bank_account_id),
    UNIQUE (tenant_id, company_id, gl_account_id),
    FOREIGN KEY (tenant_id, company_id, bank_account_id) REFERENCES bank_accounts(tenant_id, company_id, id),
    FOREIGN KEY (tenant_id, company_id, gl_account_id) REFERENCES gl_accounts(tenant_id, company_id, id)
);

CREATE TABLE IF NOT EXISTS bank_book_transfers (
    id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    source_bank_account_id uuid NOT NULL,
    destination_bank_account_id uuid NOT NULL,
    posting_date date NOT NULL,
    currency_id uuid NOT NULL REFERENCES currencies(id),
    amount numeric(19,4) NOT NULL CHECK (amount > 0),
    reference varchar(160) NOT NULL CHECK (btrim(reference) <> ''),
    journal_id uuid NOT NULL UNIQUE,
    posted_by uuid NOT NULL,
    UNIQUE (tenant_id, company_id, id),
    UNIQUE (tenant_id, company_id, source_bank_account_id, reference),
    CHECK (source_bank_account_id <> destination_bank_account_id),
    FOREIGN KEY (tenant_id, company_id, source_bank_account_id) REFERENCES bank_book_accounts(tenant_id, company_id, bank_account_id),
    FOREIGN KEY (tenant_id, company_id, destination_bank_account_id) REFERENCES bank_book_accounts(tenant_id, company_id, bank_account_id),
    FOREIGN KEY (tenant_id, company_id, journal_id) REFERENCES gl_journals(tenant_id, company_id, id)
);

CREATE TABLE IF NOT EXISTS bank_book_entries (
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    transfer_id uuid NOT NULL,
    bank_account_id uuid NOT NULL,
    amount numeric(19,4) NOT NULL CHECK (amount <> 0),
    PRIMARY KEY (tenant_id, company_id, transfer_id, bank_account_id),
    FOREIGN KEY (tenant_id, company_id, transfer_id) REFERENCES bank_book_transfers(tenant_id, company_id, id),
    FOREIGN KEY (tenant_id, company_id, bank_account_id) REFERENCES bank_book_accounts(tenant_id, company_id, bank_account_id)
);

CREATE INDEX IF NOT EXISTS ix_bank_book_entries_account
    ON bank_book_entries (tenant_id, company_id, bank_account_id);
CREATE INDEX IF NOT EXISTS ix_bank_book_transfers_company_date
    ON bank_book_transfers (tenant_id, company_id, posting_date DESC, id);

GRANT SELECT, INSERT ON bank_book_accounts, bank_book_transfers, bank_book_entries TO posg_app;

COMMIT;
