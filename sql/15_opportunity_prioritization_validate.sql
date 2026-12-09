SELECT
    COUNT(*) AS total_opportunities,
    COUNT(DISTINCT opportunity_id) AS unique_opportunities,
    COUNT(*) FILTER (
        WHERE estimated_value IS NULL
    ) AS missing_values
FROM main.mart_opportunity_prioritization;