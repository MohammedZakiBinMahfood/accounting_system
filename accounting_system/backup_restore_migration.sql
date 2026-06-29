-- backup_restore_migration.sql

-- 1. Create Backup JSON Function
CREATE OR REPLACE FUNCTION create_backup_json()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    result jsonb;
BEGIN
    SELECT jsonb_build_object(
        'schema_version', 1,
        'app_version', '1.0.0',
        'database_version', '1',
        'created_at', now(),
        'company_settings', (SELECT row_to_json(t) FROM company_settings t LIMIT 1),
        'customers', COALESCE((SELECT jsonb_agg(row_to_json(c)) FROM customers c), '[]'::jsonb),
        'transactions', COALESCE((SELECT jsonb_agg(row_to_json(tr)) FROM transactions tr), '[]'::jsonb)
    ) INTO result;

    -- Audit log
    INSERT INTO audit_logs (user_id, action, entity, description)
    VALUES (auth.uid(), 'BACKUP_CREATED', 'Backup', 'تم إنشاء نسخة احتياطية للبيانات');

    RETURN result;
END;
$$;

-- 2. Restore Backup JSON Function
CREATE OR REPLACE FUNCTION restore_backup_json(backup jsonb, replace_existing boolean)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    schema_version int;
BEGIN
    -- Validate
    schema_version := (backup->>'schema_version')::int;
    IF schema_version IS NULL THEN
        RAISE EXCEPTION 'Invalid backup file: schema_version is missing.';
    END IF;

    IF replace_existing THEN
        -- TRUNCATE or DELETE from bottom up (transactions -> customers -> company_settings)
        -- Delete
        DELETE FROM transactions;
        DELETE FROM customers;
        DELETE FROM company_settings;

        -- Insert from JSON
        IF backup->'company_settings' IS NOT NULL AND jsonb_typeof(backup->'company_settings') = 'object' THEN
            INSERT INTO company_settings SELECT * FROM jsonb_populate_record(NULL::company_settings, backup->'company_settings');
        END IF;

        IF backup->'customers' IS NOT NULL AND jsonb_typeof(backup->'customers') = 'array' THEN
            INSERT INTO customers SELECT * FROM jsonb_populate_recordset(NULL::customers, backup->'customers');
        END IF;

        IF backup->'transactions' IS NOT NULL AND jsonb_typeof(backup->'transactions') = 'array' THEN
            INSERT INTO transactions SELECT * FROM jsonb_populate_recordset(NULL::transactions, backup->'transactions');
        END IF;

    ELSE
        -- Merge mode (Upsert)
        
        -- company_settings
        IF backup->'company_settings' IS NOT NULL AND jsonb_typeof(backup->'company_settings') = 'object' THEN
            INSERT INTO company_settings SELECT * FROM jsonb_populate_record(NULL::company_settings, backup->'company_settings')
            ON CONFLICT (id) DO UPDATE SET 
                company_name = EXCLUDED.company_name,
                trade_name = EXCLUDED.trade_name,
                tax_number = EXCLUDED.tax_number,
                commercial_registration = EXCLUDED.commercial_registration,
                phone = EXCLUDED.phone,
                mobile = EXCLUDED.mobile,
                email = EXCLUDED.email,
                website = EXCLUDED.website,
                address = EXCLUDED.address,
                city = EXCLUDED.city,
                country = EXCLUDED.country,
                postal_code = EXCLUDED.postal_code,
                logo_url = EXCLUDED.logo_url,
                currency_code = EXCLUDED.currency_code,
                currency_symbol = EXCLUDED.currency_symbol,
                decimal_places = EXCLUDED.decimal_places,
                date_format = EXCLUDED.date_format,
                time_zone = EXCLUDED.time_zone,
                language_code = EXCLUDED.language_code,
                fiscal_year_start = EXCLUDED.fiscal_year_start,
                maintenance_mode = EXCLUDED.maintenance_mode,
                allow_delete = EXCLUDED.allow_delete,
                print_header_text = EXCLUDED.print_header_text,
                print_footer_text = EXCLUDED.print_footer_text,
                print_terms_text = EXCLUDED.print_terms_text,
                print_header_image_url = EXCLUDED.print_header_image_url,
                print_footer_image_url = EXCLUDED.print_footer_image_url,
                created_at = EXCLUDED.created_at,
                updated_at = EXCLUDED.updated_at;
        END IF;
        
        -- Customers
        IF backup->'customers' IS NOT NULL AND jsonb_typeof(backup->'customers') = 'array' THEN
            INSERT INTO customers SELECT * FROM jsonb_populate_recordset(NULL::customers, backup->'customers')
            ON CONFLICT (id) DO UPDATE SET
                name = EXCLUDED.name,
                phone = EXCLUDED.phone,
                email = EXCLUDED.email,
                address = EXCLUDED.address,
                notes = EXCLUDED.notes,
                is_active = EXCLUDED.is_active,
                created_at = EXCLUDED.created_at,
                updated_at = EXCLUDED.updated_at;
        END IF;

        -- Transactions
        IF backup->'transactions' IS NOT NULL AND jsonb_typeof(backup->'transactions') = 'array' THEN
            INSERT INTO transactions SELECT * FROM jsonb_populate_recordset(NULL::transactions, backup->'transactions')
            ON CONFLICT (id) DO UPDATE SET
                customer_id = EXCLUDED.customer_id,
                currency_id = EXCLUDED.currency_id,
                transaction_date = EXCLUDED.transaction_date,
                details = EXCLUDED.details,
                price = EXCLUDED.price,
                quantity = EXCLUDED.quantity,
                total = EXCLUDED.total,
                created_at = EXCLUDED.created_at,
                updated_at = EXCLUDED.updated_at;
        END IF;
    END IF;

    -- Audit log
    INSERT INTO audit_logs (user_id, action, entity, description)
    VALUES (auth.uid(), 'BACKUP_RESTORED', 'Backup', 'تم استعادة نسخة احتياطية (' || CASE WHEN replace_existing THEN 'استبدال كامل' ELSE 'دمج البيانات' END || ')');

    RETURN true;
EXCEPTION
    WHEN OTHERS THEN
        INSERT INTO audit_logs (user_id, action, entity, description)
        VALUES (auth.uid(), 'BACKUP_FAILED', 'Backup', 'فشل استعادة النسخة الاحتياطية: ' || SQLERRM);
        RAISE;
END;
$$;
