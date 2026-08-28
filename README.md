# PW 19 - Registro NIS2 per asset, servizi e responsabilità

Progetto per il CdS Informatica per le Aziende Digitali (L-31), Tema 2 - Privacy e sicurezza aziendale, Traccia 19.

Il repository contiene uno schema relazionale PostgreSQL per catalogare asset, servizi, dipendenze, fornitori e responsabilità organizzative e per produrre un export CSV utilizzabile come base tecnica per la predisposizione di informazioni strutturate.

Il caso scelto è il Centro Diagnostico Gemini di Pozzuoli. Tutti i dati relativi a infrastruttura, asset, software, fornitori, contatti, ruoli e contratti presenti nel repository sono simulati e hanno esclusivamente finalità didattiche. Il progetto non attesta la classificazione NIS2 della struttura e non descrive i suoi sistemi reali.

## Contenuto

```text
pw19-nis2-gemini/
├── sql/
│   ├── 01_schema.sql
│   ├── 02_versioning.sql
│   ├── 03_seed.sql
│   ├── 04_views.sql
│   ├── 05_queries.sql
│   ├── 06_tests.sql
│   ├── 07_export_csv.sql
│   └── run_all.sql
├── scripts/
│   ├── deploy.sh
│   ├── export_csv.sh
│   └── check_repository.sh
├── docs/
│   ├── er_diagram.png
│   ├── er_diagram.dot
│   ├── data_dictionary.md
│   ├── normalization.md
│   ├── deploy.md
│   └── verification.md
├── exports/
│   └── acn_profile_sample.csv
├── docker-compose.yml
└── README.md
```

## Avvio rapido

Con PostgreSQL e `psql` installati:

```bash
./scripts/check_repository.sh
./scripts/deploy.sh
./scripts/export_csv.sh
```

Con Docker è possibile eseguire il progetto senza installare PostgreSQL sul sistema. La procedura completa è in `docs/verification.md`.

## Funzioni principali

- catalogazione degli asset e del livello di criticità;
- associazione fra servizi e asset;
- dipendenze tecniche fra asset;
- dipendenze da fornitori terzi;
- responsabilità su asset e servizi;
- punto di contatto NIS;
- versioning delle entità principali;
- storico delle modifiche in `audit_log`;
- view dedicate ad asset critici, servizi, fornitori e contatti;
- view unica per l'export CSV;
- script SQL dedicato alla produzione del CSV;
- dataset simulato e script di test.

## Riferimento normativo

Il modello è costruito come supporto tecnico al caso di studio previsto dalla traccia. Il settore sanitario è incluso nell'Allegato I del D.Lgs. 4 settembre 2024, n. 138. L'effettiva qualificazione di una specifica organizzazione come soggetto essenziale o importante richiede la verifica dei criteri applicabili e delle procedure ACN.
