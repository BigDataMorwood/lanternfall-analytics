use role Sysadmin;

use Lanternfall.dwh;

CREATE TABLE IF NOT EXISTS LANTERNFALL.DWH.DIM_BOSS
(
    BOSS_KEY            INT AUTOINCREMENT START 10 INCREMENT 1 ORDER
                                NOT NULL,
    BOSS_ID             VARCHAR NOT NULL,
    BOSS_NAME           VARCHAR NOT NULL,
    DUNGEON_ID          VARCHAR NOT NULL,
    DUNGEON_NAME        VARCHAR NOT NULL,
    RECOMMENDED_LEVEL   INT NOT NULL,
    
    DATE_INSERTED      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DATE_UPDATED       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),

    VALID_FROM TIMESTAMP_TZ NOT NULL,
    VALID_TO   TIMESTAMP_TZ,
    IS_CURRENT BOOLEAN NOT NULL DEFAULT TRUE,

    SOURCE_FILE        VARCHAR,
    SOURCE_ROW_NUMBER  INT,
    FILE_CONTENT_KEY   VARCHAR,
    FILE_MODIFIED      TIMESTAMP_NTZ,

    CONSTRAINT PK_DIM_BOSS PRIMARY KEY (BOSS_KEY)
)
COMMENT = 'Type 2 slowly changing dimension tracking historical boss configurations';


-- Initial seeding
MERGE INTO LANTERNFALL.DWH.DIM_BOSS AS TARGET
USING
(
    SELECT
        COLUMN1::INT     AS BOSS_KEY,
        COLUMN2::VARCHAR AS BOSS_ID,
        COLUMN3::VARCHAR AS BOSS_NAME,
        COLUMN4::VARCHAR AS DUNGEON_ID,
        COLUMN5::VARCHAR AS DUNGEON_NAME,
        COLUMN6::INT AS RECOMMENDED_LEVEL,
        COLUMN7::timestamp_tz AS VALID_FROM,
        COLUMN8::timestamp_tz AS VALID_TO,
        COLUMN9::boolean AS IS_CURRENT
    FROM VALUES
    (
        -1,
        '__UNKNOWN__',
        '[unknown]',
        '__UNKNOWN__',
        '[unknown]',
        -1,
        '1900-01-01 00:00:00 +0000'::TIMESTAMP_TZ,
        NULL,
        TRUE
    ),
    (
        -2,
        '__NOT_APPLICABLE__',
        '[not applicable]',
        '__NOT_APPLICABLE__',
        '[not applicable]',
        -2,
        '1900-01-01 00:00:00 +0000'::TIMESTAMP_TZ,
        NULL,
        TRUE
    )
) AS SOURCE
    ON TARGET.BOSS_KEY = SOURCE.BOSS_KEY

WHEN NOT MATCHED THEN
    INSERT
    (
        BOSS_KEY,
        BOSS_ID,
        BOSS_NAME,
        DUNGEON_ID,
        DUNGEON_NAME,
        RECOMMENDED_LEVEL,
        VALID_FROM,
        VALID_TO,
        IS_CURRENT
    )
    VALUES
    (
        SOURCE.BOSS_KEY,
        SOURCE.BOSS_ID,
        SOURCE.BOSS_NAME,
        SOURCE.DUNGEON_ID,
        SOURCE.DUNGEON_NAME,
        SOURCE.RECOMMENDED_LEVEL,
        SOURCE.VALID_FROM,
        SOURCE.VALID_TO,
        SOURCE.IS_CURRENT
    );

    select * from lanternfall.dwh.DIM_BOSS;