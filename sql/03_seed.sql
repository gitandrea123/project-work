BEGIN;

INSERT INTO organization (
    legal_name, sector_code, sector_name, nis_classification, city, province, country_code
) VALUES (
    'Centro Diagnostico Gemini - scenario didattico',
    'ALLEGATO_I_5',
    'Sanita',
    'DA_VALUTARE',
    'Pozzuoli',
    'NA',
    'IT'
);

INSERT INTO asset_type (code, name) VALUES
('SERVER', 'Server'),
('DATABASE', 'Database'),
('STORAGE', 'Storage'),
('NETWORK', 'Rete'),
('SECURITY', 'Sicurezza'),
('WORKSTATION', 'Postazione di lavoro'),
('APPLICATION', 'Applicazione'),
('MEDICAL_DEVICE', 'Dispositivo diagnostico');

INSERT INTO asset (
    organization_id, asset_type_id, asset_code, name, description, criticality,
    contains_personal_data, lifecycle_status, location
)
SELECT o.organization_id, t.asset_type_id, x.asset_code, x.name, x.description,
       x.criticality, x.contains_personal_data, 'ATTIVO', x.location
FROM organization o
CROSS JOIN LATERAL (
    VALUES
    ('A-001', 'Server applicativo RIS', 'Server applicativo per il sistema informativo radiologico simulato', 5, TRUE, 'Sala server', 'SERVER'),
    ('A-002', 'Database clinico', 'Database simulato per dati anagrafici, esami e referti', 5, TRUE, 'Sala server', 'DATABASE'),
    ('A-003', 'Storage PACS', 'Archivio simulato per immagini diagnostiche', 5, TRUE, 'Sala server', 'STORAGE'),
    ('A-004', 'Firewall perimetrale', 'Sistema simulato di filtraggio del traffico di rete', 5, FALSE, 'Sala server', 'SECURITY'),
    ('A-005', 'Switch rete diagnostica', 'Switch simulato della rete interna diagnostica', 4, FALSE, 'Area tecnica', 'NETWORK'),
    ('A-006', 'Workstation radiologica', 'Postazione simulata per consultazione immagini e refertazione', 4, TRUE, 'Area diagnostica', 'WORKSTATION'),
    ('A-007', 'Workstation accettazione', 'Postazione simulata per prenotazioni e accettazione', 3, TRUE, 'Accettazione', 'WORKSTATION'),
    ('A-008', 'Applicazione prenotazioni', 'Applicazione simulata per agenda e accettazione', 4, TRUE, 'Sala server', 'APPLICATION'),
    ('A-009', 'Portale referti', 'Applicazione web simulata per consegna digitale dei referti', 5, TRUE, 'Sala server', 'APPLICATION'),
    ('A-010', 'Sistema di backup', 'Sistema simulato per copie di sicurezza dei dati critici', 5, TRUE, 'Sala server', 'STORAGE'),
    ('A-011', 'Sistema RM connesso', 'Dispositivo diagnostico simulato collegato alla rete aziendale', 5, TRUE, 'Area diagnostica', 'MEDICAL_DEVICE'),
    ('A-012', 'Sistema TC connesso', 'Dispositivo diagnostico simulato collegato alla rete aziendale', 5, TRUE, 'Area diagnostica', 'MEDICAL_DEVICE')
) AS x(asset_code, name, description, criticality, contains_personal_data, location, type_code)
JOIN asset_type t ON t.code = x.type_code
WHERE o.legal_name = 'Centro Diagnostico Gemini - scenario didattico';

INSERT INTO service (
    organization_id, service_code, name, description, criticality, availability_target
)
SELECT o.organization_id, x.service_code, x.name, x.description, x.criticality, x.availability_target
FROM organization o
CROSS JOIN LATERAL (
    VALUES
    ('S-001', 'Prenotazioni e accettazione', 'Gestione simulata delle prenotazioni e dell''accettazione', 4, 99.00::NUMERIC),
    ('S-002', 'Gestione esami diagnostici', 'Acquisizione e gestione simulata degli esami diagnostici', 5, 99.50::NUMERIC),
    ('S-003', 'Refertazione e archiviazione', 'Refertazione e conservazione simulata di immagini e referti', 5, 99.50::NUMERIC),
    ('S-004', 'Consegna digitale referti', 'Consultazione e consegna simulata dei referti tramite portale', 4, 99.00::NUMERIC),
    ('S-005', 'Backup e ripristino', 'Servizio simulato di backup e ripristino dei dati critici', 5, 99.50::NUMERIC)
) AS x(service_code, name, description, criticality, availability_target)
WHERE o.legal_name = 'Centro Diagnostico Gemini - scenario didattico';

