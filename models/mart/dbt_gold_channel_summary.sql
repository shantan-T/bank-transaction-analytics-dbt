-- Calculate channel-wise banking KPIs

{{ config(
    materialized='table',
    schema='gold'
) }}

SELECT
    channel,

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
    ) AS failed_transactions,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN transaction_status = 'FAILED'
                THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS failure_rate_pct

FROM {{ ref('stg_transactions') }}

GROUP BY channel