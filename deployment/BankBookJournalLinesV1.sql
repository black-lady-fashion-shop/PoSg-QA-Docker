BEGIN;

ALTER TABLE bank_book_entries ADD COLUMN IF NOT EXISTS journal_id uuid;
ALTER TABLE bank_book_entries ADD COLUMN IF NOT EXISTS journal_line_no integer;

UPDATE bank_book_entries e
SET journal_id = t.journal_id, journal_line_no = CASE WHEN e.amount > 0 THEN 1 ELSE 2 END
FROM bank_book_transfers t
WHERE (t.tenant_id, t.company_id, t.id) = (e.tenant_id, e.company_id, e.transfer_id)
  AND (e.journal_id IS NULL OR e.journal_line_no IS NULL);

ALTER TABLE bank_book_entries ALTER COLUMN journal_id SET NOT NULL;
ALTER TABLE bank_book_entries ALTER COLUMN journal_line_no SET NOT NULL;

DO $bank_book$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid = 'bank_book_entries'::regclass
                   AND conname = 'pk_bank_book_entries_journal_line') THEN
        ALTER TABLE bank_book_entries DROP CONSTRAINT bank_book_entries_pkey;
        ALTER TABLE bank_book_entries ADD CONSTRAINT pk_bank_book_entries_journal_line
            PRIMARY KEY (tenant_id, company_id, journal_id, journal_line_no);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid = 'bank_book_entries'::regclass
                   AND conname = 'fk_bank_book_entries_gl_line') THEN
        ALTER TABLE bank_book_entries ADD CONSTRAINT fk_bank_book_entries_gl_line
            FOREIGN KEY (tenant_id, company_id, journal_id, journal_line_no)
            REFERENCES gl_journal_lines(tenant_id, company_id, journal_id, line_no);
    END IF;
END $bank_book$;

ALTER TABLE bank_book_entries ALTER COLUMN transfer_id DROP NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_bank_book_entries_transfer_account
    ON bank_book_entries (tenant_id, company_id, transfer_id, bank_account_id)
    WHERE transfer_id IS NOT NULL;

-- Preserve the original transfer writer during an additive deployment or app rollback.
CREATE OR REPLACE FUNCTION fill_legacy_bank_book_journal_line() RETURNS trigger
LANGUAGE plpgsql AS $bank_book$
BEGIN
    IF NEW.transfer_id IS NOT NULL AND NEW.journal_id IS NULL AND NEW.journal_line_no IS NULL THEN
        SELECT t.journal_id INTO NEW.journal_id FROM bank_book_transfers t
        WHERE (t.tenant_id, t.company_id, t.id) = (NEW.tenant_id, NEW.company_id, NEW.transfer_id);
        NEW.journal_line_no := CASE WHEN NEW.amount > 0 THEN 1 ELSE 2 END;
    END IF;
    RETURN NEW;
END $bank_book$;

DROP TRIGGER IF EXISTS trg_fill_legacy_bank_book_journal_line ON bank_book_entries;
CREATE TRIGGER trg_fill_legacy_bank_book_journal_line
    BEFORE INSERT ON bank_book_entries
    FOR EACH ROW EXECUTE FUNCTION fill_legacy_bank_book_journal_line();

COMMIT;