INSERT INTO supplier (
    supplier_code, name, service_description, country_code, risk_level
) VALUES
('SUP-001', 'Provider Cloud Demo S.r.l.', 'Backup remoto e storage di continuita operativa', 'IT', 4),
('SUP-002', 'Supporto RIS PACS Demo S.r.l.', 'Manutenzione applicativa e assistenza specialistica', 'IT', 4),
('SUP-003', 'Connettivita Demo S.p.A.', 'Connettivita Internet e collegamenti dati', 'IT', 5),
('SUP-004', 'Cybersecurity Demo S.r.l.', 'Monitoraggio sicurezza e supporto tecnico', 'IT', 4);

INSERT INTO contact (
    organization_id, contact_code, display_name, role_title, email, phone, is_nis_contact
)
SELECT o.organization_id, x.contact_code, x.display_name, x.role_title, x.email, x.phone, x.is_nis_contact
FROM organization o
CROSS JOIN LATERAL (
    VALUES
    ('C-001', 'Referente NIS - Demo', 'Punto di contatto NIS', 'nis-contact@example.invalid', '+39 000 0000001', TRUE),
    ('C-002', 'Responsabile IT - Demo', 'Responsabile sistemi informativi', 'it@example.invalid', '+39 000 0000002', FALSE),
    ('C-003', 'Responsabile area diagnostica - Demo', 'Responsabile servizi diagnostici', 'diagnostica@example.invalid', '+39 000 0000003', FALSE),
    ('C-004', 'Responsabile amministrativo - Demo', 'Responsabile amministrativo', 'amministrazione@example.invalid', '+39 000 0000004', FALSE),
    ('C-005', 'Responsabile sicurezza ICT - Demo', 'Responsabile sicurezza ICT', 'security@example.invalid', '+39 000 0000005', FALSE)
) AS x(contact_code, display_name, role_title, email, phone, is_nis_contact)
WHERE o.legal_name = 'Centro Diagnostico Gemini - scenario didattico';

INSERT INTO service_asset (service_id, asset_id, dependency_role)
SELECT s.service_id, a.asset_id, x.dependency_role
FROM organization o
JOIN service s ON s.organization_id = o.organization_id
JOIN asset a ON a.organization_id = o.organization_id
JOIN (
    VALUES
    ('S-001', 'A-007', 'PRIMARIO'),
    ('S-001', 'A-008', 'PRIMARIO'),
    ('S-001', 'A-002', 'SECONDARIO'),
    ('S-001', 'A-004', 'SUPPORTO'),
    ('S-002', 'A-011', 'PRIMARIO'),
    ('S-002', 'A-012', 'PRIMARIO'),
    ('S-002', 'A-005', 'SUPPORTO'),
    ('S-002', 'A-001', 'SECONDARIO'),
    ('S-003', 'A-001', 'PRIMARIO'),
    ('S-003', 'A-002', 'PRIMARIO'),
    ('S-003', 'A-003', 'PRIMARIO'),
    ('S-003', 'A-006', 'SECONDARIO'),
    ('S-004', 'A-009', 'PRIMARIO'),
    ('S-004', 'A-001', 'SECONDARIO'),
    ('S-004', 'A-002', 'SECONDARIO'),
    ('S-004', 'A-004', 'SUPPORTO'),
    ('S-005', 'A-010', 'PRIMARIO'),
    ('S-005', 'A-002', 'SECONDARIO'),
    ('S-005', 'A-003', 'SECONDARIO')
) AS x(service_code, asset_code, dependency_role)
ON s.service_code = x.service_code AND a.asset_code = x.asset_code
WHERE o.legal_name = 'Centro Diagnostico Gemini - scenario didattico';

INSERT INTO asset_dependency (asset_id, depends_on_asset_id, dependency_type, notes)
SELECT a.asset_id, d.asset_id, x.dependency_type, x.notes
FROM organization o
JOIN asset a ON a.organization_id = o.organization_id
JOIN asset d ON d.organization_id = o.organization_id
JOIN (
    VALUES
    ('A-001', 'A-002', 'DATI', 'Il server applicativo utilizza il database clinico'),
    ('A-001', 'A-004', 'SICUREZZA', 'Il traffico del server e protetto dal firewall'),
    ('A-003', 'A-005', 'RETE', 'Lo storage e raggiunto tramite la rete diagnostica'),
    ('A-006', 'A-003', 'STORAGE', 'La workstation accede alle immagini archiviate'),
    ('A-008', 'A-002', 'DATI', 'L''applicazione usa i dati di prenotazione'),
    ('A-009', 'A-001', 'APPLICATIVA', 'Il portale usa servizi applicativi interni'),
    ('A-009', 'A-004', 'SICUREZZA', 'Il portale dipende dal controllo perimetrale'),
    ('A-010', 'A-002', 'BACKUP', 'Il sistema effettua il backup del database'),
    ('A-010', 'A-003', 'BACKUP', 'Il sistema effettua il backup dell''archivio immagini'),
    ('A-011', 'A-005', 'RETE', 'Il dispositivo usa la rete diagnostica'),
    ('A-012', 'A-005', 'RETE', 'Il dispositivo usa la rete diagnostica')
) AS x(asset_code, depends_on_code, dependency_type, notes)
ON a.asset_code = x.asset_code AND d.asset_code = x.depends_on_code
WHERE o.legal_name = 'Centro Diagnostico Gemini - scenario didattico';

