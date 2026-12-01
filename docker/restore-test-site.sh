#!/usr/bin/env bash
set -euo pipefail

BACKUP_FILE="${1:-}"
if [ -z "$BACKUP_FILE" ]; then
  echo "Uso: $0 <ruta_al_archivo_sql_gz>"
  exit 1
fi

echo "=========================================================="
echo "Restaurando respaldo en sitio de prueba (test-lab.localhost)"
echo "=========================================================="

echo "[1/3] Creando base de datos para sitio de prueba..."
docker exec -i mariadb-primary mysql -uroot -padmin_password_secure -e "CREATE DATABASE IF NOT EXISTS test_erpnext_db;"

echo "[2/3] Importando datos desde $BACKUP_FILE..."
gunzip -c "$BACKUP_FILE" | docker exec -i mariadb-primary mysql -uroot -padmin_password_secure test_erpnext_db

echo "[3/3] Verificando tablas y órdenes restauradas..."
docker exec -i mariadb-primary mysql -uroot -padmin_password_secure test_erpnext_db -e "SELECT name, supplier, total_amount, status FROM \`tabPurchase Order\` LIMIT 5;"

echo "Restauración completada y comprobada exitosamente."
