
´
	README.mdr# lanternfall-analytics
End-to-end Snowflake data engineering and analytics project for a fictional MMORPG studio
*
ä˛ÅŸ 9511ed1bc338fb6aea3017dfce8aeceb
£
+infrastructure/aws/s3_read_only_policy.json«{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "ListLanternfallBucket",
            "Effect": "Allow",
            "Action": [
                "s3:ListBucket",
                "s3:GetBucketLocation"
            ],
            "Resource": "arn:aws:s3:::<S3_BUCKET_NAME>"
        },
        {
            "Sid": "ReadLanternfallObjects",
            "Effect": "Allow",
            "Action": [
                "s3:GetObject",
                "s3:GetObjectVersion"
            ],
            "Resource": "arn:aws:s3:::<S3_BUCKET_NAME>/*"
        }
    ]
}*
∞ÅÇŸ 28e4aeb10a7886c60970bc4ccc5a4039
†
.infrastructure/aws/snowflake_trust_policy.json¡
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "AllowSnowflakeAssumeRole",
            "Effect": "Allow",
            "Principal": {
                "AWS": "<STORAGE_AWS_IAM_USER_ARN>"
            },
            "Action": "sts:AssumeRole",
            "Condition": {
                "StringEquals": {
                    "sts:ExternalId": "<STORAGE_AWS_EXTERNAL_ID>"
                }
            }
        }
    ]
}*
éÅÇŸ 4a97fe4c8cb3f1b7ab3a2cecf46953ce
Á

scratchPad.sql®
FACT_ENCOUNTER
FACT_ENCOUNTER_PARTICIPATION;

SELECT * FROM LANTERNFALL.RAW.vw_encounter;




SELECT 
    e.ATTEMPT_ID,
    COALESCE(db.boss_key, -1) as BOSS_KEY,
    e.BOSS_ID,
    COALESCE(dd.difficulty_key, -1) as DIFFICULTY_KEY,
    e.DIFFICULTY,
    COALESCE(deo.outcome_key, -1) as OUTCOME_KEY,
    e.outcome,
    COALESCE(dp.patch_key, -1) as PATCH_KEY,
    e.patch,
    e.count_participants,
    e.started_at,
    e.ended_at,
    timediff(second, e.started_at, e.ended_at) as encounter_length_seconds,
    
    e.source_file,
    e.source_row_number,
    e.file_content_key,
    e.file_modified,
    e.load_time
FROM LANTERNFALL.RAW.vw_encounter e

left join lanternfall.dwh.dim_boss db
    on e.boss_id = db.boss_id
left join lanternfall.dwh.dim_dungeon ddun
    on db.dungeon_id = ddun.dungeon_id
left join lanternfall.dwh.dim_difficulty dd
    on e.difficulty = dd.difficulty_id
left join lanternfall.dwh.dim_encounter_outcome deo
    on e.outcome = deo.outcome_id
left join lanternfall.dwh.dim_patch dp
    on e.patch = dp.patch_id;
left join lanternfall.dwh.dim_date dd
left join lanternfall.dwh.dim_time dt

;
select * from lanternfall.dwh.dim_encounter_outcome;

select * from  lanternfall.dwh.dim_boss db;
select * from  lanternfall.dwh.dim_dungeon ddun;

select * from lanternfall.dwh.dim_difficulty dd;*
–◊ëŸ fa85f62b2014f1c400f2821c9e1295d9
 
DWH/Dim_and_fact_planning.sql¸DIM_CHARACTER -- done
DIM_CLASS -- done
DIM_REGION -- done
DIM_DUNGEON -- done
DIM_BOSS -- done
DIM_GUILD -- done
DIM_GUILD_EVENT_TYPE -- done
DIM_DIFFICULTY -- done
DIM_ENCOUNTER_OUTCOME -- done
DIM_PATCH -- done
DIM_DATE -- done
DIM_TIME -- done

