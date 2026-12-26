use role sysadmin;

-- -- Returns "column names"
-- SELECT
--     F.KEY           AS COLUMN_NAME,
--     TYPEOF(F.VALUE) AS DATA_TYPE,
--     COUNT(*)        AS OCCURRENCES
-- FROM LANTERNFALL.RAW.dungeon_catalogue,
--     LATERAL FLATTEN(INPUT => RAW_DATA) F
-- GROUP BY ALL
-- ORDER BY COLUMN_NAME;

CREATE OR REPLACE VIEW lanternfall.raw.vw_dungeon_catalogue
COPY GRANTS
as
   
    SELECT
        RAW_DATA:boss_id::VARCHAR as boss_id,
        RAW_DATA:boss_name::VARCHAR as boss_name,
        RAW_DATA:dungeon_id::VARCHAR as dungeon_id,
        RAW_DATA:dungeon_name::VARCHAR as dungeon_name,
        TRY_TO_NUMBER(RAW_DATA:recommended_level::VARCHAR) as recommended_level,
        TRY_TO_TIMESTAMP_TZ(RAW_DATA:updated_at::VARCHAR) as UPDATED_AT,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED,
        LOAD_TIME
    FROM LANTERNFALL.RAW.dungeon_catalogue;

-- select * from lanternfall.raw.vw_dungeon_catalogue;