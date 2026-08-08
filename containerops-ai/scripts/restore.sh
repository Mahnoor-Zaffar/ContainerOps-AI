#!/usr/bin/env bash
set -euo pipefail

if [ $# -eq 0 ]; then
    echo "Usage: $0 <backup-file.sql>" >&2
    echo "" >&2
    echo "Available backups:" >&2
    ls -1 "$(cd "$(dirname "$0")/.." && pwd)/backups/"*.sql 2>/dev/null || echo "  No backups found" >&2
    exit 1
fi

BACKUP_FILE="$1"
POSTGRES_CONTAINER="${POSTGRES_CONTAINER:-containerops-postgres}"
POSTGRES_USER="${POSTGRES_USER:-containerops}"
POSTGRES_DB="${POSTGRES_DB:-containerops}"

if [ ! -f "${BACKUP_FILE}" ]; then
    echo "Error: Backup file not found: ${BACKUP_FILE}" >&2
    exit 1
fi

echo "Restoring ${POSTGRES_DB} on ${POSTGRES_CONTAINER} from ${BACKUP_FILE}..."
echo "WARNING: This will overwrite all existing data in ${POSTGRES_DB}."

read -p "Are you sure? (yes/no): " CONFIRM
if [ "${CONFIRM}" != "yes" ]; then
    echo "Aborted."
    exit 0
fi

docker exec -i "${POSTGRES_CONTAINER}" \
    psql -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" --quiet \
    < "${BACKUP_FILE}"

echo "Restore complete."
echo "Verifying connection..."

docker exec "${POSTGRES_CONTAINER}" \
    pg_isready -U "${POSTGRES_USER}" -d "${POSTGRES_DB}"

echo "Database is ready."
