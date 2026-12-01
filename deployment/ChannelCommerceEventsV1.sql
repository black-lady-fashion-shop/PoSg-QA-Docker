CREATE TABLE IF NOT EXISTS channel_refunds (
    id uuid NOT NULL CONSTRAINT pk_channel_refunds PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL REFERENCES integration_channels(id),
    provider_system varchar(40) NOT NULL DEFAULT 'Shopify',
    external_refund_id varchar(120) NOT NULL,
    external_order_id varchar(120) NOT NULL,
    amount numeric(19,6) NOT NULL,
    currency_id uuid NOT NULL,
    match_status varchar(20) NOT NULL DEFAULT 'Unmatched',
    review_status varchar(20) NOT NULL DEFAULT 'PendingReview',
    payload_fingerprint varchar(128) NOT NULL DEFAULT '',
    conflict_reason varchar(500) NULL,
    sales_order_id uuid NULL,
    sales_invoice_id uuid NULL,
    matched_credit_note_id uuid NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    reviewed_at timestamptz NULL,
    reviewed_by uuid NULL,
    CONSTRAINT uq_channel_refunds_external UNIQUE (tenant_id, integration_channel_id, external_refund_id)
);

CREATE TABLE IF NOT EXISTS channel_refund_lines (
    id uuid NOT NULL CONSTRAINT pk_channel_refund_lines PRIMARY KEY,
    tenant_id uuid NOT NULL,
    refund_id uuid NOT NULL REFERENCES channel_refunds(id),
    external_line_id varchar(120) NOT NULL,
    external_sku varchar(120) NOT NULL DEFAULT '',
    quantity numeric(19,6) NOT NULL DEFAULT 0,
    amount numeric(19,6) NOT NULL DEFAULT 0,
    product_id uuid NULL,
    CONSTRAINT uq_channel_refund_line UNIQUE (refund_id, external_line_id)
);

CREATE TABLE IF NOT EXISTS channel_cancellations (
    id uuid NOT NULL CONSTRAINT pk_channel_cancellations PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL REFERENCES integration_channels(id),
    provider_system varchar(40) NOT NULL DEFAULT 'Shopify',
    external_cancellation_id varchar(120) NOT NULL,
    external_order_id varchar(120) NOT NULL,
    review_status varchar(20) NOT NULL DEFAULT 'PendingReview',
    payload_fingerprint varchar(128) NOT NULL DEFAULT '',
    conflict_reason varchar(500) NULL,
    sales_order_id uuid NULL,
  shipment_id uuid NULL,
    cancel_after_shipment boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_channel_cancellations_external UNIQUE (tenant_id, integration_channel_id, external_cancellation_id)
);

CREATE TABLE IF NOT EXISTS channel_returns (
    id uuid NOT NULL CONSTRAINT pk_channel_returns PRIMARY KEY,
    tenant_id uuid NOT NULL,
    company_id uuid NOT NULL,
    integration_channel_id uuid NOT NULL REFERENCES integration_channels(id),
    provider_system varchar(40) NOT NULL DEFAULT 'Shopify',
    external_return_id varchar(120) NOT NULL,
    external_order_id varchar(120) NOT NULL,
    amount numeric(19,6) NOT NULL DEFAULT 0,
    currency_id uuid NOT NULL,
    match_status varchar(20) NOT NULL DEFAULT 'Unmatched',
    review_status varchar(20) NOT NULL DEFAULT 'PendingReview',
    payload_fingerprint varchar(128) NOT NULL DEFAULT '',
    conflict_reason varchar(500) NULL,
    sales_order_id uuid NULL,
    sales_invoice_line_id uuid NULL,
    posted_return_id uuid NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    reviewed_at timestamptz NULL,
    reviewed_by uuid NULL,
    CONSTRAINT uq_channel_returns_external UNIQUE (tenant_id, integration_channel_id, external_return_id)
);

CREATE TABLE IF NOT EXISTS channel_return_lines (
    id uuid NOT NULL CONSTRAINT pk_channel_return_lines PRIMARY KEY,
    tenant_id uuid NOT NULL,
    return_id uuid NOT NULL REFERENCES channel_returns(id),
    external_line_id varchar(120) NOT NULL,
    external_sku varchar(120) NOT NULL DEFAULT '',
    quantity numeric(19,6) NOT NULL DEFAULT 0,
    amount numeric(19,6) NOT NULL DEFAULT 0,
    product_id uuid NULL,
    CONSTRAINT uq_channel_return_line UNIQUE (return_id, external_line_id)
);

ALTER TABLE channel_refunds OWNER TO posg_app;
ALTER TABLE channel_refund_lines OWNER TO posg_app;
ALTER TABLE channel_cancellations OWNER TO posg_app;
ALTER TABLE channel_returns OWNER TO posg_app;
ALTER TABLE channel_return_lines OWNER TO posg_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON channel_refunds, channel_refund_lines, channel_cancellations, channel_returns, channel_return_lines TO posg_app;