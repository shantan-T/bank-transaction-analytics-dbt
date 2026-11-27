-- Create channel dimension with unique banking channels

{{ config(
    materialized='table',
    schema='gold'
) }}

SELECT DISTINCT
    channel

FROM {{ ref('stg_transactions') }}