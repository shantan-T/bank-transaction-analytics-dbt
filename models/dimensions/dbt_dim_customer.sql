-- Create customer dimension with latest customer details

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
            ORDER BY transaction_date DESC,
                     transaction_id DESC
        ) AS row_num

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

WHERE row_num = 1