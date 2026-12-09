
SELECT 
    f.product,
    SUM(is_won) AS historical_won_deals,
    SUM(is_closed) AS historical_closed_deals,
    SUM(is_won) / NULLIF(SUM(is_closed), 0) AS historical_win_rate,
    sales_price,
    sales_price * 
        (SUM(is_won) / NULLIF(SUM(is_closed), 0)
        ) AS value_weighted_score,
    SUM(is_open) AS open_opportunities

FROM main.fact_opportunities AS f
LEFT JOIN main.dim_products AS p
    ON f.product = p.product
GROUP BY f.product, sales_price
ORDER BY value_weighted_score DESC;