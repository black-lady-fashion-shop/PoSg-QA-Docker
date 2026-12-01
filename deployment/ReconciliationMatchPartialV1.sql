BEGIN;
ALTER TABLE bank_statement_lines DROP CONSTRAINT IF EXISTS ck_bank_statement_lines_status;
ALTER TABLE bank_statement_lines ADD CONSTRAINT ck_bank_statement_lines_status
    CHECK (match_status IN ('Unmatched', 'Suggested', 'PartialMatched', 'Matched', 'Ignored'));
ALTER TABLE payment_settlement_lines DROP CONSTRAINT IF EXISTS ck_payment_settlement_lines_status;
ALTER TABLE payment_settlement_lines ADD CONSTRAINT ck_payment_settlement_lines_status
    CHECK (match_status IN ('Unmatched', 'Suggested', 'PartialMatched', 'Matched', 'Ignored'));
ALTER TABLE reconciliation_match_groups DROP CONSTRAINT IF EXISTS uq_reconciliation_match_groups_bank_line;
ALTER TABLE reconciliation_match_group_items DROP CONSTRAINT IF EXISTS uq_reconciliation_match_group_items_settlement;
ALTER TABLE reconciliation_match_groups ADD COLUMN IF NOT EXISTS match_mode character varying(20) NOT NULL DEFAULT 'Grouped';
ALTER TABLE reconciliation_match_groups ADD COLUMN IF NOT EXISTS applied_rule_id uuid NULL;
ALTER TABLE reconciliation_match_groups DROP CONSTRAINT IF EXISTS ck_reconciliation_match_groups_mode;
ALTER TABLE reconciliation_match_groups ADD CONSTRAINT ck_reconciliation_match_groups_mode
    CHECK (match_mode IN ('Grouped', 'Split', 'SettlementSplit'));
COMMIT;