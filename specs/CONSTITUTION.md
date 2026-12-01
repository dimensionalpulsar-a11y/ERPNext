# Constitución del Proyecto: Omnia ERPNext & PWA de Compras

## 1. Misión
Desarrollar y desplegar una solución empresarial resiliente compuesta por un entorno local de ERPNext de alta disponibilidad con replicación MariaDB GTID (Primario-Espejo), respaldos automáticos, y una Progressive Web App (PWA) de compras capaz de operar 100% sin conexión con sincronización automática e idempotencia.

## 2. Roles del Equipo Multiagente (Claude Code)
- **Agente Coordinador**: Planificación general, orquestación Scrum, revisión de criterios de aceptación y control de calidad integrado.
- **Agente Infraestructura**: Responsable de Docker Compose, red privada (`172.28.0.0/16`), configuración de MariaDB GTID (`Yes/Yes`, 0s retraso), conmutación al espejo (failover) y scripts de respaldo/restauración.
- **Agente Backend**: Integración con API REST de Frappe (`/api/resource/Supplier`, `/api/resource/Item`, `/api/resource/Purchase Order`, `/api/resource/Purchase Receipt`), mapeo de DocTypes y deduplicación por clave idempotente.
- **Agente Frontend**: Arquitectura PWA instalable con Vite, TypeScript, Dexie (IndexedDB), interfaz responsive y flujos de aceptación offline.

## 3. Principios Arquitectónicos
1. **Offline-First**: Toda captura debe persistir localmente en IndexedDB antes de confirmar al usuario.
2. **Sincronización Transparente**: Al detectar conectividad, el sistema sincroniza automáticamente sin intervención del usuario.
3. **Idempotencia Obligatoria**: Cada transacción genera una clave única estable (`Idempotency-Key`), garantizando cero duplicados contables o de inventario ante reintentos.
4. **Alta Disponibilidad sin Pérdida**: Réplica MariaDB GTID con cero segundos de retraso y protección de primario en sólo lectura al reiniciar.
