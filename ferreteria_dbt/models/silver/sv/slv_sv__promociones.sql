{{ config(
    materialized='table',
    alias='promociones',
    tags=['ventas']
) }}
-- import CTE
with brz_promociones as (
    select * from {{ ref('brz_sv__promociones') }}
),
-- logical CTE
promociones as (
    select
        id_promocion,
        trim(nombre)                as nombre,
        upper(trim(tipo_descuento)) as tipo_descuento,
        porcentaje_descuento,
        fecha_inicio,
        fecha_fin,
        activa                      as es_activa
    from brz_promociones
)
select *
from promociones
