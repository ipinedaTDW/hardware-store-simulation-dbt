{{ config(
    materialized='table',
    alias='dim_empleado',
    tags=['tienda']
) }}

-- import CTE
with slv_empleados as (
    select * from {{ ref('slv_sv__empleados') }}
),

slv_sucursales as (
    select * from {{ ref('slv_sv__sucursales') }}
),

-- logical CTE
dim_empleado as (
    select
        -- Llave incremental: un entero consecutivo ordenado por el id natural.
        row_number() over (order by e.id_empleado) as empleado_key,
        e.id_empleado,
        e.codigo_empleado,
        e.nombre_completo,
        e.cargo,
        e.email,
        e.fecha_contratacion,
        e.es_activo,
        s.nombre                          as sucursal
    from slv_empleados e
    left join slv_sucursales s on s.id_sucursal = e.id_sucursal
)

select *
from dim_empleado
