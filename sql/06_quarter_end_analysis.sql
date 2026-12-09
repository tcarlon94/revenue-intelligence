
WITH quarterly_pattern AS (
    SELECT
        CASE
            WHEN EXTRACT(MONTH FROM close_date)
                IN (3, 6, 9, 12)
            THEN 'Quarter End'
            ELSE 'Other Months'
        END AS month_type,

        is_won,
        is_lost,
        close_value

    FROM main.fact_opportunities
    WHERE is_closed = 1
      AND close_date IS NOT NULL
)

SELECT
    month_type,
    COUNT(*) AS closed_deals,
    SUM(is_won) AS won_deals,
    SUM(is_lost) AS lost_deals,

    ROUND(
        100.0 * SUM(is_won) /
        NULLIF(COUNT(*), 0),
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

FROM quarterly_pattern
GROUP BY month_type;
