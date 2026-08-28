BEGIN;

CREATE OR REPLACE VIEW vw_acn_asset_critici AS
SELECT
    o.organization_id,
    o.legal_name AS azienda,
    a.asset_code,
    a.name AS asset,
    t.name AS tipo_asset,
    a.criticality AS criticita,
    a.contains_personal_data AS contiene_dati_personali,
    a.lifecycle_status AS stato,
    a.location AS ubicazione,
    a.updated_at
FROM organization o
JOIN asset a ON a.organization_id = o.organization_id
JOIN asset_type t ON t.asset_type_id = a.asset_type_id
WHERE o.active = TRUE
  AND a.lifecycle_status <> 'DISMESSO'
  AND a.criticality >= 4;

CREATE OR REPLACE VIEW vw_acn_servizi AS
SELECT
    o.organization_id,
    o.legal_name AS azienda,
    s.service_code,
    s.name AS servizio,
    s.criticality AS criticita,
    s.availability_target AS disponibilita_target,
    s.updated_at
FROM organization o
JOIN service s ON s.organization_id = o.organization_id
WHERE o.active = TRUE
  AND s.active = TRUE;

CREATE OR REPLACE VIEW vw_acn_fornitori AS
SELECT
    o.organization_id,
    o.legal_name AS azienda,
    s.service_code,
    s.name AS servizio,
    p.supplier_code,
    p.name AS fornitore,
    ss.dependency_type AS tipo_dipendenza,
    ss.is_critical AS dipendenza_critica,
    p.risk_level AS livello_rischio_fornitore,
    ss.contract_reference AS riferimento_contratto
FROM organization o
JOIN service s ON s.organization_id = o.organization_id
JOIN service_supplier ss ON ss.service_id = s.service_id
JOIN supplier p ON p.supplier_id = ss.supplier_id
WHERE o.active = TRUE
  AND s.active = TRUE
  AND p.active = TRUE;

CREATE OR REPLACE VIEW vw_acn_punti_contatto AS
SELECT
    o.organization_id,
    o.legal_name AS azienda,
    c.contact_code,
    c.display_name AS nominativo,
    c.role_title AS ruolo,
    c.email,
    c.phone,
    c.is_nis_contact AS punto_contatto_nis
FROM organization o
JOIN contact c ON c.organization_id = o.organization_id
WHERE o.active = TRUE
  AND c.active = TRUE;

CREATE OR REPLACE VIEW vw_acn_profile_export AS
SELECT
    o.organization_id,
    o.legal_name AS azienda,
    o.sector_code AS codice_settore,
    o.sector_name AS settore,
    o.nis_classification AS classificazione_nis,
    s.service_code AS codice_servizio,
    s.name AS servizio,
    s.criticality AS criticita_servizio,
    a.asset_code AS codice_asset,
    a.name AS asset,
    t.name AS tipo_asset,
    a.criticality AS criticita_asset,
    a.contains_personal_data AS contiene_dati_personali,
    COALESCE(sp.fornitori, '') AS dipendenze_terze_parti,
    COALESCE(pc.contatti, '') AS punti_contatto,
    GREATEST(o.updated_at, s.updated_at, a.updated_at) AS ultimo_aggiornamento
FROM organization o
JOIN service s ON s.organization_id = o.organization_id AND s.active = TRUE
LEFT JOIN service_asset sa ON sa.service_id = s.service_id
LEFT JOIN asset a ON a.asset_id = sa.asset_id AND a.lifecycle_status <> 'DISMESSO'
LEFT JOIN asset_type t ON t.asset_type_id = a.asset_type_id
LEFT JOIN LATERAL (
    SELECT STRING_AGG(
        p.name || ' [' || ss.dependency_type || CASE WHEN ss.is_critical THEN ', critica' ELSE '' END || ']',
        '; ' ORDER BY p.name, ss.dependency_type
    ) AS fornitori
    FROM service_supplier ss
    JOIN supplier p ON p.supplier_id = ss.supplier_id
    WHERE ss.service_id = s.service_id
      AND p.active = TRUE
) sp ON TRUE
LEFT JOIN LATERAL (
    SELECT STRING_AGG(
        c.display_name || ' - ' || sr.responsibility_role || ' - ' || COALESCE(c.email, c.phone, ''),
        '; ' ORDER BY c.contact_code, sr.responsibility_role
    ) AS contatti
    FROM service_responsibility sr
    JOIN contact c ON c.contact_id = sr.contact_id
    WHERE sr.service_id = s.service_id
      AND c.active = TRUE
) pc ON TRUE
WHERE o.active = TRUE;

COMMIT;