FACT_CHARACTER_STATE_CHANGE
FACT_DUNGEON_RECOMMENDED_LEVEL
FACT_GUILD_MEMBERSHIP_EVENT
FACT_ENCOUNTER
FACT_ENCOUNTER_PARTICIPATION;*
‰ÃëŸ 4a6c5d255bae95664c7b8c1dc08d854c
–(
DWH/Dimensions/DimDate.sqlÖ(USE ROLE SYSADMIN;


SET START_DATE = '2020-01-01'::DATE;
SET END_DATE   = '2040-12-31'::DATE;

CREATE TABLE IF NOT EXISTS LANTERNFALL.DWH.DIM_DATE AS

    WITH DATE_SERIES AS
    (
        SELECT
            DATEADD(
                DAY,
                ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1,
                $START_DATE
            )::DATE AS FULL_DATE
    
        -- Generates up to 100,000 days from START_DATE.
        FROM TABLE(GENERATOR(ROWCOUNT => 100000))
    ),
    
    DATE_PARTS AS
    (
        SELECT
            FULL_DATE,
            YEAR(FULL_DATE) AS CALENDAR_YEAR,
            MONTH(FULL_DATE) AS MONTH_NUMBER,
            QUARTER(FULL_DATE) AS CALENDAR_QUARTER_NUMBER,
            DAYOFWEEKISO(FULL_DATE) AS DAY_OF_WEEK_NUMBER,
    
            -- July becomes financial month 1.
            -- Financial years are named by their ending year.
            DATEADD(MONTH, 6, FULL_DATE)::DATE AS FINANCIAL_DATE
    
        FROM DATE_SERIES
        WHERE FULL_DATE <= $END_DATE
    )
    
    SELECT
        -- Date identity.
        TO_NUMBER(TO_CHAR(FULL_DATE, 'YYYYMMDD')) AS DATE_KEY,
        FULL_DATE,
    
        -- Calendar year and quarter.
        CALENDAR_YEAR,
        CALENDAR_QUARTER_NUMBER,
        'Q' || CALENDAR_QUARTER_NUMBER AS CALENDAR_QUARTER_NAME,
        CALENDAR_YEAR || '-Q' || CALENDAR_QUARTER_NUMBER
            AS CALENDAR_YEAR_QUARTER,
    
        -- Month attributes.
        MONTH_NUMBER,
        MONTHNAME(FULL_DATE) AS MONTH_SHORT_NAME,
    
        DECODE(
            MONTH_NUMBER,
            1, 'January',
            2, 'February',
            3, 'March',
            4, 'April',
            5, 'May',
            6, 'June',
            7, 'July',
            8, 'August',
            9, 'September',
            10, 'October',
            11, 'November',
            12, 'December'
        ) AS MONTH_NAME,
    
        CALENDAR_YEAR * 100 + MONTH_NUMBER AS YEAR_MONTH_KEY,
        TO_CHAR(FULL_DATE, 'MON YYYY') AS MONTH_YEAR_LABEL,
    
        -- Day attributes. Monday = 1, Sunday = 7.
        DAYOFMONTH(FULL_DATE) AS DAY_OF_MONTH,
        DAYOFYEAR(FULL_DATE) AS DAY_OF_YEAR,
        DAY_OF_WEEK_NUMBER,
        DAYNAME(FULL_DATE) AS DAY_SHORT_NAME,
    
        DECODE(
            DAY_OF_WEEK_NUMBER,
            1, 'Monday',
            2, 'Tuesday',
            3, 'Wednesday',
            4, 'Thursday',
            5, 'Friday',
            6, 'Saturday',
            7, 'Sunday'
        ) AS DAY_NAME,
    
        DAY_OF_WEEK_NUMBER IN (6, 7) AS IS_WEEKEND,
    
        -- ISO weeks.
        WEEKISO(FULL_DATE) AS ISO_WEEK_NUMBER,
        YEAROFWEEKISO(FULL_DATE) AS ISO_WEEK_YEAR,
    
        YEAROFWEEKISO(FULL_DATE) * 100 + WEEKISO(FULL_DATE)
            AS ISO_YEAR_WEEK_KEY,
    
        YEAROFWEEKISO(FULL_DATE)
            || '-W'
            || LPAD(TO_VARCHAR(WEEKISO(FULL_DATE)), 2, '0')
            AS ISO_YEAR_WEEK_LABEL,
    
        -- Calendar boundaries.
        DATEADD(
            DAY,
            1 - DAY_OF_WEEK_NUMBER,
            FULL_DATE
        )::DATE AS WEEK_START_DATE,
    
        DATEADD(
            DAY,
            7 - DAY_OF_WEEK_NUMBER,
            FULL_DATE
        )::DATE AS WEEK_END_DATE,
    
        DATE_TRUNC('MONTH', FULL_DATE)::DATE AS MONTH_START_DATE,
        LAST_DAY(FULL_DATE, 'MONTH') AS MONTH_END_DATE,
    
        DATE_TRUNC('QUARTER', FULL_DATE)::DATE AS QUARTER_START_DATE,
        LAST_DAY(FULL_DATE, 'QUARTER') AS QUARTER_END_DATE,
    
        DATE_TRUNC('YEAR', FULL_DATE)::DATE AS YEAR_START_DATE,
        LAST_DAY(FULL_DATE, 'YEAR') AS YEAR_END_DATE,
    
        -- Calendar boundary flags.
        FULL_DATE = LAST_DAY(FULL_DATE, 'MONTH') AS IS_MONTH_END,
        FULL_DATE = LAST_DAY(FULL_DATE, 'QUARTER') AS IS_QUARTER_END,
        FULL_DATE = LAST_DAY(FULL_DATE, 'YEAR') AS IS_YEAR_END,
    
        -- Australian financial year.
        YEAR(FINANCIAL_DATE) AS FINANCIAL_YEAR,
        'FY' || YEAR(FINANCIAL_DATE) AS FINANCIAL_YEAR_LABEL,
    
        MONTH(FINANCIAL_DATE) AS FINANCIAL_MONTH_NUMBER,
        QUARTER(FINANCIAL_DATE) AS FINANCIAL_QUARTER_NUMBER,
    
        'FY' || YEAR(FINANCIAL_DATE)
            || '-Q' || QUARTER(FINANCIAL_DATE)
            AS FINANCIAL_YEAR_QUARTER,
    
        DATE_FROM_PARTS(
            YEAR(FINANCIAL_DATE) - 1,
            7,
            1
        ) AS FINANCIAL_YEAR_START_DATE,
    
        DATE_FROM_PARTS(
            YEAR(FINANCIAL_DATE),
            6,
            30
        ) AS FINANCIAL_YEAR_END_DATE
    
    FROM DATE_PARTS;
    
    
    COMMENT ON TABLE LANTERNFALL.DWH.DIM_DATE
        IS 'Calendar dates with ISO weeks and July-June financial years, named by ending year';
    
    
    -- Validate the generated range and uniqueness.
    SELECT
        DATEDIFF(DAY, $START_DATE, $END_DATE) + 1 AS EXPECTED_ROWS,
        COUNT(*) AS ACTUAL_ROWS,
        COUNT(DISTINCT DATE_KEY) AS DISTINCT_KEYS,
        MIN(FULL_DATE) AS FIRST_DATE,
        MAX(FULL_DATE) AS LAST_DATE
    FROM LANTERNFALL.DWH.DIM_DATE;
    
    
    -- Inspect the result.
    SELECT *
    FROM LANTERNFALL.DWH.DIM_DATE
    ORDER BY DATE_KEY;*
«·éŸ a557f874da21984da35bc86c05e6fd8e
È
DWH/Dimensions/DimTime.sqlûUSE ROLE SYSADMIN;

CREATE TABLE IF NOT EXISTS LANTERNFALL.DWH.DIM_TIME AS
    WITH MINUTE_SERIES AS
    (
        SELECT
            ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1 AS MINUTE_OF_DAY
        FROM TABLE(GENERATOR(ROWCOUNT => 1440))
    ),
    
    TIME_PARTS AS
    (
        SELECT
            MINUTE_OF_DAY,
            FLOOR(MINUTE_OF_DAY / 60)::INT AS HOUR_24,
            MOD(MINUTE_OF_DAY, 60)::INT AS MINUTE_OF_HOUR
        FROM MINUTE_SERIES
    )
    
    SELECT
        HOUR_24 * 100 + MINUTE_OF_HOUR AS TIME_KEY,
        TIME_FROM_PARTS(HOUR_24, MINUTE_OF_HOUR, 0) AS TIME_VALUE,
    
        LPAD(TO_VARCHAR(HOUR_24), 2, '0')
            || LPAD(TO_VARCHAR(MINUTE_OF_HOUR), 2, '0')
            AS TIME_HHMM,
    
        LPAD(TO_VARCHAR(HOUR_24), 2, '0')
            || ':'
            || LPAD(TO_VARCHAR(MINUTE_OF_HOUR), 2, '0')
            AS TIME_LABEL_24,
    
        MOD(HOUR_24 + 11, 12) + 1 AS HOUR_12,
        HOUR_24,
        MINUTE_OF_HOUR,
        MINUTE_OF_DAY,
    
        IFF(HOUR_24 < 12, 'AM', 'PM') AS AM_PM,
    
        TO_VARCHAR(MOD(HOUR_24 + 11, 12) + 1)
            || ':'
            || LPAD(TO_VARCHAR(MINUTE_OF_HOUR), 2, '0')
            || IFF(HOUR_24 < 12, ' AM', ' PM')
            AS TIME_LABEL_12,
    
        HOUR_24 * 100 AS HOUR_START_TIME_KEY,
    
        HOUR_24 * 100
            + FLOOR(MINUTE_OF_HOUR / 15)::INT * 15
            AS QUARTER_HOUR_START_TIME_KEY,
    
        HOUR_24 * 100
            + FLOOR(MINUTE_OF_HOUR / 30)::INT * 30
            AS HALF_HOUR_START_TIME_KEY
    
    FROM TIME_PARTS;*
∏‡éŸ 94ce510a33a85a49cd8d5d6b8ebb684a
ã
)Staging/MergeStatements/DimPatchMerge.sql±USE ROLE SYSADMIN;

MERGE INTO LANTERNFALL.DWH.DIM_PATCH AS TARGET
USING LANTERNFALL.STAGING.VW_DIM_PATCH AS SOURCE
    ON TARGET.PATCH_ID = SOURCE.PATCH_ID

WHEN MATCHED
    AND TARGET.PATCH_NAME IS DISTINCT FROM SOURCE.PATCH_NAME
THEN UPDATE SET
    TARGET.PATCH_NAME        = SOURCE.PATCH_NAME,
    TARGET.DATE_UPDATED      = CURRENT_TIMESTAMP(),
    TARGET.SOURCE_FILE       = SOURCE.SOURCE_FILE,
    TARGET.SOURCE_ROW_NUMBER = SOURCE.SOURCE_ROW_NUMBER,
    TARGET.FILE_CONTENT_KEY  = SOURCE.FILE_CONTENT_KEY,
    TARGET.FILE_MODIFIED     = SOURCE.FILE_MODIFIED

WHEN NOT MATCHED THEN
    INSERT
    (
        PATCH_ID,
        PATCH_NAME,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    )
    VALUES
    (
        SOURCE.PATCH_ID,
        SOURCE.PATCH_NAME,
        SOURCE.SOURCE_FILE,
        SOURCE.SOURCE_ROW_NUMBER,
        SOURCE.FILE_CONTENT_KEY,
        SOURCE.FILE_MODIFIED
    );*
À‹éŸ b698c4ef2106ff05bf70fcdbb9ad4708
Í

DWH/Dimensions/DimPatch.sqlû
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

    select * from lanternfall.dwh.DIM_PATCH;*
Ω‹éŸ cddd5d55cbcf26f70537fb3fa0fa8006
Ø
Staging/Views/vw_dim_patch.sql‡use role sysadmin;

use lanternfall.staging;

create or replace view lanternfall.staging.vw_dim_patch
copy grants
as

    SELECT
            PATCH as PATCH_ID,
            PATCH as PATCH_NAME,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_ENCOUNTER
        WHERE PATCH IS NOT NULL
        
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY PATCH
            ORDER BY
                FILE_MODIFIED DESC NULLS LAST,
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_patch;*
¸€éŸ 8881bd64a88ff827bfef6ea5db4317f6
Õ
&DWH/Dimensions/DimEncounterOutcome.sqlˆ
use role Sysadmin;

use Lanternfall.dwh;

CREATE TABLE IF NOT EXISTS LANTERNFALL.DWH.DIM_ENCOUNTER_OUTCOME
(
    OUTCOME_KEY           INT AUTOINCREMENT START 10 INCREMENT 1 ORDER
                                NOT NULL,
    OUTCOME_ID            VARCHAR NOT NULL,
    OUTCOME_NAME            VARCHAR NOT NULL,
    
    DATE_INSERTED      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DATE_UPDATED       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),

    SOURCE_FILE        VARCHAR,
    SOURCE_ROW_NUMBER  INT,
    FILE_CONTENT_KEY   VARCHAR,
    FILE_MODIFIED      TIMESTAMP_NTZ,

    CONSTRAINT DIM_ENCOUNTER_OUTCOME PRIMARY KEY (OUTCOME_KEY)
)
COMMENT = 'Encounter Outcomes, initially inferred from encounter_service data';


-- Initial seeding
MERGE INTO LANTERNFALL.DWH.DIM_ENCOUNTER_OUTCOME AS TARGET
USING
(
    SELECT
        COLUMN1::INT     AS OUTCOME_KEY,
        COLUMN2::VARCHAR AS OUTCOME_ID,
        COLUMN3::VARCHAR AS OUTCOME_NAME
    FROM VALUES
        (-1, '__UNKNOWN__',        '[unknown]'),
        (-2, '__NOT_APPLICABLE__', '[not applicable]')
) AS SOURCE
    ON TARGET.OUTCOME_KEY = SOURCE.OUTCOME_KEY

WHEN NOT MATCHED THEN
    INSERT
    (
        OUTCOME_KEY,
        OUTCOME_ID,
        OUTCOME_NAME
    )
    VALUES
    (
        SOURCE.OUTCOME_KEY,
        SOURCE.OUTCOME_ID,
        SOURCE.OUTCOME_NAME
    );

    select * from lanternfall.dwh.DIM_ENCOUNTER_OUTCOME;*
ö÷éŸ 16c0bfbea52f46b9f95609ab145d48bd
¬
4Staging/MergeStatements/DimEncounterOutcomeMerge.sql›USE ROLE SYSADMIN;

MERGE INTO LANTERNFALL.DWH.DIM_ENCOUNTER_OUTCOME AS TARGET
USING LANTERNFALL.STAGING.VW_DIM_ENCOUNTER_OUTCOME AS SOURCE
    ON TARGET.OUTCOME_ID = SOURCE.OUTCOME_ID

WHEN MATCHED
    AND TARGET.OUTCOME_NAME IS DISTINCT FROM SOURCE.OUTCOME_NAME
THEN UPDATE SET
    TARGET.OUTCOME_NAME        = SOURCE.OUTCOME_NAME,
    TARGET.DATE_UPDATED      = CURRENT_TIMESTAMP(),
    TARGET.SOURCE_FILE       = SOURCE.SOURCE_FILE,
    TARGET.SOURCE_ROW_NUMBER = SOURCE.SOURCE_ROW_NUMBER,
    TARGET.FILE_CONTENT_KEY  = SOURCE.FILE_CONTENT_KEY,
    TARGET.FILE_MODIFIED     = SOURCE.FILE_MODIFIED

