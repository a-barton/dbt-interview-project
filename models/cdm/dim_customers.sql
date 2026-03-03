{{ config(materialized='table') }}
select
  c.customer_id,
  c.first_name,
  c.last_name,
  (c.first_name || ' ' || c.last_name) as full_name,
  c.email,
  c.created_ts::date as customer_since
from {{ ref('stg_customers') }} c
