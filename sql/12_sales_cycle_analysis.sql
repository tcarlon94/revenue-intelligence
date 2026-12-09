
WITH sales_cycle AS (

    SELECT
        opportunity_id,
        deal_stage,

        DATE_DIFF(
            'day',
            engage_date,
            close_date
        ) AS sales_cycle_days

    FROM main.fact_opportunities

    WHERE is_closed = 1
      AND engage_date IS NOT NULL
      AND close_date IS NOT NULL
      AND close_date >= engage_date

)

SELECT
    deal_stage,
    COUNT(*) AS closed_opportunities,
    ROUND(
        AVG(sales_cycle_days),
        2
    ) AS avg_sales_cycle_days,

    MEDIAN(sales_cycle_days) AS median_sales_cycle_days,
    MIN(sales_cycle_days) AS min_sales_cycle_days,
    MAX(sales_cycle_days) AS max_sales_cycle_days,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE sales_cycle_days > 90
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS pct_over_90_days

FROM sales_cycle
GROUP BY deal_stage
ORDER BY deal_stage;

