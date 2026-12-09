
SELECT
    product,
    COUNT(*) AS open_opportunities,

    ROUND(
        MAX(historical_product_win_rate) * 100,
        2
    ) AS historical_win_rate_pct,

    ROUND(
        MAX(smoothed_product_win_rate) * 100,
        2
    ) AS smoothed_win_rate_pct,

    MAX(estimated_value) AS product_price,

    MAX(value_weighted_priority) AS priority_score

FROM main.mart_opportunity_prioritization

GROUP BY product

ORDER BY priority_score DESC;
