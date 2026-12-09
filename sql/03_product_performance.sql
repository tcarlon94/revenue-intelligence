
WITH product_performance AS (
    SELECT
        product,
        COUNT(*) AS total_opportunities,
        SUM(is_won) AS won_deals,
        SUM(is_lost) AS lost_deals,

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
    GROUP BY product
)

SELECT
    *,
    ROUND(
        100.0 * won_revenue /
        NULLIF(SUM(won_revenue) OVER (), 0),
        2
    ) AS revenue_share_pct

FROM product_performance
ORDER BY won_revenue DESC;
