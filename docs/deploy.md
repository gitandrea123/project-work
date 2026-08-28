# Deploy

## Requisiti

- PostgreSQL 16 o compatibile
- `psql`
- Docker e Docker Compose solo se si usa il database locale previsto dal repository

## Avvio con Docker

```bash
docker compose up -d
```

Il database locale viene esposto sulla porta `5432` con:

- database: `nis2_registry`
- utente: `nis2_user`
- password: `nis2_password`

## Controllo dei file

```bash
./scripts/check_repository.sh
```

## Creazione dello schema

```bash
./scripts/deploy.sh
```

In alternativa:

```bash
cd sql
psql postgresql://nis2_user:nis2_password@localhost:5432/nis2_registry -f run_all.sql
```

L'ordine degli script è:

1. `01_schema.sql`
2. `02_versioning.sql`
3. `03_seed.sql`
4. `04_views.sql`
5. `06_tests.sql`

Le query dimostrative sono in `05_queries.sql`. L'export CSV è definito in `07_export_csv.sql`.

## Query di verifica

```bash
psql postgresql://nis2_user:nis2_password@localhost:5432/nis2_registry -f sql/05_queries.sql
```

## Export CSV

```bash
./scripts/export_csv.sh
```

Lo script usa `sql/07_export_csv.sql`, che esporta la view `vw_acn_profile_export` in formato CSV con intestazione.

Per scegliere un file diverso:

```bash
./scripts/export_csv.sh exports/profilo_acn.csv
```
