use role sysadmin;

use lanternfall.staging;

select * from lanternfall.raw.vw_character_registry;

create or replace view lanternfall.staging.vw_dim_character
copy grants
as

    SELECT
            CHARACTER_ID AS CHARACTER_ID,
            DISPLAY_NAME,
            CHARACTER_CLASS as CLASS,
            COALESCE(guild_id, 'NO_GUILD') AS GUILD_ID,
            LEVEL,
            REGION,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_CHARACTER_REGISTRY
    
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY CHARACTER_ID
            ORDER BY
                UPDATED_AT DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_character;