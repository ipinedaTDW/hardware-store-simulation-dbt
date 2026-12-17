{{ config(
    materialized='table',
    alias='marcas',
    tags=['catalogo']
) }}
-- import CTE
with brz_marcas as (
    select * from {{ ref('brz_sv__marcas') }}
),
-- logical CTE
marcas as (
    select
        id_marca,
        trim(nombre)                    as nombre,
        nullif(trim(pais_origen), '')   as pais_origen
    from brz_marcas
)
select *
from marcas
