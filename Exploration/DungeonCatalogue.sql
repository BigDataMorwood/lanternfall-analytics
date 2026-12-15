USE ROLE SYSADMIN;

-- Explore dungeon catalogue attributes directly from S3
-- before implementing staging transformations.

SELECT
    $1:boss_id::VARCHAR            AS BOSS_ID,
    $1:boss_name::VARCHAR          AS BOSS_NAME,
    $1:dungeon_id::VARCHAR         AS DUNGEON_ID,
    $1:dungeon_name::VARCHAR       AS DUNGEON_NAME,
    $1:recommended_level::INTEGER  AS RECOMMENDED_LEVEL,
    $1:updated_at::TIMESTAMP_NTZ   AS UPDATED_AT,

    METADATA$FILENAME              AS SOURCE_FILE,
    METADATA$FILE_ROW_NUMBER       AS SOURCE_ROW_NUMBER,
    METADATA$FILE_CONTENT_KEY      AS FILE_CONTENT_KEY,
    METADATA$FILE_LAST_MODIFIED    AS FILE_MODIFIED,
    METADATA$START_SCAN_TIME       AS LOAD_TIME

FROM @LANTERNFALL.RAW.LANTERNFALL_S3_STAGE
(
    FILE_FORMAT => 'LANTERNFALL.RAW.FF_JSON',
    PATTERN => '.*dungeon_catalogue_A[.]jsonl'
);