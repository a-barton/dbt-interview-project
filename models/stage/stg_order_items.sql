{{ config(materialized='table') }}
select
  cast(order_item_id as integer) as order_item_id,
  cast(order_id as integer)      as order_id,
  cast(product_id as integer)    as product_id,
  cast(quantity as integer)      as quantity,
  cast(unit_price as numeric(12,2)) as unit_price,
  (cast(quantity as numeric(12,2)) * cast(unit_price as numeric(12,2)))::numeric(14,2) as line_total
from {{ ref('base_order_items') }}
