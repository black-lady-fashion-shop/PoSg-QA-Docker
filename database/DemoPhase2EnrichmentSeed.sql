-- Environment A demo enrichment (charter demo waiver 2026-11-13). Advisory tax label + catalogue metadata only.
BEGIN;
DO $$
DECLARE
    v_user uuid;
    v_tenant uuid;
    v_company uuid;
    v_product uuid;
    v_tax uuid;
    v_image_name text := 'demo-phase2-catalog.png';
    v_order uuid;
    v_party uuid;
    v_bill uuid := 'a2222222-2222-4222-8222-222222220001';
    v_ship uuid := 'a2222222-2222-4222-8222-222222220002';
BEGIN
    SELECT u.id, u.tenant_id INTO v_user, v_tenant
    FROM identity_users u
    WHERE lower(u.email) IN (lower('docker-demo@PoSg.local'), lower('qa-tierb@PoSg.local'))
    ORDER BY CASE WHEN lower(u.email) = lower('qa-tierb@PoSg.local') THEN 0 ELSE 1 END
    LIMIT 1;
    IF v_user IS NULL THEN
        RAISE NOTICE 'docker-demo user missing; skipping Phase 2 demo seed.';
        RETURN;
    END IF;

  SELECT p.id, p.company_id INTO v_product, v_company
    FROM sales_order_lines sol
    INNER JOIN sales_orders so ON so.id = sol.sales_order_id AND so.tenant_id = sol.tenant_id
    INNER JOIN products p ON p.id = sol.product_id AND p.tenant_id = sol.tenant_id
    WHERE so.document_number = 'SO-20261018-0003'
    ORDER BY sol.line_number
    LIMIT 1;

    IF v_product IS NULL THEN
        SELECT p.id, p.company_id INTO v_product, v_company
        FROM products p
        WHERE p.tenant_id = v_tenant AND NOT p.is_deleted AND p.status = 'Active'
        ORDER BY p.sku
        LIMIT 1;
    END IF;

    IF v_product IS NULL THEN
        RAISE NOTICE 'No product for demo enrichment.';
        RETURN;
    END IF;

    UPDATE products
    SET barcode = 'DEMO-EAN-PHASE2-001'
    WHERE id = v_product AND tenant_id = v_tenant
      AND (barcode IS NULL OR btrim(barcode) = '');

    SELECT tc.id INTO v_tax
    FROM tax_codes tc
    WHERE tc.tenant_id = v_tenant AND tc.company_id = v_company AND tc.tax_code = 'DEMO-ZERO'
    LIMIT 1;
    IF v_tax IS NULL THEN
        v_tax := 'a1111111-1111-4111-8111-111111110001';
        INSERT INTO tax_codes (id, tenant_id, company_id, tax_code, tax_name, rate, tax_type, status, created_at, created_by, is_deleted)
        VALUES (v_tax, v_tenant, v_company, 'DEMO-ZERO', 'Demo advisory (NH pilot waiver)', 0, 'Standard', 'Active', now(), v_user, false);
    END IF;
    UPDATE products SET tax_code_id = v_tax WHERE id = v_product AND tenant_id = v_tenant;

    INSERT INTO product_catalog_images (product_id, tenant_id, image_file_name, image_content_type, updated_at, updated_by)
    VALUES (v_product, v_tenant, v_image_name, 'image/png', now(), v_user)
    ON CONFLICT (product_id) DO UPDATE
        SET image_file_name = EXCLUDED.image_file_name,
            image_content_type = EXCLUDED.image_content_type,
            updated_at = now(),
            updated_by = EXCLUDED.updated_by;

    INSERT INTO user_company_access (id, tenant_id, user_id, company_id, created_at, created_by)
    SELECT gen_random_uuid(), c.tenant_id, v_user, c.id, now(), v_user
    FROM companies c
    WHERE c.tenant_id = v_tenant AND NOT c.is_deleted
      AND NOT EXISTS (
          SELECT 1 FROM user_company_access g
          WHERE g.tenant_id = c.tenant_id AND g.user_id = v_user AND g.company_id = c.id);

    INSERT INTO user_branch_access (id, tenant_id, user_id, branch_id, created_at, created_by)
    SELECT gen_random_uuid(), b.tenant_id, v_user, b.id, now(), v_user
    FROM branches b
    WHERE b.tenant_id = v_tenant
      AND NOT EXISTS (
          SELECT 1 FROM user_branch_access g
          WHERE g.tenant_id = b.tenant_id AND g.user_id = v_user AND g.branch_id = b.id);

    INSERT INTO user_warehouse_access (id, tenant_id, user_id, warehouse_id, created_at, created_by)
    SELECT gen_random_uuid(), w.tenant_id, v_user, w.id, now(), v_user
    FROM warehouses w
    WHERE w.tenant_id = v_tenant
      AND NOT EXISTS (
          SELECT 1 FROM user_warehouse_access g
          WHERE g.tenant_id = w.tenant_id AND g.user_id = v_user AND g.warehouse_id = w.id);

    SELECT so.id, c.party_id INTO v_order, v_party
    FROM sales_orders so
    INNER JOIN customers c ON c.id = so.customer_id AND c.tenant_id = so.tenant_id
    WHERE so.tenant_id = v_tenant AND so.document_number = 'SO-20261018-0003'
    LIMIT 1;
    IF v_party IS NOT NULL THEN
        INSERT INTO party_addresses (id, tenant_id, party_id, address_type, address_line1, city, state_region, postal_code, country_code, is_primary, created_at, created_by, is_deleted)
        VALUES (v_bill, v_tenant, v_party, 'Billing', '42 Demo Mill Road', 'Concord', 'NH', '03301', 'US', true, now(), v_user, false)
        ON CONFLICT (id) DO NOTHING;
        INSERT INTO party_addresses (id, tenant_id, party_id, address_type, address_line1, city, state_region, postal_code, country_code, is_primary, created_at, created_by, is_deleted)
        VALUES (v_ship, v_tenant, v_party, 'Shipping', '42 Demo Mill Road', 'Manchester', 'NH', '03101', 'US', true, now(), v_user, false)
        ON CONFLICT (id) DO NOTHING;
        IF v_order IS NOT NULL THEN
            UPDATE sales_orders
            SET billing_address_id = v_bill, shipping_address_id = v_ship
            WHERE id = v_order AND tenant_id = v_tenant;
        END IF;
    END IF;
END $$;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO posg_app;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA public TO posg_app;
COMMIT;
