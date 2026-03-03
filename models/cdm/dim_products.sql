{{ config(materialized='table') }}
select
  p.product_id,
  p.product_name,
  p.category,
  p.unit_price,
  p.is_active
from {{ ref('stg_products') }} p
