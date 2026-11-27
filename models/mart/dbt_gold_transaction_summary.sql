-- Calculate transaction type-wise banking KPIs

{{ config(
    materialized='table',
    schema='gold'
) }}

SELECT
    transaction_type,

    COUNT(*) AS total_transactions,

    SUM(transaction_amount) AS total_amount,

    SUM(transaction_fee) AS total_fee,

    SUM(net_transaction_value) AS total_net_value,

    SUM(
        CASE
            WHEN transaction_status = 'FAILED'
            THEN 1
            ELSE 0
        END
    ) AS failed_transactions

FROM {{ ref('stg_transactions') }}

GROUP BY transaction_type