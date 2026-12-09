
WITH region_quarter AS (
    SELECT
        r.regional_office,

        CASE
            WHEN EXTRACT(MONTH FROM f.close_date)
                IN (3, 6, 9, 12)
            THEN 'Quarter End'
            ELSE 'Other Months'
        END AS month_type,

        f.is_won,
        f.is_lost,
        f.close_value

    FROM main.fact_opportunities AS f

    LEFT JOIN main.dim_sales_reps AS r
        ON f.sales_agent = r.sales_agent

    WHERE f.is_closed = 1
      AND f.close_date IS NOT NULL
)

SELECT
    regional_office,
    month_type,
    COUNT(*) AS closed_deals,
    SUM(is_won) AS won_deals,
    SUM(is_lost) AS lost_deals,

    ROUND(
        100.0 * SUM(is_won) /
        NULLIF(COUNT(*), 0),
        2
    ) AS win_rate

FROM region_quarter
GROUP BY
    regional_office,
    month_type

ORDER BY
    regional_office,
    month_type;
