BEGIN;

CREATE TABLE organization (
    organization_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    legal_name VARCHAR(200) NOT NULL,
    tax_code VARCHAR(32) UNIQUE,
    vat_number VARCHAR(32) UNIQUE,
    sector_code VARCHAR(20) NOT NULL,
    sector_name VARCHAR(120) NOT NULL,
    nis_classification VARCHAR(20) NOT NULL DEFAULT 'DA_VALUTARE'
        CHECK (nis_classification IN ('ESSENZIALE', 'IMPORTANTE', 'DA_VALUTARE')),
    city VARCHAR(100),
    province CHAR(2),
    country_code CHAR(2) NOT NULL DEFAULT 'IT',
    active BOOLEAN NOT NULL DEFAULT TRUE,
    version INTEGER NOT NULL DEFAULT 1 CHECK (version > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE asset_type (
    asset_type_id SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(30) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE asset (
    asset_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organization_id BIGINT NOT NULL REFERENCES organization(organization_id) ON DELETE RESTRICT,
    asset_type_id SMALLINT NOT NULL REFERENCES asset_type(asset_type_id) ON DELETE RESTRICT,
    asset_code VARCHAR(30) NOT NULL,
    name VARCHAR(160) NOT NULL,
    description TEXT,
    criticality SMALLINT NOT NULL CHECK (criticality BETWEEN 1 AND 5),
    contains_personal_data BOOLEAN NOT NULL DEFAULT FALSE,
    lifecycle_status VARCHAR(20) NOT NULL DEFAULT 'ATTIVO'
        CHECK (lifecycle_status IN ('ATTIVO', 'MANUTENZIONE', 'DISMESSO')),
    location VARCHAR(160),
    version INTEGER NOT NULL DEFAULT 1 CHECK (version > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, asset_code)
);

CREATE TABLE service (
    service_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organization_id BIGINT NOT NULL REFERENCES organization(organization_id) ON DELETE RESTRICT,
    service_code VARCHAR(30) NOT NULL,
    name VARCHAR(160) NOT NULL,
    description TEXT,
    criticality SMALLINT NOT NULL CHECK (criticality BETWEEN 1 AND 5),
    availability_target NUMERIC(5,2) CHECK (availability_target BETWEEN 0 AND 100),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    version INTEGER NOT NULL DEFAULT 1 CHECK (version > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, service_code)
);

CREATE TABLE supplier (
    supplier_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_code VARCHAR(30) NOT NULL UNIQUE,
    name VARCHAR(180) NOT NULL,
    service_description TEXT NOT NULL,
    country_code CHAR(2) NOT NULL DEFAULT 'IT',
    risk_level SMALLINT NOT NULL CHECK (risk_level BETWEEN 1 AND 5),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    version INTEGER NOT NULL DEFAULT 1 CHECK (version > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE contact (
    contact_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organization_id BIGINT NOT NULL REFERENCES organization(organization_id) ON DELETE RESTRICT,
    contact_code VARCHAR(30) NOT NULL,
    display_name VARCHAR(160) NOT NULL,
    role_title VARCHAR(160) NOT NULL,
    email VARCHAR(254),
    phone VARCHAR(40),
    is_nis_contact BOOLEAN NOT NULL DEFAULT FALSE,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    version INTEGER NOT NULL DEFAULT 1 CHECK (version > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, contact_code),
    CHECK (email IS NOT NULL OR phone IS NOT NULL)
);

CREATE TABLE service_asset (
    service_id BIGINT NOT NULL REFERENCES service(service_id) ON DELETE CASCADE,
    asset_id BIGINT NOT NULL REFERENCES asset(asset_id) ON DELETE RESTRICT,
    dependency_role VARCHAR(20) NOT NULL
        CHECK (dependency_role IN ('PRIMARIO', 'SECONDARIO', 'SUPPORTO')),
    PRIMARY KEY (service_id, asset_id)
);

CREATE TABLE asset_dependency (
    asset_id BIGINT NOT NULL REFERENCES asset(asset_id) ON DELETE CASCADE,
    depends_on_asset_id BIGINT NOT NULL REFERENCES asset(asset_id) ON DELETE RESTRICT,
    dependency_type VARCHAR(30) NOT NULL
        CHECK (dependency_type IN ('RETE', 'DATI', 'APPLICATIVA', 'STORAGE', 'SICUREZZA', 'BACKUP')),
    notes VARCHAR(250),
    PRIMARY KEY (asset_id, depends_on_asset_id),
    CHECK (asset_id <> depends_on_asset_id)
);

CREATE TABLE service_supplier (
    service_id BIGINT NOT NULL REFERENCES service(service_id) ON DELETE CASCADE,
    supplier_id BIGINT NOT NULL REFERENCES supplier(supplier_id) ON DELETE RESTRICT,
    dependency_type VARCHAR(30) NOT NULL
        CHECK (dependency_type IN ('CLOUD', 'CONNETTIVITA', 'MANUTENZIONE', 'SICUREZZA', 'BACKUP', 'SOFTWARE')),
    is_critical BOOLEAN NOT NULL DEFAULT FALSE,
    contract_reference VARCHAR(80),
    start_date DATE,
    end_date DATE,
    PRIMARY KEY (service_id, supplier_id, dependency_type),
    CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)
);

CREATE TABLE asset_responsibility (
    asset_id BIGINT NOT NULL REFERENCES asset(asset_id) ON DELETE CASCADE,
    contact_id BIGINT NOT NULL REFERENCES contact(contact_id) ON DELETE RESTRICT,
    responsibility_role VARCHAR(30) NOT NULL
        CHECK (responsibility_role IN ('OWNER', 'TECNICO', 'SICUREZZA', 'CUSTODE_DATI')),
    PRIMARY KEY (asset_id, contact_id, responsibility_role)
);

CREATE TABLE service_responsibility (
    service_id BIGINT NOT NULL REFERENCES service(service_id) ON DELETE CASCADE,
    contact_id BIGINT NOT NULL REFERENCES contact(contact_id) ON DELETE RESTRICT,
    responsibility_role VARCHAR(30) NOT NULL
        CHECK (responsibility_role IN ('OWNER', 'TECNICO', 'SICUREZZA', 'REFERENTE_NIS')),
    PRIMARY KEY (service_id, contact_id, responsibility_role)
);

CREATE TABLE audit_log (
    audit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_name VARCHAR(80) NOT NULL,
    operation CHAR(1) NOT NULL CHECK (operation IN ('I', 'U', 'D')),
    record_data JSONB NOT NULL,
    previous_data JSONB,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by TEXT NOT NULL DEFAULT CURRENT_USER
);

CREATE INDEX idx_asset_organization ON asset(organization_id);
CREATE INDEX idx_asset_criticality ON asset(organization_id, criticality DESC);
CREATE INDEX idx_service_organization ON service(organization_id);
CREATE INDEX idx_service_criticality ON service(organization_id, criticality DESC);
CREATE INDEX idx_contact_organization ON contact(organization_id);
CREATE INDEX idx_service_asset_asset ON service_asset(asset_id);
CREATE INDEX idx_asset_dependency_target ON asset_dependency(depends_on_asset_id);
CREATE INDEX idx_service_supplier_supplier ON service_supplier(supplier_id);
CREATE INDEX idx_audit_log_table_date ON audit_log(table_name, changed_at DESC);

COMMIT;
