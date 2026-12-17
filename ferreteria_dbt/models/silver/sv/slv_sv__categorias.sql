{{ config(
    materialized='table',
    alias='categorias',
    tags=['catalogo']
) }}
-- import CTE
with brz_categorias as (
    select * from {{ ref('brz_sv__categorias') }}
),
-- logical CTE
categorias as (
    select
        id_categoria,
        id_categoria_padre,
        trim(nombre)    as nombre,
        activa          as es_activa
    from brz_categorias
),
-- Jerarquia: se une la tabla consigo misma por id_categoria_padre.
categorias_jerarquia as (
    select
        hija.*,
        case when hija.id_categoria_padre is null then 1 else 2 end as nivel,
        coalesce(padre.nombre, hija.nombre)                         as categoria_nivel_1,
        case when hija.id_categoria_padre is not null then hija.nombre end as categoria_nivel_2
    from categorias as hija
    left join categorias as padre
        on hija.id_categoria_padre = padre.id_categoria
)
select *
from categorias_jerarquia
