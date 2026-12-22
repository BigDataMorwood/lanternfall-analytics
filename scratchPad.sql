BEGIN TRANSACTION;

-- =========================================================
-- SCD TYPE 2: UPDATE EXISTING VERSION VALIDITY
--
-- Match existing dimension versions using their business
-- identifier and effective start timestamp.
--
-- Preserve the surrogate key, historical business
-- attributes and original source lineage.
-- =========================================================

UPDATE LANTERNFALL.DWH.DIM_BOSS

    SET
        VALID_TO     = SOURCE.VALID_TO,
        IS_CURRENT   = SOURCE.IS_CURRENT,
        DATE_UPDATED = CURRENT_TIMESTAMP()
    
    FROM LANTERNFALL.STAGING.VW_DIM_BOSS_VERSIONS SOURCE
    
    WHERE DIM_BOSS.BOSS_ID = SOURCE.BOSS_ID
    AND DIM_BOSS.VALID_FROM = SOURCE.VALID_FROM

    AND (
           DIM_BOSS.VALID_TO IS DISTINCT FROM SOURCE.VALID_TO
        OR DIM_BOSS.IS_CURRENT IS DISTINCT FROM SOURCE.IS_CURRENT
    );
    



-- =========================================================
-- SCD TYPE 2: INSERT NEW DIMENSION VERSIONS
--
-- Insert every calculated configuration version that
-- does not already exist in the dimension.
--
-- BOSS_ID and VALID_FROM identify a specific version.
-- BOSS_KEY is generated automatically.
-- =========================================================

INSERT INTO LANTERNFALL.DWH.DIM_BOSS
(
    -- Business attributes
    BOSS_ID,
    BOSS_NAME,
    DUNGEON_ID,
    DUNGEON_NAME,
    RECOMMENDED_LEVEL,

    -- SCD Type 2 validity
    VALID_FROM,
    VALID_TO,
    IS_CURRENT,

    -- Source lineage
    SOURCE_FILE,
    SOURCE_ROW_NUMBER,
    FILE_CONTENT_KEY,
    FILE_MODIFIED
)

SELECT
    SOURCE.BOSS_ID,
    SOURCE.BOSS_NAME,
    SOURCE.DUNGEON_ID,
    SOURCE.DUNGEON_NAME,
    SOURCE.RECOMMENDED_LEVEL,

    SOURCE.VALID_FROM,
    SOURCE.VALID_TO,
    SOURCE.IS_CURRENT,

    SOURCE.SOURCE_FILE,
    SOURCE.SOURCE_ROW_NUMBER,
    SOURCE.FILE_CONTENT_KEY,
    SOURCE.FILE_MODIFIED

FROM LANTERNFALL.STAGING.VW_DIM_BOSS_VERSIONS SOURCE

WHERE NOT EXISTS
(
    SELECT 1
    FROM LANTERNFALL.DWH.DIM_BOSS TARGET
    WHERE TARGET.BOSS_ID = SOURCE.BOSS_ID
        AND TARGET.VALID_FROM = SOURCE.VALID_FROM
);


SELECT
    BOSS_ID,
    COUNT(*) AS TOTAL_VERSIONS,
    COUNT_IF(IS_CURRENT) AS CURRENT_VERSIONS
FROM LANTERNFALL.DWH.DIM_BOSS
WHERE BOSS_KEY >= 10
GROUP BY BOSS_ID
ORDER BY BOSS_ID;



COMMIT;

    select * from lanternfall.dwh.dim_boss
    where is_current
    order by boss_id;
