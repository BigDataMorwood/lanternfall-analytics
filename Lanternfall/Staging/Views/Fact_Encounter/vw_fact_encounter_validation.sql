USE ROLE SYSADMIN;

CREATE OR REPLACE VIEW
    LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_VALIDATION
COPY GRANTS
AS

-- =========================================================
-- STEP 1: CHECK FOR MISSING MANDATORY VALUES
-- =========================================================

WITH CTE_MISSING_VALUES AS
(
    SELECT
        e.*,

        -- Missing attempt identifier
        (
            STRIP_NULL_VALUE(e.RECORD_DATA:attempt_id) IS NULL
            OR COALESCE(TRIM(e.ATTEMPT_ID) = '', FALSE)
        ) AS ERR_MISSING_ATTEMPT_ID,

        -- Missing start timestamp
        (
            STRIP_NULL_VALUE(e.RECORD_DATA:started_at) IS NULL
            OR COALESCE(
                TRIM(AS_VARCHAR(e.RECORD_DATA:started_at)) = '',
                FALSE
            )
        ) AS ERR_MISSING_STARTED_AT,

        -- Missing end timestamp
        (
            STRIP_NULL_VALUE(e.RECORD_DATA:ended_at) IS NULL
            OR COALESCE(
                TRIM(AS_VARCHAR(e.RECORD_DATA:ended_at)) = '',
                FALSE
            )
        ) AS ERR_MISSING_ENDED_AT

    FROM LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_BASE e
)

-- =========================================================
-- STEP 2: VALIDATE DATA TYPES, BUSINESS VALUES AND LOOKUPS
-- =========================================================

, CTE_VALIDATION AS
(
    SELECT
        e.*,

        -- Invalid identifier data type
        (
            NOT ERR_MISSING_ATTEMPT_ID
            AND ATTEMPT_ID IS NULL
        ) AS ERR_INVALID_ATTEMPT_ID_TYPE,

        -- Invalid timestamp conversions
        (
            NOT ERR_MISSING_STARTED_AT
            AND STARTED_AT IS NULL
        ) AS ERR_INVALID_STARTED_AT,

        (
            NOT ERR_MISSING_ENDED_AT
            AND ENDED_AT IS NULL
        ) AS ERR_INVALID_ENDED_AT,

        -- Invalid encounter duration
        COALESCE(
            ENDED_AT < STARTED_AT,
            FALSE
        ) AS ERR_NEGATIVE_DURATION,

        -- Missing or malformed participants array
        (COUNT_PARTICIPANTS IS NULL)
            AS ERR_INVALID_PARTICIPANTS_ARRAY,

        -- Unsuccessful date and time lookups
        (
            STARTED_AT IS NOT NULL
            AND DATE_KEY = -1
        ) AS WARN_UNKNOWN_DATE,

        (
            STARTED_AT IS NOT NULL
            AND TIME_KEY = -1
        ) AS WARN_UNKNOWN_TIME,

        -- Unsuccessful boss and dungeon lookups
        (
            STARTED_AT IS NOT NULL
            AND BOSS_KEY = -1
        ) AS WARN_UNKNOWN_BOSS,

        (
            BOSS_KEY <> -1
            AND DUNGEON_KEY = -1
        ) AS WARN_UNKNOWN_DUNGEON,

        -- Other unsuccessful dimension lookups
        (DIFFICULTY_KEY = -1) AS WARN_UNKNOWN_DIFFICULTY,
        (OUTCOME_KEY = -1) AS WARN_UNKNOWN_OUTCOME,
        (PATCH_KEY = -1) AS WARN_UNKNOWN_PATCH

    FROM CTE_MISSING_VALUES e
)

-- =========================================================
-- STEP 3: DETERMINE OVERALL RECORD ACCEPTANCE
-- =========================================================

SELECT
    v.*,

    -- Any error causes rejection
    (
           ERR_MISSING_ATTEMPT_ID
        OR ERR_INVALID_ATTEMPT_ID_TYPE
        OR ERR_MISSING_STARTED_AT
        OR ERR_INVALID_STARTED_AT
        OR ERR_MISSING_ENDED_AT
        OR ERR_INVALID_ENDED_AT
        OR ERR_NEGATIVE_DURATION
        OR ERR_INVALID_PARTICIPANTS_ARRAY
    ) AS IS_REJECTED,

    -- Warnings do not prevent loading
    (
           WARN_UNKNOWN_DATE
        OR WARN_UNKNOWN_TIME
        OR WARN_UNKNOWN_BOSS
        OR WARN_UNKNOWN_DUNGEON
        OR WARN_UNKNOWN_DIFFICULTY
        OR WARN_UNKNOWN_OUTCOME
        OR WARN_UNKNOWN_PATCH
    ) AS HAS_WARNINGS

FROM CTE_VALIDATION v;



SELECT
    COUNT(*) AS TOTAL_RECORDS,

    COALESCE(COUNT_IF(NOT IS_REJECTED), 0)
        AS ACCEPTED_RECORDS,

    COALESCE(COUNT_IF(IS_REJECTED), 0)
        AS REJECTED_RECORDS,

    COALESCE(COUNT_IF(HAS_WARNINGS), 0)
        AS RECORDS_WITH_WARNINGS

FROM LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_VALIDATION;