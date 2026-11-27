-- Select latest customer information

{{ config(
    materialized='table',
    schema='gold'
) }}

WITH customer_source AS (

    {% if var('initial_snapshot', false) %}

        SELECT *
        FROM {{ source('silver', 'transactions_cleaned') }}
        VERSION AS OF 16

    {% else %}

        SELECT *
        FROM {{ ref('stg_transactions') }}

    {% endif %}
),

ranked_customers AS (

    SELECT
        customer_id,
        customer_name,
        city,
        state,
        email,
        phone,

        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY batch_id DESC,
                     transaction_date DESC,
                     transaction_id DESC
        ) AS rn

    FROM customer_source
)

SELECT
    customer_id,
    customer_name,
    city,
    state,
    email,
    phone

FROM ranked_customers

WHERE rn = 1