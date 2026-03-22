-- stg_orders.sql
-- Staging model: raw orders from source system
-- This is the Bronze to Silver step
-- We clean, rename, and standardize the raw data here

with source as (

    select * from {{ source('luminize_raw', 'orders') }}

),

staged as (

    select
        -- identifiers
        order_id,
        asin,
        sku,

        -- dates
        cast(purchase_date as date)     as order_date,
        cast(last_updated_date as date) as updated_date,

        -- amounts
        cast(item_price as numeric)     as gross_revenue,
        cast(quantity as int64)         as units_sold,
        cast(item_price as numeric) * cast (quantity as int64) as total_revenue,

        -- status
        lower(order_status)             as order_status,
        lower(fulfillment_channel)      as fulfillment_channel,

        -- metadata
        current_timestamp()             as dbt_loaded_at

    from source

)

select * from staged