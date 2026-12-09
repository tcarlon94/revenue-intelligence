SELECT
    deal_stage,
    COUNT(*) AS opportunity_count,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (),
        2
    ) AS pct_of_total,

    SUM(close_value) AS total_close_value

FROM raw.sales_pipeline

GROUP BY deal_stage
ORDER BY opportunity_count DESC;



WITH rep_performance AS (
    SELECT
        sales_agent,
        SUM(CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END)
            AS total_won_deals,
        SUM(CASE WHEN deal_stage = 'Lost' THEN 1 ELSE 0 END)
            AS total_lost_deals,
        SUM(CASE WHEN deal_stage = 'Won' THEN close_value ELSE 0 END) AS won_revenue
    FROM raw.sales_pipeline
    GROUP BY sales_agent
)

SELECT
    sales_agent,
    total_won_deals + total_lost_deals AS closed_deals,
    total_won_deals,
    total_lost_deals,
    ROUND(
        100.0 * total_won_deals /
        NULLIF(total_won_deals + total_lost_deals, 0),
        2
    ) AS win_rate,
    won_revenue,
    ROUND(
        won_revenue / NULLIF(total_won_deals, 0),
        2
    ) AS avg_won_deal_size
FROM rep_performance
ORDER BY won_revenue DESC;


SELECT
    COUNT(*) AS total_opportunities,
    SUM(is_won) AS won_deals,
    SUM(is_lost) AS lost_deals,
    SUM(is_open) AS open_deals,
    ROUND(SUM(close_value), 2) AS won_revenue
FROM main.fact_opportunities;


SELECT
    sales_agent,
    manager,
    regional_office,
    total_opportunities,
    won_deals,
    lost_deals,
    open_deals,
    win_rate,
    won_revenue,
    avg_won_deal_size
FROM main.mart_rep_performance
ORDER BY won_revenue DESC
LIMIT 5;


SELECT
    SUM(total_opportunities) AS opportunities,
    SUM(won_deals) AS won,
    SUM(lost_deals) AS lost,
    SUM(open_deals) AS open,
    SUM(won_revenue) AS revenue
FROM main.mart_rep_performance;
