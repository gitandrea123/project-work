#!/usr/bin/env bash
set -euo pipefail

DB_URL="${DATABASE_URL:-postgresql://nis2_user:nis2_password@localhost:5432/nis2_registry}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

psql "$DB_URL" -v ON_ERROR_STOP=1 -f "$ROOT_DIR/sql/run_all.sql"
