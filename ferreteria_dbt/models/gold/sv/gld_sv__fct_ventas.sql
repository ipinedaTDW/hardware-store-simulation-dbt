{{ config(
    materialized='table',
    alias='fct_ventas',
    tags=['ventas']
) }}

-- import CTE
with slv_detalle_venta as (
    select * from {{ ref('slv_sv__detalle_venta') }}
),

slv_ventas as (
    select * from {{ ref('slv_sv__ventas') }}
),

slv_productos as (
    select * from {{ ref('slv_sv__productos') }}
),

-- logical CTE
-- Grano: una fila por linea de venta COMPLETADA (las anuladas quedan fuera).
-- Cada llave se calcula con la misma formula que usa su dimension,
-- asi que coinciden sin necesidad de unir contra ellas.
fct_ventas as (
    select
        {{ dbt_utils.generate_surrogate_key(['l.id_detalle']) }}   as detalle_key,
        l.id_detalle,
        l.id_venta,
        l.numero_linea,
        v.numero_factura,
        year(v.fecha) * 10000 + month(v.fecha) * 100 + day(v.fecha) as fecha_key,
        {{ dbt_utils.generate_surrogate_key(['v.id_cliente']) }}   as cliente_key,
        {{ dbt_utils.generate_surrogate_key(['l.id_producto']) }}  as producto_key,
        {{ dbt_utils.generate_surrogate_key(['v.id_sucursal']) }}  as sucursal_key,
        {{ dbt_utils.generate_surrogate_key(['v.id_empleado']) }}  as empleado_key,
        l.id_promocion,
        v.moneda,
        l.cantidad,
        l.precio_unitario,
        l.porcentaje_descuento,
        l.subtotal_linea                                           as monto_bruto,
        l.monto_descuento,
        l.monto_impuesto,
        l.total_linea,
        l.cantidad * p.costo_unitario                              as costo_total,
        -- Los precios de la OLTP no incluyen impuesto: el margen se mide antes de impuesto.
        l.subtotal_linea - l.monto_descuento
            - l.cantidad * p.costo_unitario                        as margen
    from slv_detalle_venta l
    inner join slv_ventas v    on v.id_venta = l.id_venta
    inner join slv_productos p on p.id_producto = l.id_producto
    where v.estado = 'COMPLETADA'
)

select *
from fct_ventas
