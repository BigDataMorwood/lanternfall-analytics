USE ROLE SYSADMIN;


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
    ORDER BY DATE_KEY;




ALTER TABLE LANTERNFALL.DWH.DIM_DATE
    ADD CONSTRAINT PK_DIM_DATE
    PRIMARY KEY (DATE_KEY);

ALTER TABLE LANTERNFALL.DWH.DIM_DATE
    ALTER COLUMN DATE_KEY SET NOT NULL;



INSERT INTO LANTERNFALL.DWH.DIM_DATE
(
    DATE_KEY,
    MONTH_NAME,
    DAY_NAME,
    MONTH_YEAR_LABEL,
    ISO_YEAR_WEEK_LABEL,
    FINANCIAL_YEAR_LABEL
)
SELECT
    -1,
    '[unknown]',
    '[unknown]',
    '[unknown]',
    '[unknown]',
    '[unknown]'
WHERE NOT EXISTS
(
    SELECT 1
    FROM LANTERNFALL.DWH.DIM_DATE
    WHERE DATE_KEY = -1
);