{% snapshot customers_snapshot %}

-- Track customer city changes using SCD Type 2

{{
    config(
        target_schema='snapshot',
        unique_key='customer_id',
        strategy='check',
        check_cols=['city']
    )
}}

SELECT
    customer_id,
    customer_name,
    city,
    state,
    email,
    phone

FROM {{ ref('dbt_dim_customer') }}

{% endsnapshot %}