
WITH monthly_rev AS(
    SELECT
        DATE_TRUNC('month', close_date) AS close_month,
        SUM(is_closed) AS closed_opportunities,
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
        AVG(
            CASE
                WHEN is_won = 1 THEN close_value
                ELSE NULL
            END
        ) AS avg_won_deal_size

FROM main.fact_opportunities
WHERE is_closed = 1 AND close_date IS NOT NULL
GROUP BY close_month
ORDER BY close_month
)

SELECT
    *,
    LAG(won_revenue) OVER (ORDER BY close_month) AS prev_month_revenue,
    won_revenue - LAG(won_revenue) OVER (ORDER BY close_month) AS revenue_growth,
    ROUND(
        100.0 * (won_revenue - LAG(won_revenue) OVER (ORDER BY close_month)) /
        NULLIF(LAG(won_revenue) OVER (ORDER BY close_month), 0),
        2
    ) AS revenue_growth_pct

FROM monthly_rev;