# Product Backlog Priorizado (GitHub Spec Kit)

| ID | Historia de Usuario | Estimación | Sprint | Estado |
|---|---|---|---|---|
| **US-01** | **Infraestructura MariaDB GTID**: Desplegar MariaDB Primario y Réplica con GTID en red privada Docker y comprobar hilos en `Yes/Yes` con 0s retraso. | 8 pts | Sprint 1 | Completada |
| **US-02** | **App PWA & Persistencia Offline**: Implementar frontend con Dexie (IndexedDB) para catálogo de artículos, proveedores y captura de órdenes sin conexión. | 5 pts | Sprint 1 | Completada |
| **US-03** | **Sincronización Automática**: Transmitir capturas locales hacia ERPNext como borrador sin pulsar botones al recuperar la red. | 5 pts | Sprint 1 | Completada |
| **US-04** | **Edición y Cancelación**: Permitir editar borradores sincronizados y cancelar órdenes presentadas con confirmación modal y reglas de Frappe. | 5 pts | Sprint 2 | Completada |
| **US-05** | **Recepción Parcial y Total**: Registrar Purchase Receipts vinculados (ej. recibir 4 de 10 unidades, verificar 6 pendientes, recibir 6 restantes y cerrar orden). | 8 pts | Sprint 2 | Completada |
| **US-06** | **Idempotencia y Prevención de Duplicados**: Clave estable por captura para recuperar folios existentes en caso de pérdida de conexión en el cliente. | 5 pts | Sprint 2 | Completada |
| **US-07** | **Failover y Respaldos**: Conmutación al espejo deteniendo el primario, garantizando que el primario inicie en `read_only`, y scripts de respaldo/restauración. | 8 pts | Sprint 2 | Completada |
