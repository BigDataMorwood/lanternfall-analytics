USE ROLE SYSADMIN;

CREATE SCHEMA IF NOT EXISTS LANTERNFALL.RAW
    COMMENT = 'Untransformed source data and ingestion metadata';

CREATE SCHEMA IF NOT EXISTS LANTERNFALL.STAGING
    COMMENT = 'Typed and standardised source data extracted from RAW';