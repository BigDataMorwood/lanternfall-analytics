USE ROLE ACCOUNTADMIN;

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
    TO ROLE SYSADMIN;