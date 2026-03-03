
with filtered as (
  select *
  from {{ ref('fact_orders') }}
  where order_status <> 'CANCELLED'
),
agg as (
  select
    customer_id,
    date_trunc('month', order_date)::date as month_start,
    count(distinct order_id) as orders_count,
    sum(quantity)            as items_count,
    sum(line_total)          as revenue
  from filtered
  group by 1,2
)
select
  a.customer_id,
  dc.full_name,
  a.month_start,
  a.orders_count,
  a.items_count,
  a.revenue::numeric(14,2) as revenue
from agg a
join {{ ref('dim_customers') }} dc using (customer_id)
order by a.month_start, a.customer_id