WHEN NOT MATCHED THEN
    INSERT
    (
        OUTCOME_ID,
        OUTCOME_NAME,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    )
    VALUES
    (
        SOURCE.OUTCOME_ID,
        SOURCE.OUTCOME_NAME,
        SOURCE.SOURCE_FILE,
        SOURCE.SOURCE_ROW_NUMBER,
        SOURCE.FILE_CONTENT_KEY,
        SOURCE.FILE_MODIFIED
    );*
Ú‘éŸ 4d52e4a277eb1c20f894a136f2e47963
ﬂ
*Staging/Views/vw_dim_encounter_outcome.sqlÑuse role sysadmin;

use lanternfall.staging;

create or replace view lanternfall.staging.vw_dim_encounter_outcome
copy grants
as

    SELECT
            OUTCOME as OUTCOME_ID,
            OUTCOME as OUTCOME_NAME,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_ENCOUNTER
        WHERE OUTCOME IS NOT NULL
        
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY OUTCOME
            ORDER BY
                FILE_MODIFIED DESC NULLS LAST,
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_encounter_outcome;*
§”éŸ 48610cb6bce2b2b15871735cad8eb7af
â
#Staging/Views/vw_dim_difficulty.sqlµuse role sysadmin;

use lanternfall.staging;

select * from lanternfall.raw.vw_encounter;

create or replace view lanternfall.staging.vw_dim_difficulty
copy grants
as

    SELECT
            DIFFICULTY as DIFFICULTY_ID,
            DIFFICULTY as DIFFICULTY_NAME,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_ENCOUNTER
        WHERE DIFFICULTY IS NOT NULL
        
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY DIFFICULTY
            ORDER BY
                FILE_MODIFIED DESC NULLS LAST,
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_difficulty;*
√—éŸ 20992072061594c672283d2965060b71
Ã
.Staging/MergeStatements/DimDifficultyMerge.sqlÌUSE ROLE SYSADMIN;

MERGE INTO LANTERNFALL.DWH.DIM_DIFFICULTY AS TARGET
USING LANTERNFALL.STAGING.VW_DIM_DIFFICULTY AS SOURCE
    ON TARGET.DIFFICULTY_ID = SOURCE.DIFFICULTY_ID

WHEN MATCHED
    AND TARGET.DIFFICULTY_NAME IS DISTINCT FROM SOURCE.DIFFICULTY_NAME
THEN UPDATE SET
    TARGET.DIFFICULTY_NAME        = SOURCE.DIFFICULTY_NAME,
    TARGET.DATE_UPDATED      = CURRENT_TIMESTAMP(),
    TARGET.SOURCE_FILE       = SOURCE.SOURCE_FILE,
    TARGET.SOURCE_ROW_NUMBER = SOURCE.SOURCE_ROW_NUMBER,
    TARGET.FILE_CONTENT_KEY  = SOURCE.FILE_CONTENT_KEY,
    TARGET.FILE_MODIFIED     = SOURCE.FILE_MODIFIED

WHEN NOT MATCHED THEN
    INSERT
    (
        DIFFICULTY_ID,
        DIFFICULTY_NAME,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    )
    VALUES
    (
        SOURCE.DIFFICULTY_ID,
        SOURCE.DIFFICULTY_NAME,
        SOURCE.SOURCE_FILE,
        SOURCE.SOURCE_ROW_NUMBER,
        SOURCE.FILE_CONTENT_KEY,
        SOURCE.FILE_MODIFIED
    );*
†—éŸ c1b4eb1d5050fbce20b5b1532684ebbd
”
 DWH/Dimensions/DimDIfficulty.sqlÇuse role Sysadmin;

use Lanternfall.dwh;

CREATE TABLE IF NOT EXISTS LANTERNFALL.DWH.DIM_DIFFICULTY
(
    DIFFICULTY_KEY           INT AUTOINCREMENT START 10 INCREMENT 1 ORDER
                                NOT NULL,
    DIFFICULTY_ID            VARCHAR NOT NULL,
    DIFFICULTY_NAME            VARCHAR NOT NULL,
    
    DATE_INSERTED      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DATE_UPDATED       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),

    SOURCE_FILE        VARCHAR,
    SOURCE_ROW_NUMBER  INT,
    FILE_CONTENT_KEY   VARCHAR,
    FILE_MODIFIED      TIMESTAMP_NTZ,

    CONSTRAINT PK_DIM_DIFFICULTY PRIMARY KEY (DIFFICULTY_KEY)
)
COMMENT = 'Difficulty, initially inferred from encounter_service data';


-- Initial seeding
MERGE INTO LANTERNFALL.DWH.DIM_DIFFICULTY AS TARGET
USING
(
    SELECT
        COLUMN1::INT     AS DIFFICULTY_KEY,
        COLUMN2::VARCHAR AS DIFFICULTY_ID,
        COLUMN3::VARCHAR AS DIFFICULTY_NAME
    FROM VALUES
        (-1, '__UNKNOWN__',        '[unknown]'),
        (-2, '__NOT_APPLICABLE__', '[not applicable]')
) AS SOURCE
    ON TARGET.DIFFICULTY_KEY = SOURCE.DIFFICULTY_KEY

WHEN NOT MATCHED THEN
    INSERT
    (
        DIFFICULTY_KEY,
        DIFFICULTY_ID,
        DIFFICULTY_NAME
    )
    VALUES
    (
        SOURCE.DIFFICULTY_KEY,
        SOURCE.DIFFICULTY_ID,
        SOURCE.DIFFICULTY_NAME
    );

    select * from lanternfall.dwh.DIM_DIFFICULTY;*
¨–éŸ 70ca9194e24ea480ff40c6878eb5d807
Ú
$DWH/Dimensions/DimGuildEventType.sqlùuse role Sysadmin;

use Lanternfall.dwh;

CREATE TABLE IF NOT EXISTS LANTERNFALL.DWH.DIM_GUILD_EVENT_TYPE
(
    EVENT_TYPE_KEY           INT AUTOINCREMENT START 10 INCREMENT 1 ORDER
                                NOT NULL,
    EVENT_TYPE_ID            VARCHAR NOT NULL,
    EVENT_TYPE_NAME            VARCHAR NOT NULL,
    
    DATE_INSERTED      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DATE_UPDATED       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),

    SOURCE_FILE        VARCHAR,
    SOURCE_ROW_NUMBER  INT,
    FILE_CONTENT_KEY   VARCHAR,
    FILE_MODIFIED      TIMESTAMP_NTZ,

    CONSTRAINT PK_DIM_GUILD_EVENT_TYPE PRIMARY KEY (EVENT_TYPE_KEY)
)
COMMENT = 'Guild event types, initially inferred from guild_membership data';


-- Initial seeding
MERGE INTO LANTERNFALL.DWH.DIM_GUILD_EVENT_TYPE AS TARGET
USING
(
    SELECT
        COLUMN1::INT     AS EVENT_TYPE_KEY,
        COLUMN2::VARCHAR AS EVENT_TYPE_ID,
        COLUMN3::VARCHAR AS EVENT_TYPE_NAME
    FROM VALUES
        (-1, '__UNKNOWN__',        '[unknown]'),
        (-2, '__NOT_APPLICABLE__', '[not applicable]')
) AS SOURCE
    ON TARGET.EVENT_TYPE_KEY = SOURCE.EVENT_TYPE_KEY

WHEN NOT MATCHED THEN
    INSERT
    (
        EVENT_TYPE_KEY,
        EVENT_TYPE_ID,
        EVENT_TYPE_NAME
    )
    VALUES
    (
        SOURCE.EVENT_TYPE_KEY,
        SOURCE.EVENT_TYPE_ID,
        SOURCE.EVENT_TYPE_NAME
    );


select * from lanternfall.dwh.DIM_GUILD_EVENT_TYPE;*
¨»éŸ 3edd32534e6c090f78501cda86b62e7d
ó	
2Staging/MergeStatements/DimGuildEventTypeMerge.sql¥USE ROLE SYSADMIN;

MERGE INTO LANTERNFALL.DWH.DIM_GUILD_EVENT_TYPE AS TARGET
USING LANTERNFALL.STAGING.VW_DIM_GUILD_EVENT_TYPE AS SOURCE
    ON TARGET.EVENT_TYPE_ID = SOURCE.EVENT_TYPE_ID

WHEN MATCHED
    AND TARGET.EVENT_TYPE_NAME IS DISTINCT FROM SOURCE.EVENT_TYPE_NAME
    
THEN UPDATE SET
    TARGET.EVENT_TYPE_NAME        = SOURCE.EVENT_TYPE_NAME,
    TARGET.DATE_UPDATED      = CURRENT_TIMESTAMP(),
    TARGET.SOURCE_FILE       = SOURCE.SOURCE_FILE,
    TARGET.SOURCE_ROW_NUMBER = SOURCE.SOURCE_ROW_NUMBER,
    TARGET.FILE_CONTENT_KEY  = SOURCE.FILE_CONTENT_KEY,
    TARGET.FILE_MODIFIED     = SOURCE.FILE_MODIFIED

WHEN NOT MATCHED THEN
    INSERT
    (
        EVENT_TYPE_ID,
        EVENT_TYPE_NAME,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    )
    VALUES
    (
        SOURCE.EVENT_TYPE_ID,
        SOURCE.EVENT_TYPE_NAME,
        SOURCE.SOURCE_FILE,
        SOURCE.SOURCE_ROW_NUMBER,
        SOURCE.FILE_CONTENT_KEY,
        SOURCE.FILE_MODIFIED
    );


select * from LANTERNFALL.DWH.DIM_GUILD_EVENT_TYPE;*
é»éŸ 31368232e4ed3ce50432199d6ffe5bed
ã
)Staging/Views/vw_dim_guild_event_type.sql±use role sysadmin;

use lanternfall.staging;

