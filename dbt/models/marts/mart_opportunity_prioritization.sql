
{{ config(materialized='table') }}

WITH product_performance AS (

    SELECT
        product,
        SUM(is_won) AS won_deals,
        SUM(is_closed) AS closed_deals,

        (
            SUM(is_won) + 100.0 * (
                SELECT
                    SUM(is_won) * 1.0 /
                    NULLIF(SUM(is_closed), 0)
                FROM {{ ref('fact_opportunities') }}
            )
        )
        / NULLIF(SUM(is_closed) + 100, 0)
            AS smoothed_product_win_rate

    FROM {{ ref('fact_opportunities') }}
    GROUP BY product

),

opportunity_scoring AS (

    SELECT
        f.opportunity_id,
        f.sales_agent,
        f.account,
        f.product,
        f.deal_stage,

        d.sales_price AS estimated_value,

        p.won_deals * 1.0 /
            NULLIF(p.closed_deals, 0)
            AS historical_product_win_rate,

        p.closed_deals AS historical_closed_deals,

        p.smoothed_product_win_rate,

        CASE
            WHEN f.deal_stage = 'Engaging'
                 AND f.engage_date IS NOT NULL
            THEN DATE_DIFF(
                'day',
                f.engage_date,
                DATE '2017-12-31'
            )
            ELSE NULL
        END AS engagement_age_days,

        CASE
            WHEN f.account IS NULL THEN 1
            ELSE 0
        END AS account_missing_flag,

        ROUND(
            d.sales_price * p.smoothed_product_win_rate,
            2
        ) AS value_weighted_priority

    FROM {{ ref('fact_opportunities') }} AS f

    LEFT JOIN {{ ref('dim_products') }} AS d
        ON f.product = d.product

    LEFT JOIN product_performance AS p
        ON f.product = p.product

    WHERE f.is_open = 1

)

SELECT
    *,

    CASE
        WHEN deal_stage = 'Engaging'
             AND engagement_age_days > 138
        THEN 'Review Aging'

        WHEN account_missing_flag = 1
        THEN 'Complete Account Data'

        ELSE 'Standard Review'
    END AS review_priority

FROM opportunity_scoring
