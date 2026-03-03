{{ config(materialized='table') }}
select
    DATE_TRUNC('day', NOW() AT TIME ZONE 'UTC' AT TIME ZONE 'Australia/Sydney')::date - 1 as DATE,
    cast(to_char(DATE_TRUNC('day', NOW() AT TIME ZONE 'UTC' AT TIME ZONE 'Australia/Sydney')::date - 1, 'YYYYMMDD') as BIGINT) as DATEID,
    'Y' as LATESTSNAPSHOTFLAG
