{{ config(materialized='table') }}


select
  cast(customer_id as integer) as customer_id,
  initcap(first_name) as first_name,
  initcap(last_name)  as last_name,
  lower(email)        as email,
  cast(created_at as timestamp) as created_ts
from {{ ref('base_customers') }}
