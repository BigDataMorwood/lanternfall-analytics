use role sysadmin;

use lanternfall.staging;

create or replace view lanternfall.staging.vw_dim_boss
copy grants
as

    SELECT
            BOSS_ID,
            BOSS_NAME,
            DUNGEON_ID,
            DUNGEON_NAME,
            RECOMMENDED_LEVEL,
            CONVERT_TIMEZONE('UTC', UPDATED_AT) as VALID_FROM,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_DUNGEON_CATALOGUE
    
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY BOSS_ID, UPDATED_AT
            ORDER BY
                FILE_MODIFIED DESC NULLS LAST,
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_boss;