create or replace view lanternfall.staging.vw_dim_guild_event_type
copy grants
as

    SELECT
        EVENT_TYPE as EVENT_TYPE_ID,
        EVENT_TYPE as EVENT_TYPE_NAME,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    FROM LANTERNFALL.RAW.VW_GUILD_MEMBERSHIP
    
    QUALIFY ROW_NUMBER() OVER
    (
        PARTITION BY event_type_id
        ORDER BY
            FILE_MODIFIED DESC NULLS LAST,
            LOAD_TIME DESC NULLS LAST,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY
    ) = 1
;


select * from lanternfall.staging.vw_dim_guild_event_type;*
∫«éŸ 552501eb313c4a535cd14ff4ed45578d
∂
)Staging/MergeStatements/DimGuildMerge.sql‹USE ROLE SYSADMIN;

MERGE INTO LANTERNFALL.DWH.DIM_GUILD AS TARGET
USING LANTERNFALL.STAGING.VW_DIM_GUILD AS SOURCE
    ON TARGET.GUILD_ID = SOURCE.GUILD_ID

WHEN MATCHED
    AND TARGET.GUILD_NAME IS DISTINCT FROM SOURCE.GUILD_NAME
THEN UPDATE SET
    TARGET.GUILD_NAME        = SOURCE.GUILD_NAME,
    TARGET.DATE_UPDATED      = CURRENT_TIMESTAMP(),
    TARGET.SOURCE_FILE       = SOURCE.SOURCE_FILE,
    TARGET.SOURCE_ROW_NUMBER = SOURCE.SOURCE_ROW_NUMBER,
    TARGET.FILE_CONTENT_KEY  = SOURCE.FILE_CONTENT_KEY,
    TARGET.FILE_MODIFIED     = SOURCE.FILE_MODIFIED

WHEN NOT MATCHED THEN
    INSERT
    (
        GUILD_ID,
        GUILD_NAME,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    )
    VALUES
    (
        SOURCE.GUILD_ID,
        SOURCE.GUILD_NAME,
        SOURCE.SOURCE_FILE,
        SOURCE.SOURCE_ROW_NUMBER,
        SOURCE.FILE_CONTENT_KEY,
        SOURCE.FILE_MODIFIED
    );


select * from LANTERNFALL.DWH.DIM_GUILD;*
•¿éŸ edbe57c7f31526f54ba454e3d3a3af00
ˆ
Staging/Views/vw_dim_guild.sqlßuse role sysadmin;

use lanternfall.staging;

create or replace view lanternfall.staging.vw_dim_guild
copy grants
as

    SELECT
        GUILD_ID as GUILD_ID,
        GUILD_ID AS GUILD_NAME,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    FROM LANTERNFALL.RAW.VW_GUILD_MEMBERSHIP
    WHERE GUILD_ID IS NOT NULL
    
    QUALIFY ROW_NUMBER() OVER
    (
        PARTITION BY guild_ID
        ORDER BY
            FILE_MODIFIED DESC NULLS LAST,
            LOAD_TIME DESC NULLS LAST,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY
    ) = 1
;


select * from lanternfall.staging.vw_dim_guild;*
è¿éŸ 5172fc86e08137136e24e57589b8d22f
º
DWH/Dimensions/DimGuild.sql
use role Sysadmin;

use Lanternfall.dwh;

CREATE TABLE IF NOT EXISTS LANTERNFALL.DWH.DIM_GUILD
(
    GUILD_KEY            INT AUTOINCREMENT START 10 INCREMENT 1 ORDER
                                NOT NULL,
    GUILD_ID             VARCHAR NOT NULL,
    GUILD_NAME           VARCHAR NOT NULL,
    
    DATE_INSERTED      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DATE_UPDATED       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),

    SOURCE_FILE        VARCHAR,
    SOURCE_ROW_NUMBER  INT,
    FILE_CONTENT_KEY   VARCHAR,
    FILE_MODIFIED      TIMESTAMP_NTZ,

    CONSTRAINT PK_DIM_GUILD PRIMARY KEY (GUILD_KEY)
)
COMMENT = 'Guilds, initially inferred from guild_membership data';

select * from lanternfall.raw.vw_guild_membership;

-- Initial seeding
MERGE INTO LANTERNFALL.DWH.DIM_GUILD AS TARGET
USING
(
    SELECT
        COLUMN1::INT     AS GUILD_KEY,
        COLUMN2::VARCHAR AS GUILD_ID,
        COLUMN3::VARCHAR AS GUILD_NAME
    FROM VALUES
        (-1,'__UNKNOWN__','[unknown]'),
        (-2,'__NOT_APPLICABLE__','[not applicable]'),
        (1, '__NO_GUILD__', 'No guild')
)
AS SOURCE
    ON TARGET.GUILD_KEY = SOURCE.GUILD_KEY

WHEN NOT MATCHED THEN
    INSERT
    (
        GUILD_KEY,
        GUILD_ID,
        GUILD_NAME
    )
    VALUES
    (
        SOURCE.GUILD_KEY,
        SOURCE.GUILD_ID,
        SOURCE.GUILD_NAME
    );

    select * from lanternfall.dwh.DIM_GUILD;*
ûπéŸ 9d43d8109ca88a139767f17c590dd449
ò
(Staging/MergeStatements/DimBossMerge.sqløUSE ROLE SYSADMIN;

MERGE INTO LANTERNFALL.DWH.DIM_BOSS AS TARGET
USING LANTERNFALL.STAGING.VW_DIM_BOSS AS SOURCE
    ON TARGET.BOSS_ID = SOURCE.BOSS_ID

WHEN MATCHED
    AND 
    (
       TARGET.BOSS_NAME IS DISTINCT FROM SOURCE.BOSS_NAME
    OR TARGET.DUNGEON_ID IS DISTINCT FROM SOURCE.DUNGEON_ID
    OR TARGET.DUNGEON_NAME IS DISTINCT FROM SOURCE.DUNGEON_NAME
    OR TARGET.RECOMMENDED_LEVEL IS DISTINCT FROM SOURCE.RECOMMENDED_LEVEL
    )
THEN UPDATE SET
    TARGET.BOSS_NAME        = SOURCE.BOSS_NAME,
    TARGET.DUNGEON_ID        = SOURCE.DUNGEON_ID,
    TARGET.DUNGEON_NAME        = SOURCE.DUNGEON_NAME,
    TARGET.RECOMMENDED_LEVEL = SOURCE.RECOMMENDED_LEVEL,
    TARGET.DATE_UPDATED      = CURRENT_TIMESTAMP(),
    TARGET.SOURCE_FILE       = SOURCE.SOURCE_FILE,
    TARGET.SOURCE_ROW_NUMBER = SOURCE.SOURCE_ROW_NUMBER,
    TARGET.FILE_CONTENT_KEY  = SOURCE.FILE_CONTENT_KEY,
    TARGET.FILE_MODIFIED     = SOURCE.FILE_MODIFIED

WHEN NOT MATCHED THEN
    INSERT
    (
        BOSS_ID,
        BOSS_NAME,
        DUNGEON_ID,
        DUNGEON_NAME,
        RECOMMENDED_LEVEL,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    )
    VALUES
    (
        SOURCE.BOSS_ID,
        SOURCE.BOSS_NAME,
        SOURCE.DUNGEON_ID,
        SOURCE.DUNGEON_NAME,
        SOURCE.RECOMMENDED_LEVEL,
        SOURCE.SOURCE_FILE,
        SOURCE.SOURCE_ROW_NUMBER,
        SOURCE.FILE_CONTENT_KEY,
        SOURCE.FILE_MODIFIED
    );*
ì€çŸ ab5ec2bb2af2b868bc96553b09a8e383
•
+Staging/MergeStatements/DimDungeonMerge.sql…USE ROLE SYSADMIN;

MERGE INTO LANTERNFALL.DWH.DIM_DUNGEON AS TARGET
USING LANTERNFALL.STAGING.VW_DIM_DUNGEON AS SOURCE
    ON TARGET.DUNGEON_ID = SOURCE.DUNGEON_ID

WHEN MATCHED
    AND TARGET.DUNGEON_NAME IS DISTINCT FROM SOURCE.DUNGEON_NAME
THEN UPDATE SET
    TARGET.DUNGEON_NAME        = SOURCE.DUNGEON_NAME,
    TARGET.DATE_UPDATED      = CURRENT_TIMESTAMP(),
    TARGET.SOURCE_FILE       = SOURCE.SOURCE_FILE,
    TARGET.SOURCE_ROW_NUMBER = SOURCE.SOURCE_ROW_NUMBER,
    TARGET.FILE_CONTENT_KEY  = SOURCE.FILE_CONTENT_KEY,
    TARGET.FILE_MODIFIED     = SOURCE.FILE_MODIFIED

WHEN NOT MATCHED THEN
    INSERT
    (
        DUNGEON_ID,
        DUNGEON_NAME,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    )
    VALUES
    (
        SOURCE.DUNGEON_ID,
        SOURCE.DUNGEON_NAME,
        SOURCE.SOURCE_FILE,
        SOURCE.SOURCE_ROW_NUMBER,
        SOURCE.FILE_CONTENT_KEY,
        SOURCE.FILE_MODIFIED
    );*
≤÷çŸ b5d6da5c33c0a57fe328006d269f8581
ö
DWH/Dimensions/DimBoss.sqlœuse role Sysadmin;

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

    SOURCE_FILE        VARCHAR,
    SOURCE_ROW_NUMBER  INT,
    FILE_CONTENT_KEY   VARCHAR,
    FILE_MODIFIED      TIMESTAMP_NTZ,

    CONSTRAINT PK_DIM_BOSS PRIMARY KEY (BOSS_KEY)
)
COMMENT = 'Bosses, initially inferred from dungeon_catalogue data';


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
    FROM VALUES
    (
        -1,
        '__UNKNOWN__',
        '[unknown]',
        '__UNKNOWN__',
        '[unknown]',
        -1
    ),
    (
        -2,
        '__NOT_APPLICABLE__',
        '[not applicable]',
        '__NOT_APPLICABLE__',
        '[not applicable]',
        -2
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
        RECOMMENDED_LEVEL
    )
    VALUES
    (
        SOURCE.BOSS_KEY,
        SOURCE.BOSS_ID,
        SOURCE.BOSS_NAME,
        SOURCE.DUNGEON_ID,
        SOURCE.DUNGEON_NAME,
        SOURCE.RECOMMENDED_LEVEL
    );

    select * from lanternfall.dwh.DIM_BOSS;*
