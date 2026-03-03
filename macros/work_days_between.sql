-- macros/work_days_between.sql

{% macro work_days_between(source_data_model, startdatecolumn, enddatecolumn, label) %}
-- this cte calculates the derived end date
with derived_end_dates as (
  select
    *,
    case when month_end < {{ enddatecolumn }} then month_end else {{ enddatecolumn }} end as derivedenddate
  from {{ source_data_model }}
)

-- join with the work days data and perform aggregation
select
  d.sitekey,
  d.month_end,
  sum(h."halcyon_work_day") - 1 as {{ label }}
from derived_end_dates d
left join {{ ref('stage_onsite_halcyon_work_days') }} h
  on h."date" between d.{{ startdatecolumn }} and d.derivedenddate
group by d.sitekey, d.month_end

{% endmacro %}
