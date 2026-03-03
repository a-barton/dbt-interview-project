{{ config(materialized='ephemeral') }}
select
    {{ to_date('date_day') }} as date,
    to_char(date_day, 'Dy') as dow
from {{ ref('date_range_day') }}
