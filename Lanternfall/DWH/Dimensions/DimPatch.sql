use role Sysadmin;

use Lanternfall.dwh;

CREATE TABLE IF NOT EXISTS LANTERNFALL.DWH.DIM_PATCH
(
    PATCH_KEY           INT AUTOINCREMENT START 10 INCREMENT 1 ORDER
                                NOT NULL,
    PATCH_ID            VARCHAR NOT NULL,
    PATCH_NAME            VARCHAR NOT NULL,
    
    DATE_INSERTED      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DATE_UPDATED       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),

    SOURCE_FILE        VARCHAR,
    SOURCE_ROW_NUMBER  INT,
    FILE_CONTENT_KEY   VARCHAR,
    FILE_MODIFIED      TIMESTAMP_NTZ,

    CONSTRAINT PK_DIM_PATCH PRIMARY KEY (PATCH_KEY)
)
COMMENT = 'Patch, initially inferred from encounter_service data';


-- Initial seeding
MERGE INTO LANTERNFALL.DWH.DIM_PATCH AS TARGET
USING
(
    SELECT
        COLUMN1::INT     AS PATCH_KEY,
        COLUMN2::VARCHAR AS PATCH_ID,
        COLUMN3::VARCHAR AS PATCH_NAME
    FROM VALUES
        (-1, '__UNKNOWN__',        '[unknown]'),
        (-2, '__NOT_APPLICABLE__', '[not applicable]')
) AS SOURCE
    ON TARGET.PATCH_KEY = SOURCE.PATCH_KEY

WHEN NOT MATCHED THEN
    INSERT
    (
        PATCH_KEY,
        PATCH_ID,
        PATCH_NAME
    )
    VALUES
    (
        SOURCE.PATCH_KEY,
        SOURCE.PATCH_ID,
        SOURCE.PATCH_NAME
    );

    select * from lanternfall.dwh.DIM_PATCH;