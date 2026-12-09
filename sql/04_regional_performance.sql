
WITH region_performance AS (
    SELECT
        regional_office,
        COUNT(*) AS total_opportunities,
        SUM(is_won) AS won_deals,
        SUM(is_lost) AS lost_deals,
        SUM(is_open) AS open_deals,

        ROUND(
            100.0 * SUM(is_won) /
            NULLIF(SUM(is_won) + SUM(is_lost), 0),
            2
        ) AS win_rate,

        SUM(
            CASE
                WHEN is_won = 1 THEN close_value
                ELSE 0
            END
        ) AS won_revenue,

        ROUND(
            AVG(
                CASE
                    WHEN is_won = 1 THEN close_value
                END
            ),
            2
        ) AS avg_won_deal_size

    FROM main.fact_opportunities
    INNER JOIN main.dim_sales_reps
        ON fact_opportunities.sales_agent = dim_sales_reps.sales_agent

    WHERE regional_office IS NOT NULL
    GROUP BY regional_office
)

SELECT
    *,
    ROUND(
        100.0 * won_revenue /
        NULLIF(SUM(won_revenue) OVER (), 0),
        2
    ) AS revenue_share_pct

FROM region_performance
ORDER BY won_revenue DESC;