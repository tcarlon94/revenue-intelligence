
WITH closing_patterns AS (
    SELECT
        opportunity_id,
        close_date,
        is_won,
        is_lost,

        CASE
            WHEN EXTRACT(MONTH FROM close_date)
                IN (3, 6, 9, 12)
            THEN 'Quarter End'
            ELSE 'Other Months'
        END AS month_type,

        CASE
            WHEN CAST(close_date AS DATE) >=
                CAST(
                    DATE_TRUNC('month', close_date)
                    + INTERVAL '1 month'
                    - INTERVAL '7 days'
                    AS DATE
                )
            THEN 'Final 7 Days'
            ELSE 'Earlier Days'
        END AS month_period

    FROM main.fact_opportunities
    WHERE is_closed = 1
      AND close_date IS NOT NULL
)

SELECT
    month_type,
    month_period,

    COUNT(*) AS closed_deals,
    SUM(is_won) AS won_deals,
    SUM(is_lost) AS lost_deals,

    ROUND(
        100.0 * SUM(is_won) /
        NULLIF(COUNT(*), 0),
        2
    ) AS win_rate

FROM closing_patterns

GROUP BY
    month_type,
    month_period

ORDER BY
    month_type,
    month_period;
