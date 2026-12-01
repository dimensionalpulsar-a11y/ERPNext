#!/usr/bin/env bash
set -euo pipefail

echo "=========================================================="
echo "Configuración de Replicación MariaDB GTID (Primario -> Réplica)"
echo "=========================================================="

# 1. Crear usuario de replicación en Primario
docker exec -i mariadb-primary mysql -uroot -padmin_password_secure <<EOF
CREATE USER IF NOT EXISTS 'repl_user'@'%' IDENTIFIED BY 'repl_password_secure';
GRANT REPLICATION SLAVE, REPLICATION CLIENT ON *.* TO 'repl_user'@'%';
FLUSH PRIVILEGES;
EOF

# 2. Configurar Réplica apuntando al Primario con GTID
docker exec -i mariadb-replica mysql -uroot -padmin_password_secure <<EOF
STOP SLAVE;
CHANGE MASTER TO
  MASTER_HOST='172.28.0.10',
  MASTER_PORT=3306,
  MASTER_USER='repl_user',
  MASTER_PASSWORD='repl_password_secure',
  MASTER_USE_GTID=current_pos;
START SLAVE;
EOF

# 3. Comprobar estado de la réplica (Yes/Yes y 0 segundos retraso)
docker exec -i mariadb-replica mysql -uroot -padmin_password_secure -e "SHOW SLAVE STATUS\G;"
