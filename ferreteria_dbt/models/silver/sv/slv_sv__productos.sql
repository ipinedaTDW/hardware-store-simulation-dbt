{{ config(
    materialized='table',
    alias='productos',
    tags=['catalogo']
) }}
-- import CTE
with brz_productos as (
    select * from {{ ref('brz_sv__productos') }}
),
-- logical CTE
productos as (
    select
        id_producto,
        upper(trim(sku))                        as sku,
        -- Si el nombre llega todo en mayuscula se pasa a formato de titulo.
        case
            when trim(nombre) = upper(trim(nombre)) then initcap(trim(nombre))
            else trim(nombre)
        end                                     as nombre,
        nullif(trim(descripcion), '')           as descripcion,
        id_categoria,
        coalesce(id_marca, -1)                  as id_marca,
        id_proveedor,
        trim(unidad_medida)                     as unidad_medida,
        costo_unitario,
        precio_lista,
        activo                                  as es_activo,
        fecha_creacion,
        fecha_actualizacion
    from brz_productos
),
productos_parametros as (
    select
        *,
        -- Solo se marca; el precio no se corrige.
        coalesce(precio_lista < costo_unitario, false) as es_precio_bajo_costo
    from productos
)
select *
from productos_parametros
