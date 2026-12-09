
{{ config(materialized='table') }}

WITH products AS (

    SELECT *
    FROM {{ ref('stg_products') }}

)

SELECT
    product,
    series,
    sales_price
FROM products
