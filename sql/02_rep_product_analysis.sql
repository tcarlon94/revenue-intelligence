
SELECT
    sales_agent,
    product,
    COUNT(*) AS total_opportunities,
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

WHERE sales_agent IN (
    'Darcel Schlecht',
    'Vicki Laflamme',
    'Kary Hendrixson'
)

GROUP BY sales_agent, product

ORDER BY sales_agent, won_revenue DESC;
