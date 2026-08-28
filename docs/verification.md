# Verifica del progetto

## 1. Controllo della struttura

Su macOS, Linux o Git Bash:

```bash
./scripts/check_repository.sh
```

Il risultato atteso è:

```text
Struttura repository: OK
```

## 2. Avvio di PostgreSQL con Docker

Dalla cartella principale del progetto:

```bash
docker compose up -d
```

Controllare lo stato:

```bash
docker compose ps
```

Il servizio `db` deve risultare in esecuzione.

## 3. Creazione dello schema, caricamento dati e test

```bash
docker compose exec -T db psql -U nis2_user -d nis2_registry -v ON_ERROR_STOP=1 -f /workspace/sql/run_all.sql
```

Il comando deve terminare senza `ERROR` o `FATAL`.

## 4. Controllo dei dati

```bash
docker compose exec -T db psql -U nis2_user -d nis2_registry -c "SELECT COUNT(*) AS asset FROM asset; SELECT COUNT(*) AS servizi FROM service; SELECT COUNT(*) AS fornitori FROM supplier; SELECT COUNT(*) AS contatti FROM contact;"
```

Valori attesi:

- asset: 12
- servizi: 5
- fornitori: 4
- contatti: 5

## 5. Controllo della view ACN

```bash
docker compose exec -T db psql -U nis2_user -d nis2_registry -c "SELECT COUNT(*) AS righe_export FROM vw_acn_profile_export;"
```

Valore atteso: 19 righe.

## 6. Generazione del CSV

Su macOS, Linux o Git Bash:

```bash
docker compose exec -T db psql -q -U nis2_user -d nis2_registry -f /workspace/sql/07_export_csv.sql > exports/acn_profile.csv
```

In PowerShell:

```powershell
docker compose exec -T db psql -q -U nis2_user -d nis2_registry -f /workspace/sql/07_export_csv.sql | Set-Content -Encoding utf8 exports/acn_profile.csv
```

Aprire `exports/acn_profile.csv` e controllare che la prima riga contenga le intestazioni e che siano presenti i servizi `S-001` fino a `S-005`.

## 7. Chiusura

```bash
docker compose down
```

Per eliminare anche il database locale e ripetere il test da zero:

```bash
docker compose down -v
```
