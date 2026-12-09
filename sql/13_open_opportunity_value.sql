
SELECT
    opportunity_id,
    sales_agent,
    f.product,
    deal_stage,
    account,
    sales_price,
    engage_date,

FROM main.fact_opportunities AS f
LEFT JOIN main.dim_products AS p
    ON f.product = p.product
WHERE f.is_open = 1
ORDER BY sales_price DESC
LIMIT 20;