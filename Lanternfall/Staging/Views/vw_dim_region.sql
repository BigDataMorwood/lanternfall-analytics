use role sysadmin;

use lanternfall.staging;

select * from lanternfall.raw.vw_character_registry;

create or replace view lanternfall.staging.vw_dim_region
copy grants
as

    SELECT
            "REGION" AS REGION_ID,
            "REGION" AS REGION_NAME,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_CHARACTER_REGISTRY
        WHERE "REGION" IS NOT NULL
    
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY REGION
            ORDER BY
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_region;