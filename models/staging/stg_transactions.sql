-- Read cleaned transactions from Silver layer

{{ config(materialized='view') }}

SELECT *

FROM {{ source('silver', 'transactions_cleaned') }}