# Data dictionary

## organization

| Campo | Tipo | Vincoli | Descrizione |
|---|---|---|---|
| organization_id | BIGINT | PK, identity | Identificativo interno dell'organizzazione |
| legal_name | VARCHAR(200) | NOT NULL | Denominazione usata nel registro |
| tax_code | VARCHAR(32) | UNIQUE | Codice fiscale, se disponibile |
| vat_number | VARCHAR(32) | UNIQUE | Partita IVA, se disponibile |
| sector_code | VARCHAR(20) | NOT NULL | Codice del settore di riferimento |
| sector_name | VARCHAR(120) | NOT NULL | Nome del settore |
| nis_classification | VARCHAR(20) | CHECK | ESSENZIALE, IMPORTANTE o DA_VALUTARE |
| city | VARCHAR(100) |  | Comune |
| province | CHAR(2) |  | Provincia |
| country_code | CHAR(2) | NOT NULL | Codice paese |
| active | BOOLEAN | NOT NULL | Stato del record |
| version | INTEGER | NOT NULL, CHECK | Versione corrente |
| created_at | TIMESTAMPTZ | NOT NULL | Data di creazione |
| updated_at | TIMESTAMPTZ | NOT NULL | Data di ultimo aggiornamento |

## asset_type

| Campo | Tipo | Vincoli | Descrizione |
|---|---|---|---|
| asset_type_id | SMALLINT | PK, identity | Identificativo del tipo |
| code | VARCHAR(30) | UNIQUE, NOT NULL | Codice del tipo di asset |
| name | VARCHAR(100) | UNIQUE, NOT NULL | Descrizione del tipo |

## asset

| Campo | Tipo | Vincoli | Descrizione |
|---|---|---|---|
| asset_id | BIGINT | PK, identity | Identificativo dell'asset |
| organization_id | BIGINT | FK, NOT NULL | Organizzazione proprietaria |
| asset_type_id | SMALLINT | FK, NOT NULL | Tipologia di asset |
| asset_code | VARCHAR(30) | NOT NULL, UNIQUE per organizzazione | Codice leggibile dell'asset |
| name | VARCHAR(160) | NOT NULL | Nome dell'asset |
| description | TEXT |  | Descrizione tecnica |
| criticality | SMALLINT | CHECK 1-5 | Livello di criticità |
| contains_personal_data | BOOLEAN | NOT NULL | Presenza di dati personali |
| lifecycle_status | VARCHAR(20) | CHECK | ATTIVO, MANUTENZIONE o DISMESSO |
| location | VARCHAR(160) |  | Ubicazione logica o fisica |
| version | INTEGER | NOT NULL, CHECK | Versione corrente |
| created_at | TIMESTAMPTZ | NOT NULL | Data di creazione |
| updated_at | TIMESTAMPTZ | NOT NULL | Data di ultimo aggiornamento |

## service

| Campo | Tipo | Vincoli | Descrizione |
|---|---|---|---|
| service_id | BIGINT | PK, identity | Identificativo del servizio |
| organization_id | BIGINT | FK, NOT NULL | Organizzazione che eroga il servizio |
| service_code | VARCHAR(30) | NOT NULL, UNIQUE per organizzazione | Codice del servizio |
| name | VARCHAR(160) | NOT NULL | Nome del servizio |
| description | TEXT |  | Descrizione |
| criticality | SMALLINT | CHECK 1-5 | Livello di criticità |
| availability_target | NUMERIC(5,2) | CHECK 0-100 | Obiettivo di disponibilità percentuale |
| active | BOOLEAN | NOT NULL | Stato del servizio |
| version | INTEGER | NOT NULL, CHECK | Versione corrente |
| created_at | TIMESTAMPTZ | NOT NULL | Data di creazione |
| updated_at | TIMESTAMPTZ | NOT NULL | Data di ultimo aggiornamento |

## supplier

