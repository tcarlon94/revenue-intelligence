
WITH source AS (
    SELECT *
    FROM {{ source('crm', 'sales_teams') }}
)

SELECT
    sales_agent,
    manager,
    regional_office
FROM source