˝“çŸ 247a4acc5558726f9cb0b1c1b4540b17
ï
DWH/Dimensions/DimDungeon.sql«
use role Sysadmin;

use Lanternfall.dwh;

CREATE TABLE IF NOT EXISTS LANTERNFALL.DWH.DIM_DUNGEON
(
    DUNGEON_KEY           INT AUTOINCREMENT START 10 INCREMENT 1 ORDER
                                NOT NULL,
    DUNGEON_ID            VARCHAR NOT NULL,
    DUNGEON_NAME            VARCHAR NOT NULL,
    
    DATE_INSERTED      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DATE_UPDATED       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),

    SOURCE_FILE        VARCHAR,
    SOURCE_ROW_NUMBER  INT,
    FILE_CONTENT_KEY   VARCHAR,
    FILE_MODIFIED      TIMESTAMP_NTZ,

    CONSTRAINT PK_DIM_DUNGEON PRIMARY KEY (DUNGEON_KEY)
)
COMMENT = 'Dungeons, initially inferred from dungeon_catalogue data';


-- Initial seeding
MERGE INTO LANTERNFALL.DWH.DIM_DUNGEON AS TARGET
USING
(
    SELECT
        COLUMN1::INT     AS DUNGEON_KEY,
        COLUMN2::VARCHAR AS DUNGEON_ID,
        COLUMN3::VARCHAR AS DUNGEON_NAME
    FROM VALUES
        (-1, '__UNKNOWN__',        '[unknown]'),
        (-2, '__NOT_APPLICABLE__', '[not applicable]')
) AS SOURCE
    ON TARGET.DUNGEON_KEY = SOURCE.DUNGEON_KEY

WHEN NOT MATCHED THEN
    INSERT
    (
        DUNGEON_KEY,
        DUNGEON_ID,
        DUNGEON_NAME
    )
    VALUES
    (
        SOURCE.DUNGEON_KEY,
        SOURCE.DUNGEON_ID,
        SOURCE.DUNGEON_NAME
    );

    select * from lanternfall.dwh.DIM_DUNGEON;*
˘—çŸ 31196547fc201c2f25807511cd598172
˚
Staging/Views/vw_dim_boss.sql≠use role sysadmin;

use lanternfall.staging;

create or replace view lanternfall.staging.vw_dim_boss
copy grants
as

    SELECT
            BOSS_ID,
            BOSS_NAME,
            DUNGEON_ID,
            DUNGEON_NAME,
            RECOMMENDED_LEVEL,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_DUNGEON_CATALOGUE
    
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY BOSS_ID
            ORDER BY
                UPDATED_AT DESC NULLS LAST,
                FILE_MODIFIED DESC NULLS LAST,
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_boss;*
∑ÃçŸ 1a7d65bf1603aa6dd8f40c54d3f8be50
Ò
 Staging/Views/vw_dim_dungeon.sql†use role sysadmin;

use lanternfall.staging;

select * from lanternfall.raw.vw_dungeon_catalogue;

create or replace view lanternfall.staging.vw_dim_dungeon
copy grants
as

    SELECT
            DUNGEON_ID,
            DUNGEON_NAME,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_DUNGEON_CATALOGUE
    
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY DUNGEON_ID
            ORDER BY
                UPDATED_AT DESC NULLS LAST,
                FILE_MODIFIED DESC NULLS LAST,
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_dungeon;*
± çŸ e13ae03ebe511cfcca468558fcbeb822
ë
-Staging/MergeStatements/DimCharacterMerge.sql≥USE ROLE SYSADMIN;


MERGE INTO LANTERNFALL.DWH.DIM_CHARACTER AS TARGET
USING LANTERNFALL.STAGING.VW_DIM_CHARACTER AS SOURCE
    ON TARGET.CHARACTER_ID = SOURCE.CHARACTER_ID

WHEN MATCHED
    AND (
           TARGET.DISPLAY_NAME IS DISTINCT FROM SOURCE.DISPLAY_NAME
        OR TARGET.CLASS        IS DISTINCT FROM SOURCE.CLASS
        OR TARGET.GUILD_ID     IS DISTINCT FROM SOURCE.GUILD_ID
        OR TARGET.LEVEL        IS DISTINCT FROM SOURCE.LEVEL
        OR TARGET.REGION       IS DISTINCT FROM SOURCE.REGION
    )
THEN UPDATE SET
    TARGET.DISPLAY_NAME      = SOURCE.DISPLAY_NAME,
    TARGET.CLASS             = SOURCE.CLASS,
    TARGET.GUILD_ID          = SOURCE.GUILD_ID,
    TARGET.LEVEL             = SOURCE.LEVEL,
    TARGET.REGION            = SOURCE.REGION,
    TARGET.DATE_UPDATED      = CURRENT_TIMESTAMP(),
    TARGET.SOURCE_FILE       = SOURCE.SOURCE_FILE,
    TARGET.SOURCE_ROW_NUMBER = SOURCE.SOURCE_ROW_NUMBER,
    TARGET.FILE_CONTENT_KEY  = SOURCE.FILE_CONTENT_KEY,
    TARGET.FILE_MODIFIED     = SOURCE.FILE_MODIFIED

WHEN NOT MATCHED THEN
    INSERT
    (
        CHARACTER_ID,
        DISPLAY_NAME,
        CLASS,
        GUILD_ID,
        LEVEL,
        REGION,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    )
    VALUES
    (
        SOURCE.CHARACTER_ID,
        SOURCE.DISPLAY_NAME,
        SOURCE.CLASS,
        SOURCE.GUILD_ID,
        SOURCE.LEVEL,
        SOURCE.REGION,
        SOURCE.SOURCE_FILE,
        SOURCE.SOURCE_ROW_NUMBER,
        SOURCE.FILE_CONTENT_KEY,
        SOURCE.FILE_MODIFIED
    );*
£≈çŸ 8eca65af1f04075de8eb5a539198cc7f
ã
)Staging/MergeStatements/DimClassMerge.sql±USE ROLE SYSADMIN;

MERGE INTO LANTERNFALL.DWH.DIM_CLASS AS TARGET
USING LANTERNFALL.STAGING.VW_DIM_CLASS AS SOURCE
    ON TARGET.CLASS_ID = SOURCE.CLASS_ID

WHEN MATCHED
    AND TARGET.CLASS_NAME IS DISTINCT FROM SOURCE.CLASS_NAME
THEN UPDATE SET
    TARGET.CLASS_NAME        = SOURCE.CLASS_NAME,
    TARGET.DATE_UPDATED      = CURRENT_TIMESTAMP(),
    TARGET.SOURCE_FILE       = SOURCE.SOURCE_FILE,
    TARGET.SOURCE_ROW_NUMBER = SOURCE.SOURCE_ROW_NUMBER,
    TARGET.FILE_CONTENT_KEY  = SOURCE.FILE_CONTENT_KEY,
    TARGET.FILE_MODIFIED     = SOURCE.FILE_MODIFIED

WHEN NOT MATCHED THEN
    INSERT
    (
        CLASS_ID,
        CLASS_NAME,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    )
    VALUES
    (
        SOURCE.CLASS_ID,
        SOURCE.CLASS_NAME,
        SOURCE.SOURCE_FILE,
        SOURCE.SOURCE_ROW_NUMBER,
        SOURCE.FILE_CONTENT_KEY,
        SOURCE.FILE_MODIFIED
    );*
ê√çŸ 2650b2e54e96f3f8cf31bc20809f3425
∏
"Staging/Views/vw_dim_character.sqlÂuse role sysadmin;

use lanternfall.staging;

select * from lanternfall.raw.vw_character_registry;

create or replace view lanternfall.staging.vw_dim_character
copy grants
as

    SELECT
            CHARACTER_ID AS CHARACTER_ID,
            DISPLAY_NAME,
            CHARACTER_CLASS as CLASS,
            COALESCE(guild_id, 'NO_GUILD') AS GUILD_ID,
            LEVEL,
            REGION,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_CHARACTER_REGISTRY
    
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY CHARACTER_ID
            ORDER BY
                UPDATED_AT DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_character;*
ì¡çŸ 74d1da9e5ce9943d28cd1de3daf05cc4
Ã
DWH/Dimensions/DimCharacter.sql¸select * from lanternfall.staging.vw_dim_character;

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

    select * from lanternfall.dwh.DIM_CHARACTER;*
≥æçŸ 60064eda062e648ab0f2a1d6e1273527
 
*Staging/MergeStatements/DimRegionMerge.sqlÔUSE ROLE SYSADMIN;

select * from LANTERNFALL.STAGING.VW_DIM_REGION;

MERGE INTO LANTERNFALL.DWH.DIM_REGION AS TARGET
USING LANTERNFALL.STAGING.VW_DIM_REGION AS SOURCE
    ON TARGET.REGION_ID = SOURCE.REGION_ID

WHEN MATCHED
    AND TARGET.REGION_NAME IS DISTINCT FROM SOURCE.REGION_NAME