| Campo | Tipo | Vincoli | Descrizione |
|---|---|---|---|
| supplier_id | BIGINT | PK, identity | Identificativo del fornitore |
| supplier_code | VARCHAR(30) | UNIQUE, NOT NULL | Codice del fornitore |
| name | VARCHAR(180) | NOT NULL | Nome del fornitore |
| service_description | TEXT | NOT NULL | Servizio fornito |
| country_code | CHAR(2) | NOT NULL | Paese |
| risk_level | SMALLINT | CHECK 1-5 | Livello di rischio associato |
| active | BOOLEAN | NOT NULL | Stato del fornitore |
| version | INTEGER | NOT NULL, CHECK | Versione corrente |
| created_at | TIMESTAMPTZ | NOT NULL | Data di creazione |
| updated_at | TIMESTAMPTZ | NOT NULL | Data di ultimo aggiornamento |

## contact

| Campo | Tipo | Vincoli | Descrizione |
|---|---|---|---|
| contact_id | BIGINT | PK, identity | Identificativo del contatto |
| organization_id | BIGINT | FK, NOT NULL | Organizzazione di appartenenza |
| contact_code | VARCHAR(30) | NOT NULL, UNIQUE per organizzazione | Codice del contatto |
| display_name | VARCHAR(160) | NOT NULL | Nominativo o etichetta del ruolo |
| role_title | VARCHAR(160) | NOT NULL | Ruolo organizzativo |
| email | VARCHAR(254) |  | Recapito e-mail |
| phone | VARCHAR(40) |  | Recapito telefonico |
| is_nis_contact | BOOLEAN | NOT NULL | Indicatore del punto di contatto NIS |
| active | BOOLEAN | NOT NULL | Stato del contatto |
| version | INTEGER | NOT NULL, CHECK | Versione corrente |
| created_at | TIMESTAMPTZ | NOT NULL | Data di creazione |
| updated_at | TIMESTAMPTZ | NOT NULL | Data di ultimo aggiornamento |

## service_asset

| Campo | Tipo | Vincoli | Descrizione |
|---|---|---|---|
| service_id | BIGINT | PK, FK | Servizio |
| asset_id | BIGINT | PK, FK | Asset usato dal servizio |
| dependency_role | VARCHAR(20) | CHECK | PRIMARIO, SECONDARIO o SUPPORTO |

## asset_dependency

| Campo | Tipo | Vincoli | Descrizione |
|---|---|---|---|
| asset_id | BIGINT | PK, FK | Asset dipendente |
| depends_on_asset_id | BIGINT | PK, FK | Asset da cui dipende |
| dependency_type | VARCHAR(30) | CHECK | Tipo di dipendenza tecnica |
| notes | VARCHAR(250) |  | Nota sintetica sulla relazione |

## service_supplier

| Campo | Tipo | Vincoli | Descrizione |
|---|---|---|---|
| service_id | BIGINT | PK, FK | Servizio |
| supplier_id | BIGINT | PK, FK | Fornitore esterno |
| dependency_type | VARCHAR(30) | PK, CHECK | Tipologia della dipendenza |
| is_critical | BOOLEAN | NOT NULL | Dipendenza critica o non critica |
| contract_reference | VARCHAR(80) |  | Riferimento del contratto |
| start_date | DATE |  | Inizio rapporto |
| end_date | DATE | CHECK | Fine rapporto |

## asset_responsibility

| Campo | Tipo | Vincoli | Descrizione |
|---|---|---|---|
| asset_id | BIGINT | PK, FK | Asset |
| contact_id | BIGINT | PK, FK | Contatto responsabile |
| responsibility_role | VARCHAR(30) | PK, CHECK | Ruolo sul singolo asset |

## service_responsibility

| Campo | Tipo | Vincoli | Descrizione |
|---|---|---|---|
| service_id | BIGINT | PK, FK | Servizio |
| contact_id | BIGINT | PK, FK | Contatto responsabile |
| responsibility_role | VARCHAR(30) | PK, CHECK | Ruolo sul servizio |

## audit_log

| Campo | Tipo | Vincoli | Descrizione |
|---|---|---|---|
| audit_id | BIGINT | PK, identity | Identificativo della modifica |
| table_name | VARCHAR(80) | NOT NULL | Tabella interessata |
| operation | CHAR(1) | CHECK | I, U o D |
| record_data | JSONB | NOT NULL | Stato del record dopo l'operazione o prima della cancellazione |
| previous_data | JSONB |  | Stato precedente in caso di aggiornamento |
| changed_at | TIMESTAMPTZ | NOT NULL | Data e ora della modifica |
| changed_by | TEXT | NOT NULL | Utente PostgreSQL che ha eseguito la modifica |
