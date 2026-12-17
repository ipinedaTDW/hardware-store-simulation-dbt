{{ config(
    materialized='table',
    alias='detalle_venta',
    tags=['ventas']
) }}
-- import CTE
with brz_detalle_venta as (
    select * from {{ ref('brz_sv__detalle_venta') }}
),
-- logical CTE
-- Solo ids y numeros: no requiere limpieza.
detalle_venta as (
    select
        id_detalle,
        id_venta,
        numero_linea,
        id_producto,
        cantidad,
        precio_unitario,
        porcentaje_descuento,
        id_promocion,
        subtotal_linea,
        monto_descuento,
        monto_impuesto,
        total_linea,
        fecha_creacion,
        fecha_actualizacion
    from brz_detalle_venta
)
select *
from detalle_venta
