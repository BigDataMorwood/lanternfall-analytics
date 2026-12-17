select * from lanternfall.staging.vw_dim_character;

USE ROLE SYSADMIN;

use Lanternfall.dwh;

CREATE TABLE IF NOT EXISTS LANTERNFALL.DWH.DIM_CHARACTER
(
    CHARACTER_KEY           INT AUTOINCREMENT START 10 INCREMENT 1 ORDER
                                NOT NULL,
    CHARACTER_ID            VARCHAR NOT NULL,
    DISPLAY_NAME            VARCHAR NOT NULL,
    CLASS                   VARCHAR NOT NULL,
    GUILD_ID                VARCHAR NOT NULL,
    LEVEL                   INT NOT NULL,
    REGION                  VARCHAR NOT NULL,
    DATE_INSERTED      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DATE_UPDATED       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),

    SOURCE_FILE        VARCHAR,
    SOURCE_ROW_NUMBER  INT,
    FILE_CONTENT_KEY   VARCHAR,
    FILE_MODIFIED      TIMESTAMP_NTZ,

    CONSTRAINT PK_DIM_CHARACTER PRIMARY KEY (CHARACTER_KEY)
)
COMMENT = 'Characters, initially inferred from character_registry data';


-- Initial seeding
MERGE INTO LANTERNFALL.DWH.DIM_CHARACTER AS TARGET
USING
(
    SELECT
        COLUMN1::INT     AS CHARACTER_KEY,
        COLUMN2::VARCHAR AS CHARACTER_ID,
        COLUMN3::VARCHAR AS DISPLAY_NAME,
        COLUMN4::VARCHAR AS CLASS,
        COLUMN5::VARCHAR AS GUILD_ID,
        COLUMN6::INT     AS LEVEL,
        COLUMN7::VARCHAR AS REGION
    FROM VALUES
        (-1, '__UNKNOWN__',        '[unknown]',        '[unknown]',        '__UNKNOWN__',        -1, '[unknown]'),
        (-2, '__NOT_APPLICABLE__', '[not applicable]', '[not applicable]', '__NOT_APPLICABLE__', -2, '[not applicable]')
) AS SOURCE
    ON TARGET.CHARACTER_KEY = SOURCE.CHARACTER_KEY

WHEN NOT MATCHED THEN
    INSERT
    (
        CHARACTER_KEY,
        CHARACTER_ID,
        DISPLAY_NAME,
        CLASS,
        GUILD_ID,
        LEVEL,
        REGION
    )
    VALUES
    (
        SOURCE.CHARACTER_KEY,
        SOURCE.CHARACTER_ID,
        SOURCE.DISPLAY_NAME,
        SOURCE.CLASS,
        SOURCE.GUILD_ID,
        SOURCE.LEVEL,
        SOURCE.REGION
    );

    select * from lanternfall.dwh.DIM_CHARACTER;