
WITH opportunity_age AS (

    SELECT
        opportunity_id,
        sales_agent,
        product,
        deal_stage,
        engage_date,

        CASE
            WHEN deal_stage = 'Engaging'
                 AND engage_date IS NOT NULL
            THEN DATE_DIFF(
                'day',
                engage_date,
                DATE '2017-12-31'
            )
            ELSE NULL
        END AS engagement_age_days

    FROM main.fact_opportunities

    WHERE is_open = 1

)

SELECT
    deal_stage,

    COUNT(*) AS opportunities,

    COUNT(engagement_age_days) AS opportunities_with_age,

    ROUND(
        AVG(engagement_age_days),
        1
    ) AS avg_engagement_age_days,

    MIN(engagement_age_days) AS min_age_days,

    MAX(engagement_age_days) AS max_age_days,

    COUNT(*) FILTER (
        WHERE engagement_age_days > 90
    ) AS opportunities_over_90_days

FROM opportunity_age

GROUP BY deal_stage

ORDER BY deal_stage;
