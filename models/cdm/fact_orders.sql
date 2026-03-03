{{ config(materialized='table') }}
-- Fact at the order-line grain
select
  oi.order_item_id,
  oi.order_id,
  o.customer_id,
  oi.product_id,
  o.order_ts,
  o.order_date,
  o.order_status,
  oi.quantity,
  oi.unit_price,
  oi.line_total
from {{ ref('stg_order_items') }} oi
join {{ ref('stg_orders') }} o on oi.order_id = o.order_id
