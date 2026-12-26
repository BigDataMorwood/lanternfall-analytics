use role sysadmin;

use lanternfall.staging;

create or replace view lanternfall.staging.vw_dim_encounter_outcome
copy grants
as

    SELECT
            OUTCOME as OUTCOME_ID,
            OUTCOME as OUTCOME_NAME,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_ENCOUNTER
        WHERE OUTCOME IS NOT NULL
        
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY OUTCOME
            ORDER BY
                FILE_MODIFIED DESC NULLS LAST,
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_encounter_outcome;