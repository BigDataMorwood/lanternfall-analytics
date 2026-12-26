use role sysadmin;

use schema lanternfall.raw;

-- -- Returns "column names" and explores nested objects
-- SELECT
--     REGEXP_REPLACE(F.PATH, '\\[[0-9]+\\]', '[]') AS JSON_PATH,
--     TYPEOF(F.VALUE) AS DATA_TYPE,
--     COUNT(*) AS OCCURRENCES
-- FROM LANTERNFALL.RAW.encounter_service,
--     LATERAL FLATTEN(
--         INPUT => RAW_DATA,
--         RECURSIVE => TRUE
--     ) F
-- GROUP BY ALL
-- ORDER BY JSON_PATH;

CREATE OR REPLACE VIEW lanternfall.raw.VW_ENCOUNTER
COPY GRANTS
as 

    SELECT
        AS_VARCHAR(RAW_DATA:attempt_id) as attempt_id,
        AS_VARCHAR(RAW_DATA:boss_id) as boss_id,
        AS_VARCHAR(RAW_DATA:difficulty) as difficulty,
        AS_VARCHAR(RAW_DATA:outcome) as outcome,
        array_size(RAW_DATA:participants) as Count_PARTICIPANTs,
        AS_VARCHAR(RAW_DATA:patch) as patch,
        TRY_TO_TIMESTAMP_TZ(
            AS_VARCHAR(RAW_DATA:started_at)
            ) as started_at,
        TRY_TO_TIMESTAMP_TZ(
            AS_VARCHAR(RAW_DATA:ended_at)
            ) as ended_at,

        E.RAW_DATA AS RECORD_DATA,
        
        E.SOURCE_FILE,
        E.SOURCE_ROW_NUMBER,
        E.FILE_CONTENT_KEY,
        E.FILE_MODIFIED,
        E.LOAD_TIME
    
    FROM LANTERNFALL.RAW.encounter_service E;

    -- select * from  lanternfall.raw.VW_ENCOUNTER;