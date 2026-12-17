use role sysadmin;

use lanternfall.staging;

select * from lanternfall.raw.vw_encounter;

create or replace view lanternfall.staging.vw_dim_difficulty
copy grants
as

    SELECT
            DIFFICULTY as DIFFICULTY_ID,
            DIFFICULTY as DIFFICULTY_NAME,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_ENCOUNTER
        WHERE DIFFICULTY IS NOT NULL
        
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY DIFFICULTY
            ORDER BY
                FILE_MODIFIED DESC NULLS LAST,
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_difficulty;