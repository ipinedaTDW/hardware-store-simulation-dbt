{{ config(
    materialized='table',
    alias='configuracion_pais',
    tags=['tienda']
) }}

-- import CTE
with brz_configuracion_pais as (
    select * from {{ ref('brz_sv__configuracion_pais') }}
),

-- logical CTE
configuracion_pais as (
    select
        upper(trim(codigo_pais))    as codigo_pais,
        trim(nombre_pais)           as nombre_pais,
        upper(trim(codigo_moneda))  as codigo_moneda,
        trim(nombre_moneda)         as nombre_moneda,
        trim(simbolo_moneda)        as simbolo_moneda,
        trim(nombre_impuesto)       as nombre_impuesto,
        tasa_impuesto,
        trim(zona_horaria)          as zona_horaria,
        fecha_actualizacion
    from brz_configuracion_pais
)
select *
from configuracion_pais