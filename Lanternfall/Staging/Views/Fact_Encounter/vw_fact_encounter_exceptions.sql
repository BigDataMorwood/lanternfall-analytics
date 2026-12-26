USE ROLE SYSADMIN;

use schema LANTERNFALL.STAGING;

CREATE OR REPLACE VIEW
    LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_EXCEPTIONS
COPY GRANTS
AS

    -- =========================================================
    -- STEP 1: CONVERT FAILED VALIDATION FLAGS INTO ROWS
    -- =========================================================
    
    WITH CTE_FAILED_RULES AS
    (
        SELECT
            ATTEMPT_ID,
            RULE_CODE,
            RECORD_DATA,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED,
            LOAD_TIME
    
        FROM LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_VALIDATION
    
        UNPIVOT
        (
            RULE_FAILED FOR RULE_CODE IN
            (
                ERR_MISSING_ATTEMPT_ID
                    AS MISSING_ATTEMPT_ID,
    
                ERR_INVALID_ATTEMPT_ID_TYPE
                    AS INVALID_ATTEMPT_ID_TYPE,
    
                ERR_MISSING_STARTED_AT
                    AS MISSING_STARTED_AT,
    
                ERR_INVALID_STARTED_AT
                    AS INVALID_STARTED_AT,
    
                ERR_MISSING_ENDED_AT
                    AS MISSING_ENDED_AT,
    
                ERR_INVALID_ENDED_AT
                    AS INVALID_ENDED_AT,
    
                ERR_NEGATIVE_DURATION
                    AS NEGATIVE_DURATION,
    
                ERR_INVALID_PARTICIPANTS_ARRAY
                    AS INVALID_PARTICIPANTS_ARRAY,
    
                WARN_UNKNOWN_DATE
                    AS UNKNOWN_DATE,
    
                WARN_UNKNOWN_TIME
                    AS UNKNOWN_TIME,
    
                WARN_UNKNOWN_BOSS
                    AS UNKNOWN_BOSS,
    
                WARN_UNKNOWN_DUNGEON
                    AS UNKNOWN_DUNGEON,
    
                WARN_UNKNOWN_DIFFICULTY
                    AS UNKNOWN_DIFFICULTY,
    
                WARN_UNKNOWN_OUTCOME
                    AS UNKNOWN_OUTCOME,
    
                WARN_UNKNOWN_PATCH
                    AS UNKNOWN_PATCH
            )
        )
    
        WHERE RULE_FAILED = TRUE
    )
    
    -- =========================================================
    -- STEP 2: DEFINE VALIDATION RULE DESCRIPTIONS
    -- =========================================================
    
    , CTE_RULE_DETAILS AS
    (
        SELECT
            RULE_CODE,
            COLUMN_NAME,
            SEVERITY,
            ERROR_MESSAGE
    
        FROM VALUES
            ('MISSING_ATTEMPT_ID',
             'ATTEMPT_ID', 'ERROR',
             'Encounter attempt identifier is missing'),
    
            ('INVALID_ATTEMPT_ID_TYPE',
             'ATTEMPT_ID', 'ERROR',
             'Encounter attempt identifier is not a string'),
    
            ('MISSING_STARTED_AT',
             'STARTED_AT', 'ERROR',
             'Encounter start timestamp is missing'),
    
            ('INVALID_STARTED_AT',
             'STARTED_AT', 'ERROR',
             'Encounter start timestamp is invalid'),
    
            ('MISSING_ENDED_AT',
             'ENDED_AT', 'ERROR',
             'Encounter end timestamp is missing'),
    
            ('INVALID_ENDED_AT',
             'ENDED_AT', 'ERROR',
             'Encounter end timestamp is invalid'),
    
            ('NEGATIVE_DURATION',
             'ENCOUNTER_LENGTH_SECONDS', 'ERROR',
             'Encounter ended before it started'),
    
            ('INVALID_PARTICIPANTS_ARRAY',
             'COUNT_PARTICIPANTS', 'ERROR',
             'Participants array is missing or invalid'),
    
            ('UNKNOWN_DATE',
             'DATE_KEY', 'WARNING',
             'Date dimension lookup unsuccessful'),
    
            ('UNKNOWN_TIME',
             'TIME_KEY', 'WARNING',
             'Time dimension lookup unsuccessful'),
    
            ('UNKNOWN_BOSS',
             'BOSS_KEY', 'WARNING',
             'Boss dimension lookup unsuccessful'),
    
            ('UNKNOWN_DUNGEON',
             'DUNGEON_KEY', 'WARNING',
             'Dungeon dimension lookup unsuccessful'),
    
            ('UNKNOWN_DIFFICULTY',
             'DIFFICULTY_KEY', 'WARNING',
             'Difficulty dimension lookup unsuccessful'),
    
            ('UNKNOWN_OUTCOME',
             'OUTCOME_KEY', 'WARNING',
             'Outcome dimension lookup unsuccessful'),
    
            ('UNKNOWN_PATCH',
             'PATCH_KEY', 'WARNING',
             'Patch dimension lookup unsuccessful')
    
        AS RULES
        (
            RULE_CODE,
            COLUMN_NAME,
            SEVERITY,
            ERROR_MESSAGE
        )
    )
    
    -- =========================================================
    -- STEP 3: STRUCTURE THE EXCEPTION RECORDS
    -- =========================================================
    
    SELECT
    
        -- Affected objects and business identity
        'LANTERNFALL.DWH.FACT_ENCOUNTER' AS TARGET_TABLE,
        'LANTERNFALL.RAW.ENCOUNTER_SERVICE' AS SOURCE_TABLE,
    
        f.ATTEMPT_ID AS BUSINESS_KEY,
        r.COLUMN_NAME,
    
        -- Validation details
        f.RULE_CODE,
        r.SEVERITY,
        r.ERROR_MESSAGE,
    
        -- Original source record
        f.RECORD_DATA,
    
        -- Source lineage
        f.SOURCE_FILE,
        f.SOURCE_ROW_NUMBER,
        f.FILE_CONTENT_KEY,
        f.FILE_MODIFIED,
        f.LOAD_TIME
    
    FROM CTE_FAILED_RULES f
    
    JOIN CTE_RULE_DETAILS r
        ON f.RULE_CODE = r.RULE_CODE;
    


    select * from LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_EXCEPTIONS;