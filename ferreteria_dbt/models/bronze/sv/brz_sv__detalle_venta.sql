{{
  config(
    materialized = 'table',
    alias='detalle_venta',
    tags=['ventas']
    )
}}
-- Bronze: en esta parte solo copio directo de la OLTP 
select  *,
    'SV' as _pais,
    current_timestamp as _cargado_en
from {{ source('oltp_sv', 'detalle_venta') }}