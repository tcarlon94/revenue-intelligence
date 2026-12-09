
SELECT
    review_priority,
    COUNT(*) AS opportunities,
    SUM(estimated_value) AS estimated_pipeline_value,
    ROUND(AVG(engagement_age_days), 1) AS avg_engagement_age_days,
    SUM(account_missing_flag) AS missing_accounts

FROM main.mart_opportunity_prioritization

GROUP BY review_priority
ORDER BY estimated_pipeline_value DESC;
