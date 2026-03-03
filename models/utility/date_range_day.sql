{{ config(materialized='ephemeral') }}
{{ dbt_utils.date_spine(
    datepart="day",
    start_date="cast('2014-01-01' as date)",
    end_date="cast(current_date as date)"
   )
}}
