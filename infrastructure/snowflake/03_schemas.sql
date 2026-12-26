USE ROLE SYSADMIN;

CREATE SCHEMA IF NOT EXISTS LANTERNFALL.RAW
    COMMENT = 'Untransformed source data and ingestion metadata';

CREATE SCHEMA IF NOT EXISTS LANTERNFALL.STAGING
    COMMENT = 'Typed and standardised source data extracted from RAW';

CREATE SCHEMA IF NOT EXISTS LANTERNFALL.DWH
    COMMENT = 'DIM and FACT tables. Ready for querying';

CREATE SCHEMA IF NOT EXISTS LANTERNFALL.REPORTING
    COMMENT = 'Queries over DWH that answer business questions.';

CREATE SCHEMA IF NOT EXISTS LANTERNFALL.ERROR
    COMMENT = 'Validation and ingestion error logging';