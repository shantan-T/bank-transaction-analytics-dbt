{% snapshot customers_snapshot_demo %}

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

FROM {{ source(
    'snapshot_demo_source',
    'customer_snapshot_test_source'
) }}

{% endsnapshot %}