THEN UPDATE SET
    TARGET.REGION_NAME        = SOURCE.REGION_NAME,
    TARGET.DATE_UPDATED      = CURRENT_TIMESTAMP(),
    TARGET.SOURCE_FILE       = SOURCE.SOURCE_FILE,
    TARGET.SOURCE_ROW_NUMBER = SOURCE.SOURCE_ROW_NUMBER,
    TARGET.FILE_CONTENT_KEY  = SOURCE.FILE_CONTENT_KEY,
    TARGET.FILE_MODIFIED     = SOURCE.FILE_MODIFIED

WHEN NOT MATCHED THEN
    INSERT
    (
        REGION_ID,
        REGION_NAME,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED
    )
    VALUES
    (
        SOURCE.REGION_ID,
        SOURCE.REGION_NAME,
        SOURCE.SOURCE_FILE,
        SOURCE.SOURCE_ROW_NUMBER,
        SOURCE.FILE_CONTENT_KEY,
        SOURCE.FILE_MODIFIED
    );*
∂®çŸ 8fd2861ca724a1f097c648382c2b93fc
 
Staging/Views/vw_dim_region.sql˙use role sysadmin;

use lanternfall.staging;

select * from lanternfall.raw.vw_character_registry;

create or replace view lanternfall.staging.vw_dim_region
copy grants
as

    SELECT
            "REGION" AS REGION_ID,
            "REGION" AS REGION_NAME,
            SOURCE_FILE,
            SOURCE_ROW_NUMBER,
            FILE_CONTENT_KEY,
            FILE_MODIFIED
        FROM LANTERNFALL.RAW.VW_CHARACTER_REGISTRY
        WHERE "REGION" IS NOT NULL
    
        QUALIFY ROW_NUMBER() OVER
        (
            PARTITION BY REGION
            ORDER BY
                LOAD_TIME DESC NULLS LAST,
                SOURCE_FILE,
                SOURCE_ROW_NUMBER,
                FILE_CONTENT_KEY
        ) = 1
;


select * from lanternfall.staging.vw_dim_region;*
¥°çŸ 05b4ba1d2ffd2545e172858096d8d1bd
Ò

DWH/Dimensions/DimRegion.sql§
USE ROLE SYSADMIN;

use Lanternfall.dwh;


CREATE TABLE IF NOT EXISTS LANTERNFALL.DWH.DIM_REGION
(
    REGION_KEY          INT AUTOINCREMENT START 10 INCREMENT 1 ORDER
                       NOT NULL,
    REGION_ID           VARCHAR NOT NULL,
    REGION_NAME         VARCHAR NOT NULL,

    DATE_INSERTED      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DATE_UPDATED       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),

    SOURCE_FILE        VARCHAR,
    SOURCE_ROW_NUMBER  INT,
    FILE_CONTENT_KEY   VARCHAR,
    FILE_MODIFIED      TIMESTAMP_NTZ,

    CONSTRAINT PK_DIM_REGION PRIMARY KEY (REGION_KEY)
)
COMMENT = 'Regions, initially inferred from character_registry data';


-- Initial seeding
MERGE INTO LANTERNFALL.DWH.DIM_REGION AS TARGET
USING
(
    SELECT
        COLUMN1::INT     AS REGION_KEY,
        COLUMN2::VARCHAR AS REGION_ID,
        COLUMN3::VARCHAR AS REGION_NAME
    FROM VALUES
        (-1, '__UNKNOWN__',        '[unknown]'),
        (-2, '__NOT_APPLICABLE__', '[not applicable]')
) AS SOURCE
    ON TARGET.REGION_KEY = SOURCE.REGION_KEY

WHEN NOT MATCHED THEN
    INSERT
    (
        REGION_KEY,
        REGION_ID,
        REGION_NAME
    )
    VALUES
    (
        SOURCE.REGION_KEY,
        SOURCE.REGION_ID,
        SOURCE.REGION_NAME
    );


    select * from lanternfall.dwh.dim_REGION;*
Á†çŸ 3ed73924cb5306b1d1f64d75e2e38206
Ê

DWH/Dimensions/DimClass.sqlö
USE ROLE SYSADMIN;

use Lanternfall.dwh;

CREATE TABLE IF NOT EXISTS LANTERNFALL.DWH.DIM_CLASS
(
    CLASS_KEY          INT AUTOINCREMENT START 10 INCREMENT 1 ORDER
                       NOT NULL,
    CLASS_ID           VARCHAR NOT NULL,
    CLASS_NAME         VARCHAR NOT NULL,

    DATE_INSERTED      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DATE_UPDATED       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),

    SOURCE_FILE        VARCHAR,
    SOURCE_ROW_NUMBER  INT,
    FILE_CONTENT_KEY   VARCHAR,
    FILE_MODIFIED      TIMESTAMP_NTZ,

    CONSTRAINT PK_DIM_CLASS PRIMARY KEY (CLASS_KEY)
)
COMMENT = 'Character classes, initially inferred from character_registry data';


-- Initial seeding
MERGE INTO LANTERNFALL.DWH.DIM_CLASS AS TARGET
USING
(
    SELECT
        COLUMN1::INT     AS CLASS_KEY,
        COLUMN2::VARCHAR AS CLASS_ID,
        COLUMN3::VARCHAR AS CLASS_NAME
    FROM VALUES
        (-1, '__UNKNOWN__',        '[unknown]'),
        (-2, '__NOT_APPLICABLE__', '[not applicable]')
) AS SOURCE
    ON TARGET.CLASS_KEY = SOURCE.CLASS_KEY

WHEN NOT MATCHED THEN
    INSERT
    (
        CLASS_KEY,
        CLASS_ID,
        CLASS_NAME
    )
    VALUES
    (
        SOURCE.CLASS_KEY,
        SOURCE.CLASS_ID,
        SOURCE.CLASS_NAME
    );


    select * from lanternfall.dwh.dim_class;*
⁄ôçŸ 71551aaa8e11e47f0db2beefca01f9d7
≠
Staging/Views/vw_dim_class.sqlﬁuse role sysadmin;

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


select * from lanternfall.staging.vw_dim_class;*
±óçŸ 49b014590ec3bfdcfdc37cdde69bbea4
¨
'infrastructure/snowflake/03_schemas.sql‘USE ROLE SYSADMIN;

CREATE SCHEMA IF NOT EXISTS LANTERNFALL.RAW
    COMMENT = 'Untransformed source data and ingestion metadata';

CREATE SCHEMA IF NOT EXISTS LANTERNFALL.STAGING
    COMMENT = 'Typed and standardised source data extracted from RAW';

CREATE SCHEMA IF NOT EXISTS LANTERNFALL.DWH
    COMMENT = 'DIM and FACT tables. Ready for querying';

CREATE SCHEMA IF NOT EXISTS LANTERNFALL.REPORTING
    COMMENT = 'Queries over DWH that answer business questions.';*
µ¨âŸ 5eee0a3ae91f8a972a1d5c354416b82e
¸
"character_registry_raw_landing.sql©SELECT count(*) FROM LANTERNFALL.RAW.VW_CHARACTER_REGISTRY;
SELECT count(*) FROM LANTERNFALL.raw.vw_dungeon_catalogue;
SELECT count(*) FROM LANTERNFALL.raw.vw_encounter;
SELECT count(*) FROM LANTERNFALL.raw.vw_encounter_participant;
SELECT count(*) FROM LANTERNFALL.raw.vw_guild_membership;



SELECT * FROM LANTERNFALL.RAW.VW_CHARACTER_REGISTRY;
SELECT *  FROM LANTERNFALL.raw.vw_dungeon_catalogue;
SELECT *  FROM LANTERNFALL.raw.vw_encounter;
SELECT *  FROM LANTERNFALL.raw.vw_encounter_participant;
SELECT *  FROM LANTERNFALL.raw.vw_guild_membership;*
˝∑àŸ 769623423b44815b7b5977da0a58512f
Å
$Ingestion/copy/CharacterRegistry.sql¨USE ROLE SYSADMIN;


COPY INTO LANTERNFALL.RAW.CHARACTER_REGISTRY
(
    RAW_DATA,
    SOURCE_FILE,
    SOURCE_ROW_NUMBER,
    FILE_CONTENT_KEY,
    FILE_MODIFIED,
    LOAD_TIME
)
FROM
(
    SELECT
        $1,
        METADATA$FILENAME,
        METADATA$FILE_ROW_NUMBER,
        METADATA$FILE_CONTENT_KEY,
        METADATA$FILE_LAST_MODIFIED,
        METADATA$START_SCAN_TIME
    FROM @LANTERNFALL.RAW.LANTERNFALL_S3_STAGE
)
FILE_FORMAT = (
    FORMAT_NAME = 'LANTERNFALL.RAW.FF_JSON'
)
PATTERN = '.*character_registry(_.+)?[.]jsonl'
ON_ERROR = 'SKIP_FILE'
PURGE = FALSE
FORCE = FALSE;


-- See that something has been loaded
SELECT * 
FROM LANTERNFALL.RAW.CHARACTER_REGISTRY
LIMIT 10;*
‹ÆáŸ 16735d63b0a8bb5b7d8a4b50d1879c6b
–
JIngestion/Views/vwEncounterService_EncounterCharacterLevel_ToStructure.sql’
use role sysadmin;

-- -- Returns "column names" and explores nested objects
-- SELECT
--     REGEXP_REPLACE(F.PATH, '\\[[0-9]+\\]', '[]') AS JSON_PATH,
--     TYPEOF(F.VALUE) AS DATA_TYPE,
--     COUNT(*) AS OCCURRENCES
-- FROM LANTERNFALL.RAW.encounter_service,
--     LATERAL FLATTEN(
--         INPUT => RAW_DATA,
--         RECURSIVE => TRUE
--     ) F
-- GROUP BY ALL
-- ORDER BY JSON_PATH;

