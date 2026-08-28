#!/usr/bin/env bash
set -euo pipefail

DB_URL="${DATABASE_URL:-postgresql://nis2_user:nis2_password@localhost:5432/nis2_registry}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT_FILE="${1:-$ROOT_DIR/exports/acn_profile.csv}"

psql "$DB_URL" -q -v ON_ERROR_STOP=1 -f "$ROOT_DIR/sql/07_export_csv.sql" > "$OUTPUT_FILE"
printf '%s\n' "$OUTPUT_FILE"
