use role sysadmin;

--  -- Returns "column names" of the raw_data
-- SELECT
--     F.KEY           AS COLUMN_NAME,
--     TYPEOF(F.VALUE) AS DATA_TYPE,
--     COUNT(*)        AS OCCURRENCES
-- FROM LANTERNFALL.RAW.guild_membership,
--     LATERAL FLATTEN(INPUT => RAW_DATA) F
-- GROUP BY ALL
-- ORDER BY COLUMN_NAME;

CREATE OR REPLACE VIEW lanternfall.raw.vw_guild_membership
COPY GRANTS
as 
    SELECT
        RAW_DATA:character_id::VARCHAR                  AS CHARACTER_ID,
        RAW_DATA:event_id::VARCHAR                      AS event_id,
        TRY_TO_TIMESTAMP_TZ(RAW_DATA:event_timestamp::VARCHAR)
                                                        AS event_timestamp,                                                  
        RAW_DATA:event_type::VARCHAR                    AS event_type,
        STRIP_NULL_VALUE(RAW_DATA:guild_id)::VARCHAR    AS GUILD_ID,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED,
        LOAD_TIME
    
    FROM LANTERNFALL.RAW.guild_membership;

-- select * from lanternfall.raw.vw_guild_membership;