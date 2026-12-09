
{{ config(materialized='table') }}

WITH rep_performance AS (

    SELECT
        f.opportunity_id,
        f.sales_agent,
        r.manager,
        r.regional_office,
        f.is_won,
        f.is_lost,
        f.is_open,
        f.close_value

    FROM {{ ref('fact_opportunities') }} AS f

    LEFT JOIN {{ ref('dim_sales_reps') }} AS r
        ON f.sales_agent = r.sales_agent

),

aggregated AS (

    SELECT
        sales_agent,
        manager,
        regional_office,

        COUNT(*) AS total_opportunities,
        SUM(is_won) AS won_deals,
        SUM(is_lost) AS lost_deals,
        SUM(is_open) AS open_deals,

        SUM(
            CASE
                WHEN is_won = 1 THEN close_value
                ELSE 0
            END
        ) AS won_revenue

    FROM rep_performance

    GROUP BY
        sales_agent,
        manager,
        regional_office
)

SELECT
    *,
    ROUND(
        100.0 * won_deals /
        NULLIF(won_deals + lost_deals, 0),
        2
    ) AS win_rate,

    ROUND(
        won_revenue / NULLIF(won_deals, 0),
        2
    ) AS avg_won_deal_size
    
FROM aggregated
