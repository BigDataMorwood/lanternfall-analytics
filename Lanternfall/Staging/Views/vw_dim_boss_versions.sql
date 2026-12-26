USE ROLE SYSADMIN;

USE SCHEMA LANTERNFALL.STAGING;

CREATE OR REPLACE VIEW LANTERNFALL.STAGING.VW_DIM_BOSS_VERSIONS
COPY GRANTS
AS

-- =========================================================
-- STEP 1: BUILD THE OBSERVATION HISTORY
--
-- Examine all deduplicated source observations for each boss
-- in chronological order.
--
-- Compare each observation with its preceding observation
-- so that we can identify changes to business attributes.
-- =========================================================

WITH CTE_BOSS_HISTORY AS
(
    SELECT
        s.*,

        -- Assign a sequential number to each observation.
        -- Numbering starts again for each BOSS_ID.
        -- The first observation establishes our initial state.
        ROW_NUMBER() OVER (
            PARTITION BY BOSS_ID
            ORDER BY VALID_FROM
        ) AS OBSERVATION_NUMBER,

        -- Retrieve the boss name from the preceding observation.
        LAG(BOSS_NAME) OVER (
            PARTITION BY BOSS_ID
            ORDER BY VALID_FROM
        ) AS PREVIOUS_BOSS_NAME,

        -- Retrieve the previous dungeon assignment.
        LAG(DUNGEON_ID) OVER (
            PARTITION BY BOSS_ID
            ORDER BY VALID_FROM
        ) AS PREVIOUS_DUNGEON_ID,

        -- Retrieve the previous dungeon name.
        LAG(DUNGEON_NAME) OVER (
            PARTITION BY BOSS_ID
            ORDER BY VALID_FROM
        ) AS PREVIOUS_DUNGEON_NAME,

        -- Retrieve the previous recommended level.
        LAG(RECOMMENDED_LEVEL) OVER (
            PARTITION BY BOSS_ID
            ORDER BY VALID_FROM
        ) AS PREVIOUS_RECOMMENDED_LEVEL

    FROM LANTERNFALL.STAGING.VW_DIM_BOSS s
),

-- =========================================================
-- STEP 2: IDENTIFY GENUINE CONFIGURATION CHANGES
--
-- Not every source observation represents a new version.
-- Retain the initial observation and any subsequent
-- observation where a tracked business attribute differs.
--
-- Changes to ingestion metadata alone do not qualify.
-- =========================================================

CTE_BOSS_CHANGES AS
(
    SELECT *
    FROM CTE_BOSS_HISTORY
    WHERE
        -- Always retain the initial known configuration.
           OBSERVATION_NUMBER = 1

        -- Retain observations where business attributes changed.
        -- IS DISTINCT FROM provides NULL-safe comparisons.
        OR BOSS_NAME IS DISTINCT FROM PREVIOUS_BOSS_NAME
        OR DUNGEON_ID IS DISTINCT FROM PREVIOUS_DUNGEON_ID
        OR DUNGEON_NAME IS DISTINCT FROM PREVIOUS_DUNGEON_NAME
        OR RECOMMENDED_LEVEL IS DISTINCT FROM PREVIOUS_RECOMMENDED_LEVEL
)

-- =========================================================
-- STEP 3: CONSTRUCT SCD TYPE 2 VALIDITY PERIODS
--
-- We now have only the observations that represent genuine
-- dimension versions.
--
-- Determine when each version became effective, when it
-- expired, and whether it remains current.
-- =========================================================

SELECT

    -- Business attributes
    c.BOSS_ID,
    c.BOSS_NAME,
    c.DUNGEON_ID,
    c.DUNGEON_NAME,
    c.RECOMMENDED_LEVEL,

    -- SCD Type 2 validity

    -- When this configuration became effective.
    c.VALID_FROM,

    -- Look forward to the next configuration version.
    -- The next version's start is this version's end.
    -- If no subsequent version exists, LEAD returns NULL.
    LEAD(c.VALID_FROM) OVER (
        PARTITION BY c.BOSS_ID
        ORDER BY c.VALID_FROM
    ) AS VALID_TO,

    -- A version with no expiration timestamp is current.
    VALID_TO IS NULL AS IS_CURRENT,

    -- Change detection diagnostics
    c.OBSERVATION_NUMBER,
    c.PREVIOUS_BOSS_NAME,
    c.PREVIOUS_DUNGEON_ID,
    c.PREVIOUS_DUNGEON_NAME,
    c.PREVIOUS_RECOMMENDED_LEVEL,

    -- Source lineage
    c.SOURCE_FILE,
    c.SOURCE_ROW_NUMBER,
    c.FILE_CONTENT_KEY,
    c.FILE_MODIFIED

FROM CTE_BOSS_CHANGES c;


-- =========================================================
-- VALIDATION: INSPECT THE GENERATED DIMENSION HISTORY
-- =========================================================

SELECT *
FROM LANTERNFALL.STAGING.VW_DIM_BOSS_VERSIONS
ORDER BY BOSS_ID, VALID_FROM;


-- =========================================================
-- VALIDATION: RECONCILE VERSION COUNTS
-- =========================================================

SELECT
    COUNT(*) AS TOTAL_VERSIONS,
    COUNT(DISTINCT BOSS_ID) AS DISTINCT_BOSSES,
    COUNT_IF(IS_CURRENT) AS CURRENT_VERSIONS,
    COUNT_IF(NOT IS_CURRENT) AS EXPIRED_VERSIONS
FROM LANTERNFALL.STAGING.VW_DIM_BOSS_VERSIONS;