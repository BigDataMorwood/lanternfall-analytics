use role sysadmin;

use schema LANTERNFALL.REPORTING;

create or replace view LANTERNFALL.REPORTING.VW_ENCOUNTER_PERFORMANCE
copy grants
as

    SELECT
    
        -- Encounter identity
        f.ATTEMPT_ID,
        
        -- Encounter timestamps and measures
        f.STARTED_AT,
        f.ENDED_AT,
        f.ENCOUNTER_LENGTH_SECONDS,
        f.COUNT_PARTICIPANTS,

            
        -- Dungeon
        ddun.DUNGEON_ID,
        ddun.DUNGEON_NAME,
    
        -- Historical boss configuration
        db.BOSS_ID,
        db.BOSS_NAME,
        db.DUNGEON_NAME AS HISTORICAL_DUNGEON_NAME,
        db.RECOMMENDED_LEVEL,
        db.VALID_FROM AS BOSS_CONFIGURATION_VALID_FROM,
        db.VALID_TO AS BOSS_CONFIGURATION_VALID_TO,
        db.IS_CURRENT AS IS_CURRENT_BOSS_CONFIGURATION,
    
        -- Difficulty
        ddif.DIFFICULTY_ID,
        ddif.DIFFICULTY_NAME,
    
        -- Encounter outcome
        deo.OUTCOME_ID,
        deo.OUTCOME_NAME,

        -- Game patch
        dp.PATCH_ID,
        dp.PATCH_NAME,

        -- Calendar date
        dd.FULL_DATE AS ENCOUNTER_DATE_UTC,
        dd.CALENDAR_YEAR,
        dd.CALENDAR_QUARTER_NUMBER,
        dd.CALENDAR_QUARTER_NAME,
        dd.CALENDAR_YEAR_QUARTER,
        dd.MONTH_NUMBER,
        dd.MONTH_SHORT_NAME,
        dd.MONTH_NAME,
        dd.YEAR_MONTH_KEY,
        dd.MONTH_YEAR_LABEL,
    
        -- Day attributes
        dd.DAY_OF_MONTH,
        dd.DAY_OF_YEAR,
        dd.DAY_OF_WEEK_NUMBER,
        dd.DAY_SHORT_NAME,
        dd.DAY_NAME,
        dd.IS_WEEKEND,
    
        -- ISO weeks
        dd.ISO_WEEK_NUMBER,
        dd.ISO_WEEK_YEAR,
        dd.ISO_YEAR_WEEK_KEY,
        dd.ISO_YEAR_WEEK_LABEL,
    
        -- Calendar boundaries
        dd.WEEK_START_DATE,
        dd.WEEK_END_DATE,
        dd.MONTH_START_DATE,
        dd.MONTH_END_DATE,
        dd.QUARTER_START_DATE,
        dd.QUARTER_END_DATE,
        dd.YEAR_START_DATE,
        dd.YEAR_END_DATE,
        dd.IS_MONTH_END,
        dd.IS_QUARTER_END,
        dd.IS_YEAR_END,
    
        -- Financial calendar
        dd.FINANCIAL_YEAR,
        dd.FINANCIAL_YEAR_LABEL,
        dd.FINANCIAL_MONTH_NUMBER,
        dd.FINANCIAL_QUARTER_NUMBER,
        dd.FINANCIAL_YEAR_QUARTER,
        dd.FINANCIAL_YEAR_START_DATE,
        dd.FINANCIAL_YEAR_END_DATE,
    
        -- Time of day (UTC)
        dt.TIME_VALUE AS ENCOUNTER_TIME_UTC,
        dt.TIME_HHMM,
        dt.TIME_LABEL_24,
        dt.TIME_LABEL_12,
        dt.HOUR_12,
        dt.HOUR_24,
        dt.MINUTE_OF_HOUR,
        dt.MINUTE_OF_DAY,
        dt.AM_PM,
        dt.HOUR_START_TIME_KEY,
        dt.QUARTER_HOUR_START_TIME_KEY,
        dt.HALF_HOUR_START_TIME_KEY,
        
    
    FROM LANTERNFALL.DWH.FACT_ENCOUNTER f
    
    JOIN LANTERNFALL.DWH.DIM_DATE dd
        ON f.DATE_KEY = dd.DATE_KEY
    
    JOIN LANTERNFALL.DWH.DIM_TIME dt
        ON f.TIME_KEY = dt.TIME_KEY
    
    JOIN LANTERNFALL.DWH.DIM_DUNGEON ddun
        ON f.DUNGEON_KEY = ddun.DUNGEON_KEY
    
    JOIN LANTERNFALL.DWH.DIM_BOSS db
        ON f.BOSS_KEY = db.BOSS_KEY
    
    JOIN LANTERNFALL.DWH.DIM_DIFFICULTY ddif
        ON f.DIFFICULTY_KEY = ddif.DIFFICULTY_KEY

    JOIN LANTERNFALL.DWH.DIM_ENCOUNTER_OUTCOME deo
        ON f.outcome_key = deo.outcome_key
        
    JOIN LANTERNFALL.DWH.DIM_PATCH dp
        ON f.patch_key = dp.patch_key;