INSERT INTO service_supplier (
    service_id, supplier_id, dependency_type, is_critical, contract_reference, start_date
)
SELECT s.service_id, p.supplier_id, x.dependency_type, x.is_critical, x.contract_reference, x.start_date
FROM service s
JOIN (
    VALUES
    ('S-001', 'SUP-002', 'SOFTWARE', TRUE, 'SIM-RISPACS-01', DATE '2026-01-01'),
    ('S-002', 'SUP-002', 'MANUTENZIONE', TRUE, 'SIM-RISPACS-02', DATE '2026-01-01'),
    ('S-003', 'SUP-002', 'SOFTWARE', TRUE, 'SIM-RISPACS-03', DATE '2026-01-01'),
    ('S-004', 'SUP-003', 'CONNETTIVITA', TRUE, 'SIM-CONN-01', DATE '2026-01-01'),
    ('S-004', 'SUP-004', 'SICUREZZA', FALSE, 'SIM-CYBER-01', DATE '2026-01-01'),
    ('S-005', 'SUP-001', 'BACKUP', TRUE, 'SIM-BACKUP-01', DATE '2026-01-01'),
    ('S-005', 'SUP-003', 'CONNETTIVITA', TRUE, 'SIM-CONN-02', DATE '2026-01-01')
) AS x(service_code, supplier_code, dependency_type, is_critical, contract_reference, start_date)
ON s.service_code = x.service_code
JOIN supplier p ON p.supplier_code = x.supplier_code;

INSERT INTO asset_responsibility (asset_id, contact_id, responsibility_role)
SELECT a.asset_id, c.contact_id, x.responsibility_role
FROM asset a
JOIN organization o ON o.organization_id = a.organization_id
JOIN contact c ON c.organization_id = o.organization_id
JOIN (
    VALUES
    ('A-001', 'C-002', 'TECNICO'),
    ('A-001', 'C-005', 'SICUREZZA'),
    ('A-002', 'C-002', 'TECNICO'),
    ('A-002', 'C-005', 'CUSTODE_DATI'),
    ('A-003', 'C-002', 'TECNICO'),
    ('A-004', 'C-005', 'SICUREZZA'),
    ('A-005', 'C-002', 'TECNICO'),
    ('A-006', 'C-003', 'OWNER'),
    ('A-007', 'C-004', 'OWNER'),
    ('A-008', 'C-004', 'OWNER'),
    ('A-009', 'C-002', 'TECNICO'),
    ('A-009', 'C-005', 'SICUREZZA'),
    ('A-010', 'C-002', 'TECNICO'),
    ('A-011', 'C-003', 'OWNER'),
    ('A-012', 'C-003', 'OWNER')
) AS x(asset_code, contact_code, responsibility_role)
ON a.asset_code = x.asset_code AND c.contact_code = x.contact_code
WHERE o.legal_name = 'Centro Diagnostico Gemini - scenario didattico';

INSERT INTO service_responsibility (service_id, contact_id, responsibility_role)
SELECT s.service_id, c.contact_id, x.responsibility_role
FROM service s
JOIN organization o ON o.organization_id = s.organization_id
JOIN contact c ON c.organization_id = o.organization_id
JOIN (
    VALUES
    ('S-001', 'C-004', 'OWNER'),
    ('S-001', 'C-002', 'TECNICO'),
    ('S-001', 'C-001', 'REFERENTE_NIS'),
    ('S-002', 'C-003', 'OWNER'),
    ('S-002', 'C-002', 'TECNICO'),
    ('S-002', 'C-001', 'REFERENTE_NIS'),
    ('S-003', 'C-003', 'OWNER'),
    ('S-003', 'C-002', 'TECNICO'),
    ('S-003', 'C-005', 'SICUREZZA'),
    ('S-003', 'C-001', 'REFERENTE_NIS'),
    ('S-004', 'C-004', 'OWNER'),
    ('S-004', 'C-002', 'TECNICO'),
    ('S-004', 'C-005', 'SICUREZZA'),
    ('S-004', 'C-001', 'REFERENTE_NIS'),
    ('S-005', 'C-002', 'OWNER'),
    ('S-005', 'C-005', 'SICUREZZA'),
    ('S-005', 'C-001', 'REFERENTE_NIS')
) AS x(service_code, contact_code, responsibility_role)
ON s.service_code = x.service_code AND c.contact_code = x.contact_code
WHERE o.legal_name = 'Centro Diagnostico Gemini - scenario didattico';

COMMIT;
