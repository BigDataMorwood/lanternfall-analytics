USE ROLE SYSADMIN;

use schema LANTERNFALL.ERROR;


MERGE INTO LANTERNFALL.ERROR.DATA_QUALITY_EXCEPTION AS TARGET
    USING LANTERNFALL.STAGING.VW_FACT_ENCOUNTER_EXCEPTIONS AS SOURCE
        ON  TARGET.TARGET_TABLE      = SOURCE.TARGET_TABLE
        AND TARGET.SOURCE_TABLE     = SOURCE.SOURCE_TABLE
        AND TARGET.SOURCE_FILE      = SOURCE.SOURCE_FILE
        AND TARGET.SOURCE_ROW_NUMBER = SOURCE.SOURCE_ROW_NUMBER
        AND TARGET.FILE_CONTENT_KEY = SOURCE.FILE_CONTENT_KEY
        AND TARGET.RULE_CODE        = SOURCE.RULE_CODE

    -- =========================================================
    -- Existing exception detected again
    -- =========================================================
    
    WHEN MATCHED THEN
    
        UPDATE SET
            TARGET.LAST_DETECTED_AT = CURRENT_TIMESTAMP(),
            TARGET.STATUS           = 'OPEN',
            TARGET.RESOLVED_AT      = NULL
    
    -- =========================================================
    -- Newly detected exception
    -- =========================================================
    
    WHEN NOT MATCHED THEN
    
        INSERT
        (
            TARGET_TABLE,
            SOURCE_TABLE,
            BUSINESS_KEY,
            COLUMN_NAME,
            RULE_CODE,
            SEVERITY,
            ERROR_MESSAGE,
            RECORD_DATA,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED,
            LOAD_TIME
        )
    
        VALUES
        (
            SOURCE.TARGET_TABLE,
            SOURCE.SOURCE_TABLE,
            SOURCE.BUSINESS_KEY,
            SOURCE.COLUMN_NAME,
            SOURCE.RULE_CODE,
            SOURCE.SEVERITY,
            SOURCE.ERROR_MESSAGE,
            SOURCE.RECORD_DATA,
            SOURCE.SOURCE_FILE,
            SOURCE.SOURCE_ROW_NUMBER,
            SOURCE.FILE_CONTENT_KEY,
            SOURCE.FILE_MODIFIED,
            SOURCE.LOAD_TIME
        );