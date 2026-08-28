\set ON_ERROR_STOP on
\copy (SELECT * FROM vw_acn_profile_export ORDER BY azienda, codice_servizio, codice_asset) TO STDOUT WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')
