BEGIN;

CREATE OR REPLACE FUNCTION set_version_fields()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.version := OLD.version + 1;
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION write_audit_log()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_log(table_name, operation, record_data, previous_data)
        VALUES (TG_TABLE_NAME, 'I', to_jsonb(NEW), NULL);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_log(table_name, operation, record_data, previous_data)
        VALUES (TG_TABLE_NAME, 'U', to_jsonb(NEW), to_jsonb(OLD));
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_log(table_name, operation, record_data, previous_data)
        VALUES (TG_TABLE_NAME, 'D', to_jsonb(OLD), NULL);
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_organization_version
BEFORE UPDATE ON organization
FOR EACH ROW EXECUTE FUNCTION set_version_fields();

CREATE TRIGGER trg_asset_version
BEFORE UPDATE ON asset
FOR EACH ROW EXECUTE FUNCTION set_version_fields();

CREATE TRIGGER trg_service_version
BEFORE UPDATE ON service
FOR EACH ROW EXECUTE FUNCTION set_version_fields();

CREATE TRIGGER trg_supplier_version
BEFORE UPDATE ON supplier
FOR EACH ROW EXECUTE FUNCTION set_version_fields();

CREATE TRIGGER trg_contact_version
BEFORE UPDATE ON contact
FOR EACH ROW EXECUTE FUNCTION set_version_fields();

CREATE TRIGGER trg_organization_audit
AFTER INSERT OR UPDATE OR DELETE ON organization
FOR EACH ROW EXECUTE FUNCTION write_audit_log();

CREATE TRIGGER trg_asset_audit
AFTER INSERT OR UPDATE OR DELETE ON asset
FOR EACH ROW EXECUTE FUNCTION write_audit_log();

CREATE TRIGGER trg_service_audit
AFTER INSERT OR UPDATE OR DELETE ON service
FOR EACH ROW EXECUTE FUNCTION write_audit_log();

CREATE TRIGGER trg_supplier_audit
AFTER INSERT OR UPDATE OR DELETE ON supplier
FOR EACH ROW EXECUTE FUNCTION write_audit_log();

CREATE TRIGGER trg_contact_audit
AFTER INSERT OR UPDATE OR DELETE ON contact
FOR EACH ROW EXECUTE FUNCTION write_audit_log();

CREATE TRIGGER trg_service_asset_audit
AFTER INSERT OR UPDATE OR DELETE ON service_asset
FOR EACH ROW EXECUTE FUNCTION write_audit_log();

CREATE TRIGGER trg_asset_dependency_audit
AFTER INSERT OR UPDATE OR DELETE ON asset_dependency
FOR EACH ROW EXECUTE FUNCTION write_audit_log();

CREATE TRIGGER trg_service_supplier_audit
AFTER INSERT OR UPDATE OR DELETE ON service_supplier
FOR EACH ROW EXECUTE FUNCTION write_audit_log();

CREATE TRIGGER trg_asset_responsibility_audit
AFTER INSERT OR UPDATE OR DELETE ON asset_responsibility
FOR EACH ROW EXECUTE FUNCTION write_audit_log();

CREATE TRIGGER trg_service_responsibility_audit
AFTER INSERT OR UPDATE OR DELETE ON service_responsibility
FOR EACH ROW EXECUTE FUNCTION write_audit_log();

COMMIT;
