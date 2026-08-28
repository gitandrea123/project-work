DO $$
DECLARE
    v_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM organization;
    IF v_count <> 1 THEN
        RAISE EXCEPTION 'Test organization fallito: atteso 1, trovato %', v_count;
    END IF;

    SELECT COUNT(*) INTO v_count FROM asset;
    IF v_count <> 12 THEN
        RAISE EXCEPTION 'Test asset fallito: atteso 12, trovato %', v_count;
    END IF;

    SELECT COUNT(*) INTO v_count FROM service;
    IF v_count <> 5 THEN
        RAISE EXCEPTION 'Test service fallito: atteso 5, trovato %', v_count;
    END IF;

    SELECT COUNT(*) INTO v_count FROM supplier;
    IF v_count <> 4 THEN
        RAISE EXCEPTION 'Test supplier fallito: atteso 4, trovato %', v_count;
    END IF;

    SELECT COUNT(*) INTO v_count FROM contact;
    IF v_count <> 5 THEN
        RAISE EXCEPTION 'Test contact fallito: atteso 5, trovato %', v_count;
    END IF;

    SELECT COUNT(*) INTO v_count FROM service_asset;
    IF v_count <> 19 THEN
        RAISE EXCEPTION 'Test service_asset fallito: atteso 19, trovato %', v_count;
    END IF;

    SELECT COUNT(*) INTO v_count FROM asset_dependency;
    IF v_count <> 11 THEN
        RAISE EXCEPTION 'Test asset_dependency fallito: atteso 11, trovato %', v_count;
    END IF;

    SELECT COUNT(*) INTO v_count FROM service_supplier;
    IF v_count <> 7 THEN
        RAISE EXCEPTION 'Test service_supplier fallito: atteso 7, trovato %', v_count;
    END IF;

    SELECT COUNT(*) INTO v_count FROM asset_responsibility;
    IF v_count <> 15 THEN
        RAISE EXCEPTION 'Test asset_responsibility fallito: atteso 15, trovato %', v_count;
    END IF;

    SELECT COUNT(*) INTO v_count FROM service_responsibility;
    IF v_count <> 17 THEN
        RAISE EXCEPTION 'Test service_responsibility fallito: atteso 17, trovato %', v_count;
    END IF;

    SELECT COUNT(*) INTO v_count FROM vw_acn_asset_critici;
    IF v_count <> 11 THEN
        RAISE EXCEPTION 'Test view asset critici fallito: atteso 11, trovato %', v_count;
    END IF;

    SELECT COUNT(*) INTO v_count FROM vw_acn_profile_export;
    IF v_count <> 19 THEN
        RAISE EXCEPTION 'Test export ACN fallito: atteso 19, trovato %', v_count;
    END IF;
END;
$$;

BEGIN;

DO $$
DECLARE
    v_asset_id BIGINT;
    v_before INTEGER;
    v_after INTEGER;
    v_audit_before INTEGER;
    v_audit_after INTEGER;
BEGIN
    SELECT asset_id, version
    INTO v_asset_id, v_before
    FROM asset
    WHERE asset_code = 'A-001';

    SELECT COUNT(*) INTO v_audit_before
    FROM audit_log
    WHERE table_name = 'asset' AND operation = 'U';

    UPDATE asset
    SET description = description || ' - test versioning'
    WHERE asset_id = v_asset_id;

    SELECT version INTO v_after
    FROM asset
    WHERE asset_id = v_asset_id;

    SELECT COUNT(*) INTO v_audit_after
    FROM audit_log
    WHERE table_name = 'asset' AND operation = 'U';

    IF v_after <> v_before + 1 THEN
        RAISE EXCEPTION 'Test versioning fallito';
    END IF;

    IF v_audit_after <> v_audit_before + 1 THEN
        RAISE EXCEPTION 'Test audit fallito';
    END IF;
END;
$$;

ROLLBACK;
