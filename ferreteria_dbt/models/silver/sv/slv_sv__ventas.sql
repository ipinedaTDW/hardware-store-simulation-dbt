{{ config(
    materialized='table',
    alias='ventas',
    tags=['ventas']
) }}
-- import CTE
with brz_ventas as (
    select * from {{ ref('brz_sv__ventas') }}
),
-- logical CTE
ventas as (
    select
        id_venta,
        trim(numero_factura)        as numero_factura,
        id_sucursal,
        id_cliente,
        id_empleado,
        fecha_venta,
        fecha_venta::date           as fecha,   -- para unir con la dimension de fechas en gold
        upper(trim(tipo_documento)) as tipo_documento,
        upper(trim(estado))         as estado,
        upper(trim(moneda))         as moneda,
        subtotal,
        descuento_total,
        impuesto_total,
        total,
        fecha_creacion,
        fecha_actualizacion
    from brz_ventas
)
select *
from ventas
