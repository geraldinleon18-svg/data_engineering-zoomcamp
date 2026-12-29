{{config(
    materialized='view')}}

with trip_data as (
    select *, row_number() over (partition by vendorid, lpep_pickup_datetime
    order by lpep_dropoff_datetime desc nulls last) as rn from {{ source('raw', 'green_tripdata') }}
    where vendorid is not null
)

select
        {{dbt_utils.generate_surrogate_key(['vendorid', 'lpep_pickup_datetime']) }} as trip_id,
        cast(vendorid as integer) as vendor_id,
        {{ safe_cast('ratecodeid', 'integer') }} as rate_code_id,
        cast(pulocationid as integer) as pickup_location_id,
        cast(dolocationid as integer) as dropoff_location_id,
        cast(lpep_pickup_datetime as timestamp) as pickup_datetime,  
        cast(lpep_dropoff_datetime as timestamp) as dropoff_datetime,
        cast(store_and_fwd_flag as string) as store_and_fwd_flag,
        cast(passenger_count as integer) as passenger_count,
        cast(trip_distance as numeric) as trip_distance,
        {{ safe_cast('trip_type', 'integer') }} as trip_type,
        cast(fare_amount as numeric) as fare_amount,
        cast(extra as numeric) as extra,
        cast(mta_tax as numeric) as mta_tax,
        cast(tip_amount as numeric) as tip_amount,
        cast(tolls_amount as numeric) as tolls_amount,
        cast(ehail_fee as numeric) as ehail_fee,
        cast(improvement_surcharge as numeric) as improvement_surcharge,
        cast(total_amount as numeric) as total_amount,
        {{ safe_cast('payment_type', 'integer') }} as payment_type,
        {{ get_payment_type_description('payment_type') }} as payment_type_description
    from trip_data
    where rn = 1


{% if var('is_test_run', default=true) %}
    limit 100
{% endif %}

