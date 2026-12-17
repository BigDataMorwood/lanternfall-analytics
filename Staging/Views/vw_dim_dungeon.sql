use role sysadmin;

use lanternfall.staging;

select * from lanternfall.raw.vw_dungeon_catalogue;

create or replace view lanternfall.staging.vw_dim_dungeon
copy grants
as

    SELECT
            DUNGEON_ID,
            DUNGEON_NAME,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_DUNGEON_CATALOGUE
    
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY DUNGEON_ID
            ORDER BY
                UPDATED_AT DESC NULLS LAST,
                FILE_MODIFIED DESC NULLS LAST,
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_dungeon;