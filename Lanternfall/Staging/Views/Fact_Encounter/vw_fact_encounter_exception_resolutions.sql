use role sysadmin;

use schema Lanternfall.staging;

CREATE OR REPLACE VIEW
    LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_EXCEPTION_RESOLUTIONS
COPY GRANTS
AS
    
    SELECT
        e.EXCEPTION_KEY,
        e.BUSINESS_KEY,
        e.RULE_CODE
    
    FROM LANTERNFALL.ERROR.DATA_QUALITY_EXCEPTION e
    WHERE e.STATUS = 'OPEN'
    AND e.TARGET_TABLE = 'LANTERNFALL.DWH.FACT_ENCOUNTER'

    -- The encounter now passes acceptance validation
    AND EXISTS
    (
        SELECT 1
        FROM LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_ACCEPTED a
        WHERE a.ATTEMPT_ID = e.BUSINESS_KEY
    )

    -- The specific rule is no longer failing
    AND NOT EXISTS
    (
        SELECT 1
        FROM LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_EXCEPTIONS x
        WHERE x.TARGET_TABLE = e.TARGET_TABLE
            AND x.BUSINESS_KEY = e.BUSINESS_KEY
            AND x.RULE_CODE = e.RULE_CODE
    )

    -- The encounter exists in the warehouse
    AND EXISTS
    (
        SELECT 1
        FROM LANTERNFALL.DWH.FACT_ENCOUNTER f
        WHERE f.ATTEMPT_ID = e.BUSINESS_KEY
    );


    select * from LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_EXCEPTION_RESOLUTIONS;