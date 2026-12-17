{{ config(
    materialized='table',
    alias='dim_producto',
    tags=['catalogo']
) }}

-- import CTE
with slv_productos as (
    select * from {{ ref('slv_sv__productos') }}
),

slv_categorias as (
    select * from {{ ref('slv_sv__categorias') }}
),

slv_marcas as (
    select * from {{ ref('slv_sv__marcas') }}
),

-- logical CTE
dim_producto as (
    select
        -- Llave incremental: un entero consecutivo ordenado por el id natural.
        row_number() over (order by p.id_producto) as producto_key,
        p.id_producto,
        p.sku,
        p.nombre                          as producto,
        p.unidad_medida,
        c.categoria_nivel_1,
        c.categoria_nivel_2,
        -- id_marca = -1 significa "sin marca" (se asigno en silver)
        coalesce(m.nombre, 'Sin marca')   as marca,
        p.costo_unitario,
        p.precio_lista,
        p.es_precio_bajo_costo,
        p.es_activo
    from slv_productos p
    left join slv_categorias c on c.id_categoria = p.id_categoria
    left join slv_marcas m     on m.id_marca = p.id_marca
)

select *
from dim_producto
