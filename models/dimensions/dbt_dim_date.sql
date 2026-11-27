-- Create date dimension for time-based analysis

{{ config(
    materialized='table',
    schema='gold'
) }}

SELECT DISTINCT
    transaction_date,

    YEAR(transaction_date) AS year,

    MONTH(transaction_date) AS month,

    DAY(transaction_date) AS day,

    QUARTER(transaction_date) AS quarter

FROM {{ ref('stg_transactions') }}