SELECT *
FROM vw_acn_asset_critici
WHERE organization_id = (
    SELECT organization_id
    FROM organization
    WHERE legal_name = 'Centro Diagnostico Gemini - scenario didattico'
)
ORDER BY criticita DESC, asset_code;

SELECT *
FROM vw_acn_servizi
WHERE organization_id = (
    SELECT organization_id
    FROM organization
    WHERE legal_name = 'Centro Diagnostico Gemini - scenario didattico'
)
ORDER BY criticita DESC, service_code;

SELECT *
FROM vw_acn_fornitori
WHERE organization_id = (
    SELECT organization_id
    FROM organization
    WHERE legal_name = 'Centro Diagnostico Gemini - scenario didattico'
)
ORDER BY service_code, dipendenza_critica DESC, fornitore;

SELECT *
FROM vw_acn_punti_contatto
WHERE organization_id = (
    SELECT organization_id
    FROM organization
    WHERE legal_name = 'Centro Diagnostico Gemini - scenario didattico'
)
ORDER BY punto_contatto_nis DESC, contact_code;

SELECT *
FROM vw_acn_profile_export
WHERE organization_id = (
    SELECT organization_id
    FROM organization
    WHERE legal_name = 'Centro Diagnostico Gemini - scenario didattico'
)
ORDER BY codice_servizio, codice_asset;

SELECT
    a.asset_code,
    a.name AS asset,
    d.asset_code AS dipende_da,
    d.name AS asset_dipendenza,
    ad.dependency_type
FROM asset_dependency ad
JOIN asset a ON a.asset_id = ad.asset_id
JOIN asset d ON d.asset_id = ad.depends_on_asset_id
JOIN organization o ON o.organization_id = a.organization_id
WHERE o.legal_name = 'Centro Diagnostico Gemini - scenario didattico'
ORDER BY a.asset_code, d.asset_code;