CREATE OR REPLACE VIEW lanternfall.raw.VW_ENCOUNTER_PARTICIPANT
COPY GRANTS
as 
    SELECT
        RAW_DATA:attempt_id::VARCHAR as attempt_id,
        RAW_DATA:boss_id::VARCHAR as boss_id,
        RAW_DATA:difficulty::VARCHAR as difficulty,
        RAW_DATA:outcome::VARCHAR as outcome,
        P.INDEX as PARTICIPANT_index,
        P.value:character_id::varchar as PARTICIPANT_character_id,
        TRY_TO_NUMBER(P.value:active_seconds::varchar) as PARTICIPANT_active_seconds,
        RAW_DATA:patch::VARCHAR as patch,
        TRY_TO_TIMESTAMP_TZ(RAW_DATA:started_at::VARCHAR) as started_at,
        TRY_TO_TIMESTAMP_TZ(RAW_DATA:ended_at::VARCHAR) as ended_at,
        
        E.SOURCE_FILE,
        E.SOURCE_ROW_NUMBER,
        E.FILE_CONTENT_KEY,
        E.FILE_MODIFIED,
        E.LOAD_TIME
    
    FROM LANTERNFALL.RAW.encounter_service E,
    LATERAL FLATTEN(INPUT => E.RAW_DATA:participants) P;

    -- select * from lanternfall.raw.VW_ENCOUNTER_PARTICIPANT;*
‡≠áŸ 6f2f713834bff093f92d83300597fbf8
˛	
EIngestion/Views/vwEncounterService_EncounterLevel_ToStructure.sql.sqlà	use role sysadmin;

-- -- Returns "column names" and explores nested objects
-- SELECT
--     REGEXP_REPLACE(F.PATH, '\\[[0-9]+\\]', '[]') AS JSON_PATH,
--     TYPEOF(F.VALUE) AS DATA_TYPE,
--     COUNT(*) AS OCCURRENCES
-- FROM LANTERNFALL.RAW.encounter_service,
--     LATERAL FLATTEN(
--         INPUT => RAW_DATA,
--         RECURSIVE => TRUE
--     ) F
-- GROUP BY ALL
-- ORDER BY JSON_PATH;

CREATE OR REPLACE VIEW lanternfall.raw.VW_ENCOUNTER
COPY GRANTS
as 

    SELECT
        RAW_DATA:attempt_id::VARCHAR as attempt_id,
        RAW_DATA:boss_id::VARCHAR as boss_id,
        RAW_DATA:difficulty::VARCHAR as difficulty,
        RAW_DATA:outcome::VARCHAR as outcome,
        array_size(RAW_DATA:participants) as Count_PARTICIPANTs,
        RAW_DATA:patch::VARCHAR as patch,
        TRY_TO_TIMESTAMP_TZ(RAW_DATA:started_at::VARCHAR) as started_at,
        TRY_TO_TIMESTAMP_TZ(RAW_DATA:ended_at::VARCHAR) as ended_at,
        
        E.SOURCE_FILE,
        E.SOURCE_ROW_NUMBER,
        E.FILE_CONTENT_KEY,
        E.FILE_MODIFIED,
        E.LOAD_TIME
    
    FROM LANTERNFALL.RAW.encounter_service E;

    -- select * from  lanternfall.raw.VW_ENCOUNTER;*
∆≠áŸ 2bd8aae2a8dcd6536989ae2955bb26b5
¶	
1Ingestion/Views/vwGuildMembership_ToStructure.sqlƒuse role sysadmin;

--  -- Returns "column names" of the raw_data
-- SELECT
--     F.KEY           AS COLUMN_NAME,
--     TYPEOF(F.VALUE) AS DATA_TYPE,
--     COUNT(*)        AS OCCURRENCES
-- FROM LANTERNFALL.RAW.guild_membership,
--     LATERAL FLATTEN(INPUT => RAW_DATA) F
-- GROUP BY ALL
-- ORDER BY COLUMN_NAME;

CREATE OR REPLACE VIEW lanternfall.raw.vw_guild_membership
COPY GRANTS
as 
    SELECT
        RAW_DATA:character_id::VARCHAR                  AS CHARACTER_ID,
        RAW_DATA:event_id::VARCHAR                      AS event_id,
        TRY_TO_TIMESTAMP_TZ(RAW_DATA:event_timestamp::VARCHAR)
                                                        AS event_timestamp,                                                  
        RAW_DATA:event_type::VARCHAR                    AS event_type,
        STRIP_NULL_VALUE(RAW_DATA:guild_id)::VARCHAR    AS GUILD_ID,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED,
        LOAD_TIME
    
    FROM LANTERNFALL.RAW.guild_membership;

-- select * from lanternfall.raw.vw_guild_membership;*
â¨áŸ 80fce74b945b95b57fc687e03e1d90b5
ß
2Ingestion/Views/vwDungeonCatalogue_ToStructure.sqlƒuse role sysadmin;

-- -- Returns "column names"
-- SELECT
--     F.KEY           AS COLUMN_NAME,
--     TYPEOF(F.VALUE) AS DATA_TYPE,
--     COUNT(*)        AS OCCURRENCES
-- FROM LANTERNFALL.RAW.dungeon_catalogue,
--     LATERAL FLATTEN(INPUT => RAW_DATA) F
-- GROUP BY ALL
-- ORDER BY COLUMN_NAME;

CREATE OR REPLACE VIEW lanternfall.raw.vw_dungeon_catalogue
COPY GRANTS
as
   
    SELECT
        RAW_DATA:boss_id::VARCHAR as boss_id,
        RAW_DATA:boss_name::VARCHAR as boss_name,
        RAW_DATA:dungeon_id::VARCHAR as dungeon_id,
        RAW_DATA:dungeon_name::VARCHAR as dungeon_name,
        TRY_TO_NUMBER(RAW_DATA:recommended_level::VARCHAR) as recommended_level,
        TRY_TO_TIMESTAMP_TZ(RAW_DATA:updated_at::VARCHAR) as UPDATED_AT,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED,
        LOAD_TIME
    FROM LANTERNFALL.RAW.dungeon_catalogue;

-- select * from lanternfall.raw.vw_dungeon_catalogue;*
¸™áŸ a642031385bd5aa7b18ea998a3f79ed5
¯	
2Ingestion/Views/vwCharacterRegistry_ToStrutcre.sqlï	use role sysadmin;

--  -- Returns "column names" of the raw_data
-- SELECT
--     F.KEY           AS COLUMN_NAME,
--     TYPEOF(F.VALUE) AS DATA_TYPE,
--     COUNT(*)        AS OCCURRENCES
-- FROM LANTERNFALL.RAW.CHARACTER_REGISTRY,
--     LATERAL FLATTEN(INPUT => RAW_DATA) F
-- GROUP BY ALL
-- ORDER BY COLUMN_NAME;


CREATE OR REPLACE VIEW  lanternfall.raw.vw_CHARACTER_REGISTRY
COPY GRANTS
as 
    SELECT
        RAW_DATA:character_id::VARCHAR                 AS CHARACTER_ID,
        RAW_DATA:character_class::VARCHAR              AS CHARACTER_CLASS,
        RAW_DATA:display_name::VARCHAR                 AS DISPLAY_NAME,
        STRIP_NULL_VALUE(RAW_DATA:guild_id)::VARCHAR  AS GUILD_ID,
        TRY_TO_NUMBER(RAW_DATA:level::VARCHAR)         AS LEVEL,
        RAW_DATA:region::VARCHAR                       AS REGION,
        TRY_TO_TIMESTAMP_TZ(RAW_DATA:updated_at::VARCHAR)
                                                      AS UPDATED_AT,
        SOURCE_FILE,
        SOURCE_ROW_NUMBER,
        FILE_CONTENT_KEY,
        FILE_MODIFIED,
        LOAD_TIME
    FROM LANTERNFALL.RAW.CHARACTER_REGISTRY;

    -- select * from lanternfall.raw.vw_CHARACTER_REGISTRY*
ˆ™áŸ 1a3a6e364ecd30224de3d60eb3603e50
¶
Exploration/Explore_Variant.sql÷-- Returns "column names"
SELECT
    F.KEY           AS COLUMN_NAME,
    TYPEOF(F.VALUE) AS DATA_TYPE,
    COUNT(*)        AS OCCURRENCES
FROM LANTERNFALL.RAW.CHARACTER_REGISTRY,
    LATERAL FLATTEN(INPUT => RAW_DATA) F
GROUP BY ALL
ORDER BY COLUMN_NAME;


-- Returns "column names" and explores nested objects
SELECT
    REGEXP_REPLACE(F.PATH, '\\[[0-9]+\\]', '[]') AS JSON_PATH,
    TYPEOF(F.VALUE) AS DATA_TYPE,
    COUNT(*) AS OCCURRENCES
FROM LANTERNFALL.RAW.CHARACTER_REGISTRY,
    LATERAL FLATTEN(
        INPUT => RAW_DATA,
        RECURSIVE => TRUE
    ) F
GROUP BY ALL
ORDER BY JSON_PATH;*
›îÑŸ 69564d102747b83d5ec40c59025cdb6c
Í
$Exploration/InspectExternalStage.sqlïUSE ROLE SYSADMIN;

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
*
ﬂÃÉŸ fb5683165828e236db782a02baa751fc
˘
"Ingestion/copy/GuildMembership.sql¶USE ROLE SYSADMIN;


COPY INTO LANTERNFALL.RAW.GUILD_MEMBERSHIP
(
    RAW_DATA,
    SOURCE_FILE,
    SOURCE_ROW_NUMBER,
    FILE_CONTENT_KEY,
    FILE_MODIFIED,
    LOAD_TIME
)
FROM
(
    SELECT
        $1,
        METADATA$FILENAME,
        METADATA$FILE_ROW_NUMBER,
        METADATA$FILE_CONTENT_KEY,
        METADATA$FILE_LAST_MODIFIED,
        METADATA$START_SCAN_TIME
    FROM @LANTERNFALL.RAW.LANTERNFALL_S3_STAGE
)
FILE_FORMAT = (
    FORMAT_NAME = 'LANTERNFALL.RAW.FF_JSON'
)
PATTERN = '.*guild_membership(_.+)?[.]jsonl'
ON_ERROR = 'SKIP_FILE'
PURGE = FALSE
FORCE = FALSE;


