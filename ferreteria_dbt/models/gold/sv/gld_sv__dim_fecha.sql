{{ config(
    materialized='table',
    alias='dim_fecha',
    tags=['calendario']
) }}

-- import CTE
-- Una fila por dia, generada por dbt_utils (la OLTP no tiene calendario).
-- El limite final no se incluye: 2027-01-01 deja el calendario hasta 2026-12-31.
with dias as (
    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('2025-01-01' as date)",
        end_date="cast('2027-01-01' as date)"
    ) }}
),

-- logical CTE
dim_fecha as (
    select
        year(date_day) * 10000 + month(date_day) * 100 + day(date_day)  as fecha_key,
        cast(date_day as date)                                          as fecha,
        year(date_day)                                                  as anio,
        quarter(date_day)                                               as trimestre,
        month(date_day)                                                 as mes,
        case month(date_day)
            when 1 then 'Enero'      when 2 then 'Febrero'    when 3 then 'Marzo'
            when 4 then 'Abril'      when 5 then 'Mayo'       when 6 then 'Junio'
            when 7 then 'Julio'      when 8 then 'Agosto'     when 9 then 'Septiembre'
            when 10 then 'Octubre'   when 11 then 'Noviembre' when 12 then 'Diciembre'
        end                                                             as nombre_mes,
        day(date_day)                                                   as dia,
        dayofweek(date_day)                                             as dia_semana,
        case dayofweek(date_day)
            when 0 then 'Domingo'    when 1 then 'Lunes'      when 2 then 'Martes'
            when 3 then 'Miercoles'  when 4 then 'Jueves'     when 5 then 'Viernes'
            when 6 then 'Sabado'
        end                                                             as nombre_dia,
        dayofweek(date_day) in (0, 6)                                   as es_fin_de_semana
    from dias
)

select *
from dim_fecha
