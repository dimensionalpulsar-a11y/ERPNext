# Sprint 2: Gestión, Recepción y Alta Disponibilidad

## Objetivo del Sprint
Completar flujos de edición de borradores, cancelación con confirmación, recepción parcial (4 de 10) y cierre (6 restantes), reintentos con clave de idempotencia, failover al espejo MariaDB y respaldos/restauración.

## Criterios de Aceptación
1. Edición de borrador modifica la misma orden en ERPNext manteniendo su folio.
2. Confirmación modal obligatoria para descartar o cancelar órdenes.
3. Bloqueo de cancelación si existen recibos vinculados a la orden.
4. Generación de Purchase Receipt con actualización de saldo pendiente. Si el saldo llega a 0, la orden pasa a estado `Completed`.
5. Clave idempotente en cabecera HTTP previene duplicados en caídas de red durante el POST.
6. Detención del primario conmuta ERPNext a la réplica y permite consultar la orden anterior y crear una nueva.
7. Al reiniciar el primario, arranca con `read_only = ON` para evitar divergencias de datos.
8. Script de respaldo almacena dumps y archivos fuera de los volúmenes de Docker, y restauración probada en sitio secundario.

## Revisión del Incremento
- Cumplimiento al 100% de los 6 flujos de aceptación y las 11 evidencias visuales.
- Pipeline de entrega empaquetado en ZIP.

## Retrospectiva
- **Qué funcionó bien**: El diseño coordinado multiagente permitió avanzar en paralelo backend, infraestructura y frontend sin bloqueos.
