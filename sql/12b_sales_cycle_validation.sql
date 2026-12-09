
SELECT
    COUNT(*) AS total_closed_deals,

    COUNT(*) FILTER (
        WHERE engage_date IS NULL
           OR close_date IS NULL
    ) AS missing_dates,

    COUNT(*) FILTER (
        WHERE engage_date IS NOT NULL
          AND close_date IS NOT NULL
          AND close_date < engage_date
    ) AS invalid_date_order,

    COUNT(*) FILTER (
        WHERE engage_date IS NOT NULL
          AND close_date IS NOT NULL
          AND close_date >= engage_date
    ) AS valid_sales_cycles

FROM main.fact_opportunities

WHERE is_closed = 1;
