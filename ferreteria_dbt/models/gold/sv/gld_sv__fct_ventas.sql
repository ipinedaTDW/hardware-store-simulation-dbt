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
dim_cliente as (
    select cliente_key, id_cliente from {{ ref('gld_sv__dim_cliente') }}
),
dim_producto as (
    select producto_key, id_producto, costo_unitario from {{ ref('gld_sv__dim_producto') }}
),
dim_sucursal as (
    select sucursal_key, id_sucursal from {{ ref('gld_sv__dim_sucursal') }}
),
dim_empleado as (
    select empleado_key, id_empleado from {{ ref('gld_sv__dim_empleado') }}
),
-- logical CTE
-- Grano: una fila por linea de venta COMPLETADA (las anuladas quedan fuera).
-- Las llaves son enteros incrementales de cada dimension: se obtienen uniendo
-- por el id natural. Se usa left join para no perder lineas; los tests not_null
-- y relationships avisan si alguna linea queda sin llave.
fct_ventas as (
    select
        row_number() over (order by l.id_detalle)                   as detalle_key,
        l.id_detalle,
        l.id_venta,
        l.numero_linea,
        v.numero_factura,
        year(v.fecha) * 10000 + month(v.fecha) * 100 + day(v.fecha) as fecha_key,
        c.cliente_key,
        p.producto_key,
        s.sucursal_key,
        e.empleado_key,
        l.id_promocion,
        v.moneda,
        l.cantidad,
        l.precio_unitario,
        l.porcentaje_descuento,
        l.subtotal_linea                                            as monto_bruto,
        l.monto_descuento,
        l.monto_impuesto,
        l.total_linea,
        l.cantidad * p.costo_unitario                               as costo_total,
        -- Los precios de la OLTP no incluyen impuesto: el margen se mide antes de impuesto.
        l.subtotal_linea - l.monto_descuento
            - l.cantidad * p.costo_unitario                         as margen
    from slv_detalle_venta l
    inner join slv_ventas v    on v.id_venta = l.id_venta
    left join dim_cliente c    on c.id_cliente = v.id_cliente
    left join dim_producto p   on p.id_producto = l.id_producto
    left join dim_sucursal s   on s.id_sucursal = v.id_sucursal
    left join dim_empleado e   on e.id_empleado = v.id_empleado
    where v.estado = 'COMPLETADA'
)
select *
from fct_ventas
