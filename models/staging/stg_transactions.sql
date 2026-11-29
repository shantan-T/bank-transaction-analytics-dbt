-- Create staging view from Silver

{{ config(materialized='view') }}

SELECT *
FROM {{ source('silver', 'transactions_cleaned') }}