-- Perform incremental MERGE for banking transactions

{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='transaction_id',
    schema='gold'
) }}

SELECT
    transaction_id,
    transaction_date,
    customer_id,
    account_id,
    transaction_type,
    channel,
    city,
    transaction_amount,
    transaction_fee,
    net_transaction_value

FROM {{ ref('stg_transactions') }}

{% if is_incremental() %}

WHERE batch_id = 'BATCH_002'

{% endif %}
