use role sysadmin;

use lanternfall.staging;

create or replace view lanternfall.staging.vw_dim_patch
copy grants
as

    SELECT
            PATCH as PATCH_ID,
            PATCH as PATCH_NAME,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_ENCOUNTER
        WHERE PATCH IS NOT NULL
        
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY PATCH
            ORDER BY
                FILE_MODIFIED DESC NULLS LAST,
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_patch;