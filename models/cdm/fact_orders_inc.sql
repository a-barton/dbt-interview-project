{{ config(
    materialized = 'incremental',
    unique_key   = 'order_item_id',
    on_schema_change = 'sync_all_columns',
    tags = ['incremental'],
    sort = ['order_date', 'order_item_id'],
    dist = 'order_id'
) }}

with source as (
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
    join {{ ref('stg_orders') }} o  on oi.order_id = o.order_id
),

filtered AS (
    SELECT
        order_item_id,
        order_id,
        customer_id,
        product_id,
        order_ts,
        order_date,
        order_status,
        quantity,
        unit_price,
        line_total
    FROM
        source

{% if is_incremental() %}
WHERE
    order_ts >= (
        SELECT
            COALESCE(MAX(order_ts), TIMESTAMP '1900-01-01')
        FROM
            {{ this }})
        {% endif %}
    )
SELECT
    order_item_id,
    order_id,
    customer_id,
    product_id,
    order_ts,
    order_date,
    order_status,
    quantity,
    unit_price,
    line_total
FROM
    filtered
