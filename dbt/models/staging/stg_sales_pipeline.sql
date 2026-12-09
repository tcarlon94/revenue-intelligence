WITH source AS (
    SELECT *
    FROM {{ source('crm', 'sales_pipeline') }}
),
---Cleaned data to standardize product names and prepare for further analysis
cleaned AS (
    SELECT
        opportunity_id,
        sales_agent,
        account,
        CASE
            WHEN product = 'GTXPro' THEN 'GTX Pro'
            ELSE product
        END AS product,
        deal_stage,
        engage_date,
        close_date,
        close_value
    FROM source
)

SELECT *
FROM cleaned
