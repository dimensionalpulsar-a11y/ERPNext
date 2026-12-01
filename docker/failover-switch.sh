#!/usr/bin/env bash
set -euo pipefail

echo "=========================================================="
echo "Procedimiento de Conmutación al Espejo (Failover de Emergencia)"
echo "=========================================================="

# 1. Simular caída del primario
echo "[1/4] Deteniendo contenedor mariadb-primary..."
docker stop mariadb-primary

# 2. Promover réplica a nodo de lectura/escritura
echo "[2/4] Promoviendo mariadb-replica a modo Read-Write..."
docker exec -i mariadb-replica mysql -uroot -padmin_password_secure <<EOF
STOP SLAVE;
SET GLOBAL read_only = OFF;
EOF

# 3. Conmutar configuración de ERPNext para apuntar a la réplica
echo "[3/4] Cambiando host de base de datos en ERPNext..."
# Se actualiza site_config.json
docker exec -i erpnext-backend bash -c 'sed -i "s/\"db_host\": \".*\"/\"db_host\": \"mariadb-replica\"/g" /home/frappe/frappe-bench/sites/currentsite/site_config.json'
docker restart erpnext-backend erpnext-frontend

echo "[4/4] Verificación: El primario debe permanecer en read_only si vuelve a levantarse:"
echo "docker start mariadb-primary --read-only=ON"
echo "Conmutación finalizada con éxito."
