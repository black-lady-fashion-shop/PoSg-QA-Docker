BEGIN;
DO $patch$
BEGIN
  IF to_regclass('public.exception_cases') IS NOT NULL THEN
    CREATE UNIQUE INDEX IF NOT EXISTS uq_exception_cases_reconciliation_line
        ON exception_cases (tenant_id, company_id, case_type, related_entity_type, related_entity_id)
        WHERE related_entity_type IN ('PaymentSettlementLine', 'BankStatementLine')
          AND case_type IN ('PaymentSettlementLine', 'BankStatementLine');
  END IF;
END $patch$;
COMMIT;
