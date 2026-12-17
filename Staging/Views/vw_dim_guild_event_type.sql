use role sysadmin;

use lanternfall.staging;

create or replace view lanternfall.staging.vw_dim_guild_event_type
copy grants
as

    SELECT
        EVENT_TYPE as EVENT_TYPE_ID,
        EVENT_TYPE as EVENT_TYPE_NAME,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    FROM LANTERNFALL.RAW.VW_GUILD_MEMBERSHIP
    
    QUALIFY ROW_NUMBER() OVER
    (
        PARTITION BY event_type_id
        ORDER BY
            FILE_MODIFIED DESC NULLS LAST,
            LOAD_TIME DESC NULLS LAST,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY
    ) = 1
;


select * from lanternfall.staging.vw_dim_guild_event_type;