
SELECT
    deal_stage,
    product,

    COUNT(*) AS open_opportunities,

    SUM(
        CASE WHEN account IS NULL THEN 1 ELSE 0 END
    ) AS missing_accounts,

    ROUND(
        100.0 * SUM(
            CASE WHEN account IS NULL THEN 1 ELSE 0 END
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS pct_missing_accounts

FROM main.fact_opportunities

WHERE is_open = 1

GROUP BY
    deal_stage,
    product

ORDER BY
    deal_stage,
    open_opportunities DESC;


