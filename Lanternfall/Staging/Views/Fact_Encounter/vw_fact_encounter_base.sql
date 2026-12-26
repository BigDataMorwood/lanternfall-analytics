use role sysadmin;

use schema LANTERNFALL.STAGING;

CREATE OR REPLACE VIEW LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_BASE
COPY GRANTS
AS
    with cte_encounters as
    (
        select e.* ,
        CONVERT_TIMEZONE('UTC', e.STARTED_AT) AS STARTED_AT_UTC
        
        FROM LANTERNFALL.RAW.vw_encounter e
        QUALIFY 
            ATTEMPT_ID IS NULL
            OR TRIM(ATTEMPT_ID) = ''
            OR ROW_NUMBER() OVER
        (
            PARTITION BY ATTEMPT_ID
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
        COALESCE(dp.patch_key, -1) as PATCH_KEY,
        e.patch,
        e.count_participants,
        e.started_at,
        e.ended_at,
        timediff(second, e.started_at, e.ended_at) as encounter_length_seconds,

        -- Original source record
        e.RECORD_DATA,

        -- Source lineage
        e.source_file,
        e.source_row_number,
        e.file_content_key,
        e.file_modified,
        e.load_time
    FROM cte_encounters e
    
    LEFT JOIN LANTERNFALL.DWH.DIM_BOSS db
        ON e.BOSS_ID = db.BOSS_ID
        AND e.STARTED_AT_UTC >= db.VALID_FROM
        AND (
            e.STARTED_AT_UTC < db.VALID_TO
            OR db.VALID_TO IS NULL
        )    
    left join lanternfall.dwh.dim_dungeon ddun
        on db.dungeon_id = ddun.dungeon_id
    left join lanternfall.dwh.dim_difficulty ddif
        on e.difficulty = ddif.difficulty_id
    left join lanternfall.dwh.dim_encounter_outcome deo
        on e.outcome = deo.outcome_id
    left join lanternfall.dwh.dim_patch dp
        on e.patch = dp.patch_id
    LEFT JOIN LANTERNFALL.DWH.DIM_DATE dd
        ON e.STARTED_AT_UTC::DATE = dd.FULL_DATE
    LEFT JOIN LANTERNFALL.DWH.DIM_TIME dt
        ON HOUR(e.STARTED_AT_UTC) * 100 + MINUTE(e.STARTED_AT_UTC) = dt.TIME_KEY     
    ;

    select * from LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_BASE;