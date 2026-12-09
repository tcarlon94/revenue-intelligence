
SELECT
    COUNT(*) AS total_open_opportunities,
    COUNT(DISTINCT f.opportunity_id) AS unique_opportunities,
    COUNT(*) FILTER (
        WHERE p.sales_price IS NULL
    ) AS missing_product_prices,

    ROUND(SUM(p.sales_price), 2)
        AS estimated_open_pipeline_value

FROM main.fact_opportunities AS f

LEFT JOIN main.dim_products AS p
    ON f.product = p.product

WHERE f.is_open = 1;
