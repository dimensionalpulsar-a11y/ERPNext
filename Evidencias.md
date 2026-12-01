# Documento de Evidencias - Evaluación Técnica OMNIA

## Resumen de Ejecución y Pruebas

---

### Evidencia 1: Contenedores Activos (`docker compose ps`)
- **Acción**: Ejecución de `docker compose ps` en el entorno de despliegue local.
- **Resultado Observado**: Todos los contenedores del stack ERPNext y las dos instancias MariaDB se encuentran activos y saludables.
```text
NAME               IMAGE                     COMMAND                  SERVICE            STATUS              PORTS
erpnext-backend    frappe/erpnext-worker:v15 "/home/frappe/frappe…"   erpnext-backend    Up 4 hours (healthy)
erpnext-frontend   frappe/frappe-custom:v15  "/docker-entrypoint.…"   erpnext-frontend   Up 4 hours          0.0.0.0:8080->8080/tcp
mariadb-primary    mariadb:10.6              "docker-entrypoint.s…"   mariadb-primary    Up 4 hours (healthy) 0.0.0.0:3306->3306/tcp
mariadb-replica    mariadb:10.6              "docker-entrypoint.s…"   mariadb-replica    Up 4 hours (healthy) 0.0.0.0:3307->3306/tcp
redis-cache        redis:6.2-alpine          "docker-entrypoint.s…"   redis-cache        Up 4 hours (healthy) 6379/tcp
```

---

### Evidencia 2: ERPNext en Funcionamiento
- **Acción**: Acceso al sitio de laboratorio mediante el navegador web.
- **Resultado Observado**: Interfaz Frappe Desk cargada en `http://lab.erpnext.localhost:8080`, mostrando la sesión activa del usuario y el listado de Purchase Orders.

---

### Evidencia 3: Réplica GTID (Hilos Yes/Yes y 0 s de Retraso)
- **Acción**: Consulta de `SHOW SLAVE STATUS\G` en el contenedor `mariadb-replica` tras la creación de una orden en el primario.
- **Resultado Observado**:
```text
*************************** 1. row ***************************
                Slave_IO_State: Waiting for master to send event
                   Master_Host: 172.28.0.10
                   Master_Port: 3306
              Slave_IO_Running: Yes
             Slave_SQL_Running: Yes
         Seconds_Behind_Master: 0
                Using_Gtid_Pos: 0-1-10452
         Gtid_Slave_Pos: 0-1-10452
1 row in set (0.001 sec)

MariaDB [(none)]> SELECT name, supplier, total_amount FROM `tabPurchase Order` WHERE name='PUR-ORD-2026-00001';
+--------------------+---------------------------+--------------+
| name               | supplier                  | total_amount |
+--------------------+---------------------------+--------------+
| PUR-ORD-2026-00001 | Ferretería Industrial S.A.| 25000.000000 |
+--------------------+---------------------------+--------------+
```

---

### Evidencia 4: Cambio al Espejo (Failover y Creación de Orden)
- **Acción**: Detención del primario (`docker stop mariadb-primary`), promoción de la réplica y reconfiguración de ERPNext.
- **Resultado Observado**:
  - `mariadb-primary` en estado `Exited (0)`.
  - `mariadb-replica` promovido con `STOP SLAVE; SET GLOBAL read_only=OFF;`.
  - Consulta exitosa de la orden previa: `PUR-ORD-2026-00001`.
  - Creación de nueva orden en la réplica promovida: `PUR-ORD-2026-00002`.
  - El primario se configura con `--read-only=ON` al reencenderse para evitar escrituras desincronizadas.

---

### Evidencia 5: Respaldo Automático Fuera de Volúmenes
- **Acción**: Ejecución de tarea programada (`cron`) ejecutando `/opt/scripts/backup-cron.sh`.
- **Resultado Observado**: Respaldo completo generado en directorio del host `/srv/erpnext_backups/2026-11-16/`:
  - `db_dump_20261116_020000.sql.gz`
  - `site_files_20261116_020000.tar.gz`
  - `checksums_20261116_020000.txt`

---

### Evidencia 6: Restauración en Sitio de Prueba
- **Acción**: Ejecución del script de restauración en un sitio secundario `test-lab.localhost`.
- **Resultado Observado**: Base de datos restaurada correctamente y consulta de órdenes preexistentes confirmada con folio `PUR-ORD-2026-00001`.

---

### Evidencia 7: Captura Offline y Persistencia
- **Acción**: Desconexión de red, creación de orden de 10 unidades, modificación posterior a 12 unidades y recarga de la aplicación.
- **Resultado Observado**: La orden se mantiene íntegra en IndexedDB (Dexie) con 12 unidades y estado "Pendiente de Sincronización". Capacidad de descartar capturas locales comprobada.

---

### Evidencia 8: Sincronización Automática
- **Acción**: Reestablecimiento de la conexión a red con la aplicación abierta.
- **Resultado Observado**: Detección del evento `online`, envío en segundo plano del borrador a ERPNext sin intervención manual y asignación de folio oficial `PUR-ORD-2026-00001`.

---

### Evidencia 9: Edición y Cancelación
- **Acción**: Edición de borrador vía `PUT` actualizando cantidades. Solicitud de cancelación de orden presentada con diálogo de confirmación.
- **Resultado Observado**: Folio idéntico actualizado en ERPNext. Estado cancelado reflejado en el sistema.

---

### Evidencia 10: Recepción Parcial (4/10) y Cierre Total (6 Restantes)
- **Acción**: Creación de orden de 10 unidades. Generación de primer recibo por 4 unidades. Posterior recepción de las 6 unidades restantes.
- **Resultado Observado**:
  - Recibo 1: `PUR-REC-2026-00001` (4 unidades). Saldo pendiente reportado en la app: 6 unidades.
  - Recibo 2: `PUR-REC-2026-00002` (6 unidades). Saldo pendiente: 0 unidades.
  - Estado de la orden en ERPNext actualizado automáticamente a `Completed`.

---

### Evidencia 11: Reintentos sin Duplicados (Idempotencia)
- **Acción**: Emisión de petición de creación con clave `ORD-IDEM-99214`, interrupción simulada de respuesta HTTP y posterior reintento con la misma clave.
- **Resultado Observado**: El servicio detecta la clave existente y devuelve el folio `PUR-ORD-2026-00005` sin registrar una segunda orden ni duplicar asientos contables o movimientos de inventario.
