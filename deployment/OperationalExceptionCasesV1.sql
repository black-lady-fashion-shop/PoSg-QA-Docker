CREATE UNIQUE INDEX IF NOT EXISTS uq_exception_cases_operational_allocation
    ON exception_cases (tenant_id, company_id, case_type, related_entity_type, related_entity_id)
    WHERE case_type = 'OperationalAllocationShortage' AND related_entity_type = 'SalesOrderLine';

CREATE UNIQUE INDEX IF NOT EXISTS uq_exception_cases_operational_overdue_invoice
    ON exception_cases (tenant_id, company_id, case_type, related_entity_type, related_entity_id)
    WHERE case_type = 'OperationalOverdueInvoice' AND related_entity_type = 'SalesInvoice';

CREATE UNIQUE INDEX IF NOT EXISTS uq_exception_cases_operational_unmatched_settlement
    ON exception_cases (tenant_id, company_id, case_type, related_entity_type, related_entity_id)
    WHERE case_type = 'OperationalUnmatchedSettlement' AND related_entity_type = 'PaymentSettlementLine';

CREATE UNIQUE INDEX IF NOT EXISTS uq_exception_cases_operational_unmatched_bank
    ON exception_cases (tenant_id, company_id, case_type, related_entity_type, related_entity_id)
    WHERE case_type = 'OperationalUnmatchedBank' AND related_entity_type = 'BankStatementLine';