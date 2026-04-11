-- =============================================================================
-- 00_SETUP_ENVIRONMENT
-- =============================================================================
-- Purpose:    Provision the necessary databases, schemas, and base tables
--             to serve as the foundation for the Streams and Tasks tutorial.
-- =============================================================================

USE ROLE SYSADMIN;

-- 1. Create base DBs and Schemas
CREATE DATABASE IF NOT EXISTS RAW;
CREATE SCHEMA IF NOT EXISTS RAW.STAGING;

CREATE DATABASE IF NOT EXISTS ANALYTICS;
CREATE SCHEMA IF NOT EXISTS ANALYTICS.MARTS;

-- 2. Create Warehouses
CREATE WAREHOUSE IF NOT EXISTS COMPUTE_WH WITH WAREHOUSE_SIZE = 'XSMALL' AUTO_SUSPEND = 60 AUTO_RESUME = TRUE;

-- 3. Create Target Tables for Streams
CREATE OR REPLACE TABLE RAW.STAGING.CUSTOMERS (
    CUSTOMER_ID INT,
    CUSTOMER_NAME VARCHAR,
    EMAIL VARCHAR,
    STATUS VARCHAR
);

INSERT INTO RAW.STAGING.CUSTOMERS VALUES
    (1, 'Alice Baker', 'alice@example.com', 'ACTIVE'),
    (2, 'Bob Smith', 'bob@example.com', 'ACTIVE');

-- Note: A stream can now be created on `raw.staging.customers` to track CDC.
