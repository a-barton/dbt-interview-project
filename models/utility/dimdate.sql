{{
    config(
        materialized='static',
        unique_key='dateid',
        on_schema_change = 'append_new_columns'
    )
}}

with
raw_generated_data as (
    {{ dbt_date.get_date_dimension("1960-07-01", "2099-12-31") }}
),

base_calculations as (
    select
        date_day,
        day_of_week_name,
        day_of_week,
        month_name,
        day_of_month,
        month_of_year,
        day_of_year,
        year_number,
        month_end_date,
        quarter_of_year,
        CAST(TO_CHAR(date_day, 'YYYYMMDD') as BIGINT) as dateid,
        CAST((((month_of_year + 5) % 12) + 1) as SMALLINT) as fiscalmonthno,
        case
            when month_of_year > 6
                then CAST((year_number + 1) as SMALLINT)
            else CAST(year_number as SMALLINT)
        end as fiscalyear,
        CEIL((day_of_year + (7 - day_of_week)) / 7)::integer as calendarweekno,
        case
            when month_of_year < 7
                then CAST(CEIL((((date_day::date - ((DATE_TRUNC('year', date_day) + INTERVAL '6 months') - INTERVAL '1 year')::date) + 1) + (7 - day_of_week)) / 7) as SMALLINT)
            else CAST(CEIL((((date_day::date - (DATE_TRUNC('year', date_day) + INTERVAL '6 months')::date) + 1) + (7 - day_of_week)) / 7) as SMALLINT)
        end as fiscalweekno,
        case
            when DATE_PART('week', date_day) = DATE_PART('week', DATE_TRUNC('year', date_day) + INTERVAL '6 months') and date_day < (DATE_TRUNC('year', date_day) + INTERVAL '6 months')
                then 1
            else
                CAST(CEIL((((date_day::date - (DATE_TRUNC('year', date_day) + INTERVAL '6 months')::date) + 1) + (7 - day_of_week)) / 7) as SMALLINT)
        end as reportingweekno
    from raw_generated_data
),

derived_calculations as (
    select
        *,
        CAST(((quarter_of_year + 1) % 4 + 1) as SMALLINT) as fiscalquarterno,
        case
            when month_of_year <= 6 then 1
            else 2
        end as calendarhalfno,
        case
            when fiscalmonthno <= 6 then 1
            else 2
        end as fiscalhalfno,
        case
            when reportingweekno < calendarweekno
                then year_number + 1
            else year_number
        end as reportingyearno,
        case
            when (fiscalyear >= 2003 and fiscalyear <= 2050 and (LPAD(month_of_year::text, 2, '0') || LPAD(day_of_month::text, 2, '0') != '0229')) or (fiscalyear = 2001 and fiscalmonthno = 7)
                then CAST(fiscalmonthno as VARCHAR(2))
            else ''
        end as rlmonth,
        case
            when (fiscalyear >= 2003 and fiscalyear <= 2050 and (LPAD(month_of_year::text, 2, '0') || LPAD(day_of_month::text, 2, '0') != '0229')) or (fiscalyear = 2001 and fiscalmonthno = 7)
                then CAST(fiscalyear as VARCHAR(4))
            else ''
        end as rlyear
    from base_calculations
)

select
    dateid,
    date_day as date,
    day_of_week_name as day,
    CAST(day_of_week as VARCHAR) as dayofweek,
    month_name as monthname,
    day_of_month as dayofmonth,
    CAST(month_of_year as SMALLINT) as calendarmonthno,
    fiscalmonthno,
    day_of_year as dayofyear,
    year_number as calendaryear,
    fiscalyear,
    CAST(DATE_PART('day', month_end_date) as SMALLINT) as daysinmonth,
    CAST((year_number - 1900) || LPAD(day_of_year::text, 3, '0') as INTEGER) as juliandate,
    CAST(TO_CHAR(date_day, 'YYYYMM') as INTEGER) as monthid,
    CAST(TO_CHAR(date_day - INTERVAL '11 months', 'YYYYMM') as INTEGER) as matstartmonthid,
    calendarweekno,
    fiscalweekno,
    reportingweekno,
    quarter_of_year as calendarquarterno,
    fiscalquarterno,
    calendarhalfno,
    fiscalhalfno,
    reportingyearno,
    rlmonth,
    rlyear,
    case
        when rlmonth != '' and rlyear != ''
            then CAST(rlyear || LPAD(rlmonth, 2, '0') as INTEGER)
        else 0
    end as rlmonthid,
    case
        when (date_day = month_end_date) and (fiscalyear >= 2003 and fiscalyear <= 2050)
            then 'Y'
        else 'N'
    end as rliseom,
    case
        when (date_day = month_end_date) or (day_of_week = 7)
            then 'Y'
        else NULL
    end as archiveflag

from derived_calculations
union all
select
    '0' as dateid,
    '1900-01-01' as date,
    'UNK' as day,
    '0' as dayofweek,
    'UNK' as monthname,
    '0' as dayofmonth,
    '0' as calendarmonthno,
    '0' as fiscalmonthno,
    '0' as dayofyear,
    '1900' as calendaryear,
    '1900' as fiscalyear,
    '0' as daysinmonth,
    '0' as juliandate,
    '0' as monthid,
    '0' as matstartmonthid,
    '0' as calendarweekno,
    '0' as fiscalweekno,
    '0' as reportingweekno,
    '0' as calendarquarterno,
    '0' as fiscalquarterno,
    '0' as calendarhalfno,
    '0' as fiscalhalfno,
    '1900' as reportingyearno,
    '' as rlmonth,
    '' as rlyear,
    '0' as rlmonthid,
    'N' as rliseom,
    'N' as archiveflag
