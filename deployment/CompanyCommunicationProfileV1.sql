BEGIN;
CREATE TABLE IF NOT EXISTS company_communication_profiles (
    company_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    outbound_from_email character varying(255) NULL,
    outbound_reply_to_email character varying(255) NULL,
    outbound_from_display_name character varying(150) NULL,
    send_operational_emails boolean NOT NULL DEFAULT false,
    logo_file_name character varying(120) NULL,
    logo_content_type character varying(80) NULL,
    logo_updated_at timestamp with time zone NULL,
    updated_at timestamp with time zone NULL,
    updated_by uuid NULL,
    CONSTRAINT pk_company_communication_profiles PRIMARY KEY (company_id)
);
COMMIT;
