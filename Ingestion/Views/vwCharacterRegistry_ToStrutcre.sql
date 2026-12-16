use role sysadmin;

--  -- Returns "column names" of the raw_data
-- SELECT
--     F.KEY           AS COLUMN_NAME,
--     TYPEOF(F.VALUE) AS DATA_TYPE,
--     COUNT(*)        AS OCCURRENCES
-- FROM LANTERNFALL.RAW.CHARACTER_REGISTRY,
--     LATERAL FLATTEN(INPUT => RAW_DATA) F
-- GROUP BY ALL
-- ORDER BY COLUMN_NAME;


CREATE OR REPLACE VIEW  lanternfall.raw.vw_CHARACTER_REGISTRY
COPY GRANTS
as 
    SELECT
        RAW_DATA:character_id::VARCHAR                 AS CHARACTER_ID,
        RAW_DATA:character_class::VARCHAR              AS CHARACTER_CLASS,
        RAW_DATA:display_name::VARCHAR                 AS DISPLAY_NAME,
        STRIP_NULL_VALUE(RAW_DATA:guild_id)::VARCHAR  AS GUILD_ID,
        TRY_TO_NUMBER(RAW_DATA:level::VARCHAR)         AS LEVEL,
        RAW_DATA:region::VARCHAR                       AS REGION,
        TRY_TO_TIMESTAMP_TZ(RAW_DATA:updated_at::VARCHAR)
                                                      AS UPDATED_AT,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED,
        LOAD_TIME
    FROM LANTERNFALL.RAW.CHARACTER_REGISTRY;

    -- select * from lanternfall.raw.vw_CHARACTER_REGISTRY