-- =============================================================================
-- 00_SETUP_ENVIRONMENT
-- =============================================================================
-- Purpose:    Provision the necessary databases, schemas, and base tables
--             to serve as the foundation for the Streams and Tasks tutorial.
-- =============================================================================

-- WARNING: this script uses CREATE OR REPLACE TABLE as a reset-to-sample-data step. It replaces the tables below,
-- so re-running it discards changes you made to them (Time Travel keeps the old version only while retention
-- allows). The database names carry the tutorial prefix STREAMS_, so it does not touch another tutorial's tables.

USE ROLE SYSADMIN;

-- 1. Create base DBs and Schemas
CREATE DATABASE IF NOT EXISTS STREAMS_RAW;
CREATE SCHEMA IF NOT EXISTS STREAMS_RAW.STAGING;

CREATE DATABASE IF NOT EXISTS STREAMS_ANALYTICS;
CREATE SCHEMA IF NOT EXISTS STREAMS_ANALYTICS.MARTS;

-- 2. Create Warehouses
CREATE WAREHOUSE IF NOT EXISTS COMPUTE_WH WITH WAREHOUSE_SIZE = 'XSMALL' AUTO_SUSPEND = 60 AUTO_RESUME = TRUE;

-- 3. Create Target Tables for Streams
CREATE OR REPLACE TABLE STREAMS_RAW.STAGING.CUSTOMERS (
    CUSTOMER_ID INT,
    CUSTOMER_NAME VARCHAR,
    EMAIL VARCHAR,
    STATUS VARCHAR
);

INSERT INTO STREAMS_RAW.STAGING.CUSTOMERS VALUES
    (1, 'Alice Baker', 'alice@example.com', 'ACTIVE'),
    (2, 'Bob Smith', 'bob@example.com', 'ACTIVE');

-- Note: A stream can now be created on `streams_raw.staging.customers` to track CDC.
