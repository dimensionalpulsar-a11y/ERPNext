# Sprint 1: Captura y Primer Borrador

## Objetivo del Sprint
Definir contrato de datos entre la PWA y ERPNext, delegar en paralelo el despliegue del entorno y la interfaz offline con Dexie, cerrando con una orden capturada sin red y sincronizada en ERPNext.

## Criterios de Aceptación
1. Esquema de datos local en IndexedDB con soporte para artículos, proveedores y órdenes de compra.
2. Formulario con tabla hija de items (`Purchase Order Item`), cálculo automático de subtotales e importe total.
3. Al cortar la red, las órdenes se retienen en estado "Pendiente de Sincronización" (cola offline).
4. Al reconectar la red, se dispara la sincronización automática y se asigna el folio oficial de ERPNext (`PUR-ORD-2026-XXXXX`).

## Revisión del Incremento
- Frontend PWA operable en cualquier navegador moderno.
- Persistencia validada cerrando y recargando la pestaña sin red.
- Borrador reflejado correctamente en el Desk de Frappe/ERPNext.

## Retrospectiva
- **Qué funcionó bien**: La abstracción de Dexie sobre IndexedDB simplificó el manejo de transacciones offline.
- **Áreas de mejora**: El manejo de reconexiones intermitentes requirió debounce para evitar tormentas de peticiones.
