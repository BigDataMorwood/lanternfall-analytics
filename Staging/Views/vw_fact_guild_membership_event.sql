use role sysadmin;

use schema LANTERNFALL.STAGING;


CREATE OR REPLACE VIEW LANTERNFALL.STAGING.VW_FACT_GUILD_MEMBERSHIP_EVENT
COPY GRANTS
AS

    with cte_events as
    (
        select gm.* ,
        CONVERT_TIMEZONE('UTC', gm.EVENT_TIMESTAMP) AS EVENT_TIMESTAMP_UTC
        FROM LANTERNFALL.RAW.VW_GUILD_MEMBERSHIP gm
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY EVENT_ID
            ORDER BY
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
    )

    SELECT 
        e.EVENT_ID,
        e.EVENT_TIMESTAMP,
        COALESCE(date_key, -1) as DATE_KEY,
        COALESCE(time_key, -1) as TIME_KEY,
        e.character_id,
        COALESCE(character_key , -1) as CHARACTER_KEY,
        e.guild_id,
        COALESCE(guild_key, -1) as  GUILD_KEY,
        e.event_type,
        COALESCE(EVENT_TYPE_KEY, -1) as GUILD_EVENT_TYPE_KEY,
        
    	e.SOURCE_FILE,
    	e.SOURCE_ROW_NUMBER,
    	e.FILE_CONTENT_KEY,
    	e.FILE_MODIFIED,
    	e.LOAD_TIME

    FROM cte_events e
    
    left join lanternfall.dwh.dim_character dc
        on e.character_id = dc.character_id

    left join lanternfall.dwh.dim_guild dg
        on e.guild_id = dg.guild_id
        
    left join lanternfall.dwh.dim_guild_event_type dget
        on e.event_type = dget.EVENT_TYPE_ID

    LEFT JOIN LANTERNFALL.DWH.DIM_DATE dd
        ON e.EVENT_TIMESTAMP_UTC::DATE = dd.FULL_DATE
    LEFT JOIN LANTERNFALL.DWH.DIM_TIME dt
        ON HOUR(e.EVENT_TIMESTAMP_UTC) * 100 + MINUTE(e.EVENT_TIMESTAMP_UTC) = dt.TIME_KEY     
    ;

select * from LANTERNFALL.STAGING.VW_FACT_GUILD_MEMBERSHIP_EVENT;