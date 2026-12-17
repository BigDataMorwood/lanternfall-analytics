use role sysadmin;

use lanternfall.staging;

create or replace view lanternfall.staging.vw_dim_guild
copy grants
as

    SELECT
        GUILD_ID as GUILD_ID,
        GUILD_ID AS GUILD_NAME,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    FROM LANTERNFALL.RAW.VW_GUILD_MEMBERSHIP
    WHERE GUILD_ID IS NOT NULL
    
    QUALIFY ROW_NUMBER() OVER
    (
        PARTITION BY guild_ID
        ORDER BY
            FILE_MODIFIED DESC NULLS LAST,
            LOAD_TIME DESC NULLS LAST,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY
    ) = 1
;


select * from lanternfall.staging.vw_dim_guild;