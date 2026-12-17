{{ config(
    materialized='table',
    alias='dim_sucursal',
    tags=['tienda']
) }}

-- import CTE
with slv_sucursales as (
    select * from {{ ref('slv_sv__sucursales') }}
),

slv_configuracion_pais as (
    select * from {{ ref('slv_sv__configuracion_pais') }}
),

-- logical CTE
-- configuracion_pais tiene una sola fila: el cross join no multiplica filas.
dim_sucursal as (
    select
        -- Llave incremental: un entero consecutivo ordenado por el id natural.
        row_number() over (order by s.id_sucursal) as sucursal_key,
        s.id_sucursal,
        s.codigo_sucursal,
        s.nombre,
        s.ciudad,
        s.departamento,
        s.fecha_apertura,
        s.es_activa,
        p.codigo_pais,
        p.nombre_pais,
        p.codigo_moneda
    from slv_sucursales s
    cross join slv_configuracion_pais p
)

select *
from dim_sucursal
