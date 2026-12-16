{{
  config(
    materialized = 'table',
    alias='configuracion_pais',
    tags=['tienda']
    )
}}

-- Broze: en esta parte solo copio directo de la OLTP 

select  *,
    'SV' as _pais,
    current_timestamp as _cargado_en
from {{ source('oltp_sv', 'configuracion_pais') }}