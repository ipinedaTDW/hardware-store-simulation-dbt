{{ config(
    materialized='table',
    alias='dim_cliente',
    tags=['clientes']
) }}

-- import CTE
with slv_clientes as (
    select * from {{ ref('slv_sv__clientes') }}
),

-- logical CTE
dim_cliente as (
    select
        -- Llave incremental: un entero consecutivo ordenado por el id natural.
        row_number() over (order by id_cliente) as cliente_key,
        id_cliente,
        nombre_cliente,
        tipo_cliente,
        tipo_documento_identidad,
        numero_documento,
        email,
        telefono,
        ciudad,
        fecha_registro,
        es_activo,
        tiene_email,
        tiene_telefono
    from slv_clientes
)

select *
from dim_cliente
