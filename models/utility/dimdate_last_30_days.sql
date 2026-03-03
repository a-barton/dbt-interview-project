{{
    config(
        materialized='static',
        unique_key='dateid',
        on_schema_change = 'append_new_columns'
    )
}}
select
    DATE,
    cast(to_char(DATE, 'YYYYMMDD') as BIGINT) as DATEID,
    'Y' as ARCHIVEFLAG
from {{ ref('dimdate') }}
where
    DATE_TRUNC('day', NOW() AT TIME ZONE 'UTC' AT TIME ZONE 'Australia/Sydney')::date > DATE
    and DATE >= (DATE_TRUNC('day', NOW() AT TIME ZONE 'UTC' AT TIME ZONE 'Australia/Sydney')::date - INTERVAL '30 days')::date
