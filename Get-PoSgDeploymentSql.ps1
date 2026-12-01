# Script order is mirrored in src/PoSg.Web/Infrastructure/PoSgDeploymentSql.cs (SchemaInstall tool).
function Get-PoSgDeploymentSql([string]$DeploymentPath) {
    if (-not (Test-Path -LiteralPath $DeploymentPath)) {
        throw "Deployment path not found: $DeploymentPath"
    }

  # Ordered patches: prerequisites first, then remaining scripts alphabetically (each file once).
    $orderedNames = @(
        'DatabaseRoleBootstrapV1.sql'
        'ShippingReferenceV1.sql'
        'ShipmentCarrierForeignKeysV1.sql'
        'ConnectorRegistryV1.sql'
        'ConnectorCredentialV1.sql'
        'ConnectorWebhookInboxV1.sql'
        'PaymentGatewayV1.sql'
        'PaymentSettlementLineV1.sql'
        'PaymentSettlementSuggestionV1.sql'
        'BankAccountV1.sql'
        'BankStatementLineV1.sql'
        'BankStatementSuggestionV1.sql'
        'ReconciliationMatchGroupV1.sql'
        'ReconciliationMatchPartialV1.sql'
        'ReconciliationToleranceV1.sql'
        'OutboundWebhookV1.sql'
        'ApiClientV1.sql'
        'ApiClientV2.sql'
        'ShopifyStoreV1.sql'
        'WooCommerceStoreV1.sql'
        'ChannelPriceSyncV1.sql'
        'ChannelProviderPriceV1.sql'
        'ChannelCommerceEventsV1.sql'
        'ChannelInventoryExportV1.sql'
        'ChannelProviderInventoryObservationV1.sql'
        'ChannelShipmentExportV1.sql'
        'QboConnectionV1.sql'
        'QboPostingQueueV1.sql'
        'QboPostingErrorV1.sql'
        'QboAccountMappingV1.sql'
        'XeroConnectionV1.sql'
        'XeroPostingQueueV1.sql'
        'XeroPostingErrorV1.sql'
        'XeroAccountMappingV1.sql'
        'AccountingEntityMappingV1.sql'
        'ReconciliationLineExceptionV1.sql'
        'ExceptionCasesV1.sql'
        'ExceptionCasesDueDateRevisionV1.sql'
        'OperationalExceptionCasesV1.sql'
        'InAppNotificationsV1.sql'
        'PracticeInstallationV1.sql'
        'CompanyAccessReviewV1.sql'
        'CompanyCommunicationProfileV1.sql'
        'CompanyUiBrandingV1.sql'
        'CommercialTermsV1.sql'
        'CompanyOperatingProfileV1.sql'
        'PricingCommercialV1.sql'
        'PartyMasterV1.sql'
        'PartyAddressesV1.sql'
        'ProductMasterM3M4V1.sql'
        'ProductUomConversionsV1.sql'
        'ProductCatalogImageV1.sql'
        'ProductVariantsV1.sql'
        'CompanyDefaultTaxV1.sql'
        'SalesOrderAddressesV1.sql'
        'SalesDocumentAddressesV1.sql'
        'PurchaseDocumentAddressesV1.sql'
        'InventoryCloseTablesV1.sql'
        'GeneralLedgerV1.sql'
        'GeneralLedgerManualDraftV1.sql'
        'GeneralLedgerManualPostingV1.sql'
        'GeneralLedgerPeriodCloseV1.sql'
        'GeneralLedgerOpeningV1.sql'
        'BankBookV1.sql'
        'BankBookJournalLinesV1.sql'
        'TaxAccountingV1.sql'
        'HrWorkforceV1.sql'
    )

    $files = @()
    $seen = @{}
    foreach ($name in $orderedNames) {
        $path = Join-Path $DeploymentPath $name
        if (Test-Path -LiteralPath $path) {
            $files += Get-Item -LiteralPath $path
            $seen[$name] = $true
        }
    }

    Get-ChildItem -LiteralPath $DeploymentPath -Filter '*.sql' -File |
        Where-Object { -not $seen.ContainsKey($_.Name) } |
        Sort-Object Name |
        ForEach-Object { $files += $_ }

    if ($files.Count -eq 0) {
        throw "No deployment SQL files in $DeploymentPath"
    }

    return $files
}
