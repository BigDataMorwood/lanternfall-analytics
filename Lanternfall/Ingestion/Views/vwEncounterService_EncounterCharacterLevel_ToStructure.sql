use role sysadmin;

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

CREATE OR REPLACE VIEW lanternfall.raw.VW_ENCOUNTER_PARTICIPANT
COPY GRANTS
as 
    SELECT
        RAW_DATA:attempt_id::VARCHAR as attempt_id,
        RAW_DATA:boss_id::VARCHAR as boss_id,
        RAW_DATA:difficulty::VARCHAR as difficulty,
        RAW_DATA:outcome::VARCHAR as outcome,
        P.INDEX as PARTICIPANT_index,
        P.value:character_id::varchar as PARTICIPANT_character_id,
        TRY_TO_NUMBER(P.value:active_seconds::varchar) as PARTICIPANT_active_seconds,
        RAW_DATA:patch::VARCHAR as patch,
        TRY_TO_TIMESTAMP_TZ(RAW_DATA:started_at::VARCHAR) as started_at,
        TRY_TO_TIMESTAMP_TZ(RAW_DATA:ended_at::VARCHAR) as ended_at,
        
        E.SOURCE_FILE,
        E.SOURCE_ROW_NUMBER,
        E.FILE_CONTENT_KEY,
        E.FILE_MODIFIED,
        E.LOAD_TIME
    
    FROM LANTERNFALL.RAW.encounter_service E,
    LATERAL FLATTEN(INPUT => E.RAW_DATA:participants) P;

    -- select * from lanternfall.raw.VW_ENCOUNTER_PARTICIPANT;