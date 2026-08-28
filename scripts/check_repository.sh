#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

required_files=(
  "README.md"
  "docker-compose.yml"
  "sql/01_schema.sql"
  "sql/02_versioning.sql"
  "sql/03_seed.sql"
  "sql/04_views.sql"
  "sql/05_queries.sql"
  "sql/06_tests.sql"
  "sql/07_export_csv.sql"
  "sql/run_all.sql"
  "scripts/deploy.sh"
  "scripts/export_csv.sh"
  "docs/er_diagram.png"
  "docs/er_diagram.dot"
  "docs/data_dictionary.md"
  "docs/normalization.md"
  "docs/deploy.md"
  "docs/verification.md"
  "exports/acn_profile_sample.csv"
)

for file in "${required_files[@]}"; do
  if [[ ! -s "$ROOT_DIR/$file" ]]; then
    printf 'File mancante o vuoto: %s\n' "$file" >&2
    exit 1
  fi
done

bash -n "$ROOT_DIR/scripts/deploy.sh"
bash -n "$ROOT_DIR/scripts/export_csv.sh"

printf 'Struttura repository: OK\n'
