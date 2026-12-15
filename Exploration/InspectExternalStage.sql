USE ROLE SYSADMIN;

-- List all available source files.

LIST @LANTERNFALL.RAW.LANTERNFALL_S3_STAGE;


-- Inspect the source JSON.

SELECT
    $1 AS RAW_DATA
FROM @LANTERNFALL.RAW.LANTERNFALL_S3_STAGE
(
    FILE_FORMAT => 'LANTERNFALL.RAW.FF_JSON',
    PATTERN => '.*dungeon_catalogue_A[.]jsonl'
)
LIMIT 10;


-- Inspect source records alongside ingestion metadata.

SELECT
    $1                          AS RAW_DATA,
    METADATA$FILENAME           AS SOURCE_FILE,
    METADATA$FILE_ROW_NUMBER    AS SOURCE_ROW_NUMBER,
    METADATA$FILE_CONTENT_KEY   AS FILE_CONTENT_KEY,
    METADATA$FILE_LAST_MODIFIED AS FILE_MODIFIED,
    METADATA$START_SCAN_TIME    AS LOAD_TIME
FROM @LANTERNFALL.RAW.LANTERNFALL_S3_STAGE
(
    FILE_FORMAT => 'LANTERNFALL.RAW.FF_JSON',
    PATTERN => '.*dungeon_catalogue_A[.]jsonl'
)
LIMIT 10;


-- Inspect JSON structure and available attributes.

SELECT
    TYPEOF($1)      AS DATA_TYPE,
    OBJECT_KEYS($1) AS JSON_KEYS,
    $1              AS RAW_DATA
FROM @LANTERNFALL.RAW.LANTERNFALL_S3_STAGE
(
    FILE_FORMAT => 'LANTERNFALL.RAW.FF_JSON',
    PATTERN => '.*dungeon_catalogue_A[.]jsonl'
)
LIMIT 5;








SELECT
    TYPEOF($1)      AS DATA_TYPE,
    OBJECT_KEYS($1) AS JSON_KEYS,
    $1              AS RAW_DATA
FROM @LANTERNFALL.RAW.LANTERNFALL_S3_STAGE
(
    FILE_FORMAT => 'LANTERNFALL.RAW.FF_JSON',
    -- PATTERN => '.*dungeon_catalogue(_.+)?[.]jsonl'
    -- PATTERN => '.*character_registry(_.+)?[.]jsonl'
    -- PATTERN => '.*encounters(_.+)?[.]jsonl'
)
LIMIT 5;



-- See that something has been loaded
SELECT *
FROM LANTERNFALL.RAW.GUILD_MEMBERSHIP;
SELECT count(*)
FROM LANTERNFALL.RAW.character_registry;
SELECT count(*)
FROM LANTERNFALL.RAW.dungeon_catalogue;
SELECT count(*)
FROM LANTERNFALL.RAW.encounter_service;



SELECT *
FROM LANTERNFALL.RAW.encounter_service;
