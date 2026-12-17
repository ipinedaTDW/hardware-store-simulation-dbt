{{ config(
    materialized='table',
    alias='empleados',
    tags=['tienda']
) }}
-- import CTE
with brz_empleados as (
    select * from {{ ref('brz_sv__empleados') }}
),
-- logical CTE
empleados as (
    select
        id_empleado,
        id_sucursal,
        upper(trim(codigo_empleado))    as codigo_empleado,
        initcap(trim(nombres))          as nombres,
        initcap(trim(apellidos))        as apellidos,
        upper(trim(cargo))              as cargo,
        lower(nullif(trim(email), ''))  as email,
        fecha_contratacion,
        activo                          as es_activo,
        fecha_creacion,
        fecha_actualizacion
    from brz_empleados
),
empleados_parametros as (
    select
        *,
        nombres || ' ' || apellidos     as nombre_completo,
        email is not null               as tiene_email
    from empleados
)
select *
from empleados_parametros
