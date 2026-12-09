
WITH source AS (
    SELECT *
    FROM {{ source('crm', 'products') }}
)

SELECT
    product,
    series,
    sales_price
FROM source
