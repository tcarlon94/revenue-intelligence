
SELECT
    opportunity_id,
    m.product,
    f.deal_stage,
    m.estimated_value,
    ROUND(m.smoothed_product_win_rate * 100, 2)
        AS smoothed_win_rate_pct,
    m.value_weighted_priority,
    m.engagement_age_days,
    m.account_missing_flag

FROM main.mart_opportunity_prioritization AS m
LEFT JOIN fact_opportunities AS f
    USING (opportunity_id)

ORDER BY m.value_weighted_priority DESC
LIMIT 20;
