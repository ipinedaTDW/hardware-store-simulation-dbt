{{ config(
    materialized='table',
    alias='devoluciones',
    tags=['ventas']
) }}
-- import CTE
with brz_devoluciones as (
    select * from {{ ref('brz_sv__devoluciones') }}
),
-- logical CTE
devoluciones as (
    select
        id_devolucion,
        id_venta,
        id_detalle,
        cantidad_devuelta,
        upper(trim(motivo))     as motivo,
        monto_reembolsado,
        fecha_devolucion,
        fecha_creacion,
        fecha_actualizacion
    from brz_devoluciones
)
select *
from devoluciones