-- See that something has been loaded
SELECT * 
FROM LANTERNFALL.RAW.GUILD_MEMBERSHIP
LIMIT 10;*
î«ÉŸ 3bb99becb5fe91ed85162b88d35c1e7a
î
$Ingestion/Tables/GuildMembership.sqløUSE ROLE SYSADMIN;

CREATE TRANSIENT TABLE IF NOT EXISTS LANTERNFALL.RAW.GUILD_MEMBERSHIP
(
    RAW_DATA            VARIANT,
    SOURCE_FILE         VARCHAR,
    SOURCE_ROW_NUMBER   NUMBER(38,0),
    FILE_CONTENT_KEY    VARCHAR,
    FILE_MODIFIED       TIMESTAMP_NTZ,
    LOAD_TIME           TIMESTAMP_LTZ
)
DATA_RETENTION_TIME_IN_DAYS = 1;


COMMENT ON TABLE LANTERNFALL.RAW.GUILD_MEMBERSHIP
    IS 'Raw JSON landing table for Guild Memberships';*
“∆ÉŸ b0ceb0c6a9d26646ff2f07cca7eca03f
Ì
Ingestion/copy/Encounters.sqlüUSE ROLE SYSADMIN;


SELECT
    TYPEOF($1)      AS DATA_TYPE,
    OBJECT_KEYS($1) AS JSON_KEYS,
    $1              AS RAW_DATA
FROM @LANTERNFALL.RAW.LANTERNFALL_S3_STAGE
(
    FILE_FORMAT => 'LANTERNFALL.RAW.FF_JSON',
    --PATTERN => '.*dungeon_catalogue_A[.]jsonl'
    --PATTERN => '.*character_registry_A.jsonl'
    PATTERN => '.*encounters_A.jsonl'
)
LIMIT 5;



COPY INTO LANTERNFALL.RAW.ENCOUNTER_SERVICE
(
    RAW_DATA,
    SOURCE_FILE,
    SOURCE_ROW_NUMBER,
    FILE_CONTENT_KEY,
    FILE_MODIFIED,
    LOAD_TIME
)
FROM
(
    SELECT
        $1,
        METADATA$FILENAME,
        METADATA$FILE_ROW_NUMBER,
        METADATA$FILE_CONTENT_KEY,
        METADATA$FILE_LAST_MODIFIED,
        METADATA$START_SCAN_TIME
    FROM @LANTERNFALL.RAW.LANTERNFALL_S3_STAGE
)
FILE_FORMAT = (
    FORMAT_NAME = 'LANTERNFALL.RAW.FF_JSON'
)
PATTERN = '.*encounters(_.+)?[.]jsonl'LANTERNFALL.RAW.CHARACTER_REGISTRY
ON_ERROR = 'SKIP_FILE'
PURGE = FALSE
FORCE = FALSE;


-- See that something has been loaded
SELECT * 
FROM LANTERNFALL.RAW.ENCOUNTER_SERVICE
LIMIT 10;*
®∆ÉŸ 907552de19104a429adf86cbe72be997
à
#Ingestion/copy/DungeonCatalogue.sql¥USE ROLE SYSADMIN;

COPY INTO LANTERNFALL.RAW.DUNGEON_CATALOGUE
(
    RAW_DATA,
    SOURCE_FILE,
    SOURCE_ROW_NUMBER,
    FILE_CONTENT_KEY,
    FILE_MODIFIED,
    LOAD_TIME
)
FROM
(
    SELECT
        $1,
        METADATA$FILENAME,
        METADATA$FILE_ROW_NUMBER,
        METADATA$FILE_CONTENT_KEY,
        METADATA$FILE_LAST_MODIFIED,
        METADATA$START_SCAN_TIME
    FROM @LANTERNFALL.RAW.LANTERNFALL_S3_STAGE
)
FILE_FORMAT = (
    FORMAT_NAME = 'LANTERNFALL.RAW.FF_JSON'
)
PATTERN = '.*dungeon_catalogue(_.+)?[.]jsonl'
    ON_ERROR = 'SKIP_FILE'
    PURGE = FALSE
    FORCE = FALSE;


-- See that something has been loaded
SELECT * 
FROM LANTERNFALL.RAW.DUNGEON_CATALOGUE
LIMIT 10;*
»æÉŸ 998e26f9f25aa0092fc333fb0efd6467
û
 Exploration/DungeonCatalogue.sqlÕUSE ROLE SYSADMIN;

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
);*
ÒñÉŸ cfa475eec1c7aff65e4ddf56ae89e46b
®
%Ingestion/Tables/EncounterService.sql“USE ROLE SYSADMIN;

CREATE TRANSIENT TABLE IF NOT EXISTS LANTERNFALL.RAW.ENCOUNTER_SERVICE
(
    RAW_DATA            VARIANT,
    SOURCE_FILE         VARCHAR,
    SOURCE_ROW_NUMBER   NUMBER(38,0),
    FILE_CONTENT_KEY    VARCHAR,
    FILE_MODIFIED       TIMESTAMP_NTZ,
    LOAD_TIME           TIMESTAMP_LTZ
)
DATA_RETENTION_TIME_IN_DAYS = 1;


COMMENT ON TABLE LANTERNFALL.RAW.ENCOUNTER_SERVICE
    IS 'Raw JSON landing table for encounter results and participants';*
†ñÉŸ 4e2448e436602b6e0fd121559916a86e
™
&Ingestion/Tables/CharacterRegistry.sql”USE ROLE SYSADMIN;

CREATE TRANSIENT TABLE IF NOT EXISTS LANTERNFALL.RAW.CHARACTER_REGISTRY
(
    RAW_DATA            VARIANT,
    SOURCE_FILE         VARCHAR,
    SOURCE_ROW_NUMBER   NUMBER(38,0),
    FILE_CONTENT_KEY    VARCHAR,
    FILE_MODIFIED       TIMESTAMP_NTZ,
    LOAD_TIME           TIMESTAMP_LTZ
)
DATA_RETENTION_TIME_IN_DAYS = 1;


COMMENT ON TABLE LANTERNFALL.RAW.CHARACTER_REGISTRY
    IS 'Raw JSON landing table for character profiles and attributes';*
êñÉŸ cac19af8cbcb2bb8736329a04ba7d4d0
¢
%Ingestion/Tables/DungeonCatalogue.sqlÃUSE ROLE SYSADMIN;

CREATE TRANSIENT TABLE IF NOT EXISTS LANTERNFALL.RAW.DUNGEON_CATALOGUE
(
    RAW_DATA            VARIANT,
    SOURCE_FILE         VARCHAR,
    SOURCE_ROW_NUMBER   NUMBER(38,0),
    FILE_CONTENT_KEY    VARCHAR,
    FILE_MODIFIED       TIMESTAMP_NTZ,
    LOAD_TIME           TIMESTAMP_LTZ
)
DATA_RETENTION_TIME_IN_DAYS = 1;


COMMENT ON TABLE LANTERNFALL.RAW.DUNGEON_CATALOGUE
    IS 'Raw JSON landing table for dungeon and boss definitions';*
ÄñÉŸ 70ca658d602ab156adb5ea49e9194069
«
/infrastructure/snowflake/05_external_stages.sqlÁUSE ROLE SYSADMIN;

CREATE STAGE IF NOT EXISTS LANTERNFALL.RAW.LANTERNFALL_S3_STAGE
    URL = 's3://{{S3_BUCKET_NAME}}/'
    STORAGE_INTEGRATION = LANTERNFALL_S3_INT
    COMMENT = 'External stage for Lanternfall Games source data';*
±ïÉŸ 6771dfb739d0c84c02ea437a82b2cdde
∑
,infrastructure/snowflake/04_file_formats.sql⁄USE ROLE SYSADMIN;

CREATE FILE FORMAT IF NOT EXISTS LANTERNFALL.RAW.FF_JSON
    TYPE = JSON
    COMPRESSION = AUTO
    STRIP_OUTER_ARRAY = FALSE
    COMMENT = 'JSON Lines source files with one JSON object per record';*
≠ïÉŸ 3e1aa69d35fac1efc84a43d99044ccb5
“
(infrastructure/snowflake/02_database.sqlzUSE ROLE SYSADMIN;

CREATE DATABASE IF NOT EXISTS LANTERNFALL
    COMMENT = 'Lanternfall Games analytical data warehouse';*
ûïÉŸ 9ba09a271ab5264680437982955fbcee
÷
3infrastructure/snowflake/01_storage_integration.sqlÚUSE ROLE ACCOUNTADMIN;

CREATE STORAGE INTEGRATION IF NOT EXISTS LANTERNFALL_S3_INT
    TYPE = EXTERNAL_STAGE
    STORAGE_PROVIDER = 'S3'
    ENABLED = TRUE
    STORAGE_AWS_ROLE_ARN =
        'arn:aws:iam::{{AWS_ACCOUNT_ID}}:role/LanternfallSnowflakeRole'
    STORAGE_ALLOWED_LOCATIONS = (
        's3://{{S3_BUCKET_NAME}}/'
    )
    COMMENT = 'Read-only access to Lanternfall Games S3 data';


-- Retrieve the Snowflake IAM identity and external ID
-- required to configure the AWS IAM role trust policy.

DESC STORAGE INTEGRATION LANTERNFALL_S3_INT;


GRANT USAGE
    ON INTEGRATION LANTERNFALL_S3_INT
    TO ROLE SYSADMIN;*
çïÉŸ 8fc1b831a8859de14dce40c43c9ac7b3