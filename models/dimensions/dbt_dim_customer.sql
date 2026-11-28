-- Select latest customer information

{{ config(
    materialized='table',
    schema='gold'
) }}

WITH ranked_customers AS (

    SELECT
        customer_id,
        customer_name,
        city,
        state,
        email,
        phone,

        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY
                batch_id DESC,
                transaction_date DESC,
                transaction_id DESC
        ) AS rn

    FROM {{ ref('stg_transactions') }}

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