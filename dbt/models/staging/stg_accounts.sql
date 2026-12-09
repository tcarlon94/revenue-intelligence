
WITH source AS (
    SELECT *
    FROM {{ source('crm', 'accounts') }}
)

SELECT
    account,
    sector,
    year_established,
    revenue,
    employees,
    office_location,
    subsidiary_of
FROM source
