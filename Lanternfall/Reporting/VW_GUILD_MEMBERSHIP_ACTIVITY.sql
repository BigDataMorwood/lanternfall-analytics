use role sysadmin;

use schema LANTERNFALL.REPORTING;

create or replace view LANTERNFALL.REPORTING.VW_GUILD_MEMBERSHIP_ACTIVITY
copy grants
as

    SELECT
        -- Guild membership event identity
        f.EVENT_ID,
        f.EVENT_TIMESTAMP,
        
        -- Character
        dc.CHARACTER_ID,
        dc.DISPLAY_NAME,
        dc.CLASS,
        dc.LEVEL AS CURRENT_CHARACTER_LEVEL,
        dc.REGION,
        
        -- Guild associated with the event
        dg.GUILD_ID,
        dg.GUILD_NAME,
        
        -- Guild event type
        dget.EVENT_TYPE_ID,
        dget.EVENT_TYPE_NAME,
    
        -- Calendar date
        dd.FULL_DATE AS GUILD_EVENT_DATE_UTC,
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
        dt.TIME_VALUE AS GUILD_EVENT_TIME_UTC,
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
    
    FROM LANTERNFALL.DWH.FACT_GUILD_MEMBERSHIP_EVENT f
    
    JOIN LANTERNFALL.DWH.DIM_DATE dd
        ON f.DATE_KEY = dd.DATE_KEY
    
    JOIN LANTERNFALL.DWH.DIM_TIME dt
        ON f.TIME_KEY = dt.TIME_KEY

    JOIN LANTERNFALL.DWH.DIM_CHARACTER dc
        on f.character_key = dc.character_key
    
    JOIN LANTERNFALL.DWH.DIM_GUILD dg
        ON f.GUILD_KEY = dg.guild_key

    JOIN LANTERNFALL.DWH.DIM_GUILD_EVENT_TYPE dget
        ON f.guild_event_type_key = dget.event_type_key;