use role sysadmin;


        
CREATE OR REPLACE VIEW LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_PARTICIPANT
COPY GRANTS
AS
    with cte_encounters as
    (
        select e.* ,
        CONVERT_TIMEZONE('UTC', e.STARTED_AT) AS STARTED_AT_UTC
        FROM LANTERNFALL.RAW.vw_encounter_participant e
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY ATTEMPT_ID, participant_character_id
            ORDER BY
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
    )
    
    
    SELECT 
        e.ATTEMPT_ID,
        COALESCE(dd.DATE_KEY, -1) as DATE_KEY,
        COALESCE(dt.TIME_KEY, -1) as TIME_KEY,
        COALESCE(ddun.dungeon_key, -1) as DUNGEON_KEY,
        db.dungeon_id,
        COALESCE(db.boss_key, -1) as BOSS_KEY,
        e.BOSS_ID,
        COALESCE(ddif.difficulty_key, -1) as DIFFICULTY_KEY,
        e.DIFFICULTY,
        COALESCE(deo.outcome_key, -1) as OUTCOME_KEY,
        e.outcome,

        e.Participant_index,
        COALESCE(dc.character_key, -1) as PARTICIPANT_CHARACTER_KEY,
        e.Participant_character_id,
        e.participant_active_seconds,
        
        e.source_file,
        e.source_row_number,
        e.file_content_key,
        e.file_modified,
        e.load_time
    FROM cte_encounters e
    
    left join lanternfall.dwh.dim_boss db
        on e.boss_id = db.boss_id
    left join lanternfall.dwh.dim_dungeon ddun
        on db.dungeon_id = ddun.dungeon_id
    left join lanternfall.dwh.dim_difficulty ddif
        on e.difficulty = ddif.difficulty_id
    left join lanternfall.dwh.dim_encounter_outcome deo
        on e.outcome = deo.outcome_id
    left join lanternfall.dwh.dim_character dc
        on e.Participant_character_id = dc.character_id
    LEFT JOIN LANTERNFALL.DWH.DIM_DATE dd
        ON e.STARTED_AT_UTC::DATE = dd.FULL_DATE
    LEFT JOIN LANTERNFALL.DWH.DIM_TIME dt
        ON HOUR(e.STARTED_AT_UTC) * 100 + MINUTE(e.STARTED_AT_UTC) = dt.TIME_KEY     
    ;

    select * from LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_PARTICIPANT;




    select * FROM LANTERNFALL.RAW.vw_encounter_participant e;

    SELECT
    COUNT(*) AS TOTAL_ROWS,
    COUNT(DISTINCT ATTEMPT_ID) AS DISTINCT_ATTEMPTS,
    COUNT(DISTINCT ATTEMPT_ID, PARTICIPANT_CHARACTER_ID)
        AS DISTINCT_PARTICIPATIONS
FROM LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_PARTICIPANT;