{{ config(materialized='ephemeral') }}
with date_range as (
    select
        case
            when extract(month from current_date) > 6
                then extract(year from current_date) + 1
            else extract(year from current_date)
        end as finyear,
        --date(extract(year from current_date) + 1, 6, 30) as enddate
        to_date(
            concat(
                cast(
                    extract(year from current_date) + 2 as varchar(8)
                ), '-06-30'
            ), 'yyyy-mm-dd'
        ) as enddate
)
select
    cast(date_day as date) as date_day,
    to_char(date_day, 'dy') as dow
from (
    {{ dbt_utils.date_spine (
        datepart="day",
        start_date="cast('2014-01-01' as date)",
        end_date="cast('2999-01-01' as date)"
    ) }}
)
where date_day <= (select enddate from date_range)
