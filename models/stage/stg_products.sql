{{ config(materialized='table') }}
select
  cast(product_id as integer)   as product_id,
  product_name,
  category,
  cast(unit_price as numeric(12,2)) as unit_price,
  cast(is_active as boolean)    as is_active
from {{ ref('base_products') }}