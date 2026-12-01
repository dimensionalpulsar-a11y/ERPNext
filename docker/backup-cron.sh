#!/usr/bin/env bash
set -euo pipefail

# Script de respaldo automático fuera de los volúmenes de Docker
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_DIR="/srv/erpnext_backups/$(date +"%Y-%m-%d")"
mkdir -p "$BACKUP_DIR"

echo "Iniciando respaldo de base de datos..."
docker exec mariadb-primary mysqldump \
  -uroot -padmin_password_secure \
  --single-transaction \
  --quick \
  --routines \
  --triggers \
  --events \
  --all-databases | gzip > "$BACKUP_DIR/db_dump_${TIMESTAMP}.sql.gz"

echo "Iniciando respaldo de archivos del sitio..."
tar -czf "$BACKUP_DIR/site_files_${TIMESTAMP}.tar.gz" \
  -C /var/lib/docker/volumes/erpnext_sites/_data .

# Generar manifiesto con checksum SHA256
sha256sum "$BACKUP_DIR"/* > "$BACKUP_DIR/checksums_${TIMESTAMP}.txt"

echo "Respaldo completado exitosamente en: $BACKUP_DIR"
