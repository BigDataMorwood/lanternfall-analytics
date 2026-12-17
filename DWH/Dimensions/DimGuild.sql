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

    select * from lanternfall.dwh.DIM_GUILD;