{{ config(
    materialized='table',
    alias='metodos_pago',
    tags=['pagos']
) }}
-- import CTE
with brz_metodos_pago as (
    select * from {{ ref('brz_sv__metodos_pago') }}
),
-- logical CTE
metodos_pago as (
    select
        id_metodo_pago,
        upper(trim(codigo))     as codigo,
        trim(nombre)            as nombre,
        requiere_referencia
    from brz_metodos_pago
)
select *
from metodos_pago
