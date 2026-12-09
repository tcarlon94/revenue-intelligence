
{{ config(materialized='table') }}

WITH opportunities AS (

    SELECT *
    FROM {{ ref('stg_sales_pipeline') }}

)

SELECT
    opportunity_id,

    -- Dimension references
    account,
    product,
    sales_agent,

    -- Descriptive attributes
    deal_stage,
    engage_date,
    close_date,

    -- Measures
    close_value,

    -- Useful flags for downstream analysis
    CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END
        AS is_won,

    CASE WHEN deal_stage = 'Lost' THEN 1 ELSE 0 END
        AS is_lost,

    CASE WHEN deal_stage IN ('Won', 'Lost') THEN 1 ELSE 0 END
        AS is_closed,

    CASE
        WHEN deal_stage IN ('Prospecting', 'Engaging') THEN 1
        ELSE 0
    END AS is_open

FROM opportunities
