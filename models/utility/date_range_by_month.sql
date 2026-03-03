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
    cast(date_month as date) as month_start,
    cast((date_month + INTERVAL '1 month')::date - 1 as date) as month_end
from (
    {{ dbt_utils.date_spine(
        datepart="month",
        start_date="cast('2014-01-01' as date)",
        end_date="cast('2999-01-01' as date)"
    ) }}
)
where date_month <= (select enddate from date_range)
