#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="$(cd "$(dirname "$0")/.." && pwd)/backups"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/database-${TIMESTAMP}.sql"

POSTGRES_CONTAINER="${POSTGRES_CONTAINER:-containerops-postgres}"
POSTGRES_USER="${POSTGRES_USER:-containerops}"
POSTGRES_DB="${POSTGRES_DB:-containerops}"

mkdir -p "${BACKUP_DIR}"

echo "Backing up ${POSTGRES_DB} from ${POSTGRES_CONTAINER}..."

docker exec "${POSTGRES_CONTAINER}" \
    pg_dump -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" --no-owner --no-privileges \
    > "${BACKUP_FILE}"

if [ -f "${BACKUP_FILE}" ] && [ -s "${BACKUP_FILE}" ]; then
    echo "Backup created: ${BACKUP_FILE}"
    echo "Size: $(wc -c < "${BACKUP_FILE}") bytes"
else
    echo "Error: Backup file is empty or was not created" >&2
    exit 1
fi
