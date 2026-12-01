-- Backfill columns on exception_cases created before ExceptionCasesV1 included due_date/revision.
BEGIN;
ALTER TABLE exception_cases ADD COLUMN IF NOT EXISTS due_date date NULL;
ALTER TABLE exception_cases ADD COLUMN IF NOT EXISTS revision integer NOT NULL DEFAULT 0;
COMMIT;