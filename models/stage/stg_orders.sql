{{ config(materialized='table') }}
select
  cast(bo.order_id as integer)     as order_id,
  cast(fo.order_id as integer)     as order_id,
  cast(bo.customer_id as integer)  as customer_id,
  cast(bo.order_date as timestamp) as order_ts,
  cast(dbo.ate_trunc('day', cast(order_date as timestamp)) as date) as order_date,
  upper(bo.order_status) as order_status ,

from {{ ref('base_orders') }} bo
left join {{ ref('fact_orders' )}} fo
  on bo.order_id = fo.order_id
