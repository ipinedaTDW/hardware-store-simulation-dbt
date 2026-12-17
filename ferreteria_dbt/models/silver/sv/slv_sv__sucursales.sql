{{
  config(
    materialized = 'table',
    alias='sucursales',
    tags=['tienda']
    )
}}


with brz_sucursales as (
select * from {{ ref('brz_sv__sucursales') }}
),

sucursales as (
    select
         id_sucursal,
        upper(trim(codigo_sucursal))  as codigo_sucursal,
        trim(nombre)                  as nombre,
        initcap(trim(ciudad))         as ciudad,
        initcap(trim(departamento))   as departamento,
        trim(direccion)               as direccion,
        nullif(trim(telefono), '')    as telefono,
        fecha_apertura,
        activa                        as es_activa,
        fecha_creacion,
        fecha_actualizacion

    from brz_sucursales

)
select *
 from sucursales