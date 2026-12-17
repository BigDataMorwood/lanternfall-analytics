USE ROLE SYSADMIN;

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
    
    FROM TIME_PARTS;