{{ config(
    materialized='table',
    alias='clientes',
    tags=['clientes']
) }}

-- import CTE
with brz_clientes as (
    select * from {{ ref('brz_sv__clientes') }}
),

-- logical CTE
cliente as (
    select
        id_cliente,
        upper(trim(tipo_cliente))                as tipo_cliente,
        initcap(trim(nombres))                   as nombres,
        initcap(trim(apellidos))                 as apellidos,
        trim(razon_social)                       as razon_social,
        upper(trim(tipo_documento_identidad))    as tipo_documento_identidad,
        trim(numero_documento)                   as numero_documento,
        lower(nullif(trim(email), ''))           as email,
        nullif(trim(telefono), '')               as telefono,
        trim(direccion)                          as direccion,
        initcap(trim(ciudad))                    as ciudad,
        fecha_registro,
        activo                                   as es_activo,
        fecha_creacion,
        fecha_actualizacion
        

    from brz_clientes
),

cliente_parametros as (
    select
        *,
        case
            when tipo_cliente = 'EMPRESA' then razon_social
            else nombres || ' ' || apellidos
        end                       as nombre_cliente,
        email is not null         as tiene_email,
        telefono is not null      as tiene_telefono
    from cliente
)

-- Un mismo documento no puede ser dos clientes: se conserva el de menor id.
select *
from cliente_parametros
qualify row_number() over (
    partition by numero_documento
    order by id_cliente
) = 1