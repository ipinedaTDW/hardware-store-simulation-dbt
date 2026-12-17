{{ config(
    materialized='table',
    alias='pagos',
    tags=['pagos']
) }}
-- import CTE
with brz_pagos as (
    select * from {{ ref('brz_sv__pagos') }}
),
-- logical CTE
pagos as (
    select
        id_pago,
        id_venta,
        id_metodo_pago,
        monto,
        nullif(trim(referencia), '')    as referencia,
        fecha_pago,
        fecha_creacion,
        fecha_actualizacion
    from brz_pagos
)
select *
from pagos
