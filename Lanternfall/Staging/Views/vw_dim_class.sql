use role sysadmin;

use lanternfall.staging;

create or replace view lanternfall.staging.vw_dim_class
copy grants
as

    SELECT
            CHARACTER_CLASS AS CLASS_ID,
            CHARACTER_CLASS AS CLASS_NAME,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_CHARACTER_REGISTRY
        WHERE CHARACTER_CLASS IS NOT NULL
    
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY CHARACTER_CLASS
            ORDER BY
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_class;