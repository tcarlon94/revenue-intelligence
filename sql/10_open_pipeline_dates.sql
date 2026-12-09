
SELECT
    deal_stage,
    MIN(engage_date) AS earliest_engagement,
    MAX(engage_date) AS latest_engagement,
    COUNT(*) AS opportunities
FROM main.fact_opportunities
WHERE is_open = 1
GROUP BY deal_stage
ORDER BY deal_stage;
