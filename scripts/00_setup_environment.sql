-- =============================================================================
-- 00_SETUP_ENVIRONMENT
-- =============================================================================
-- Purpose:    Provision the necessary databases, stages, and sample data
--             to serve as the foundation for the Snowpark Python tutorial.
-- =============================================================================

USE ROLE SYSADMIN;

-- 1. Create base DBs and Schemas
CREATE DATABASE IF NOT EXISTS MY_DATABASE;
CREATE SCHEMA IF NOT EXISTS MY_DATABASE.MY_SCHEMA;

CREATE DATABASE IF NOT EXISTS RAW;
CREATE SCHEMA IF NOT EXISTS RAW.SALES;

CREATE DATABASE IF NOT EXISTS ANALYTICS;
CREATE SCHEMA IF NOT EXISTS ANALYTICS.MARTS;

-- 2. Create a stage for UDFs and Stored Procedures
CREATE STAGE IF NOT EXISTS MY_DATABASE.MY_SCHEMA.MY_STAGE;

-- 3. Populate base tables
CREATE OR REPLACE TABLE MY_DATABASE.MY_SCHEMA.CUSTOMERS (
    CUSTOMER_ID INT,
    CUSTOMER_NAME VARCHAR,
    SEGMENT VARCHAR,
    REVENUE NUMBER(10, 2)
);

INSERT INTO MY_DATABASE.MY_SCHEMA.CUSTOMERS VALUES
    (1, 'TechCorp', 'Enterprise', 150000.00),
    (2, 'GlobalNet', 'Enterprise', 210000.00),
    (3, 'LocalShop', 'SMB', 12000.00);

CREATE OR REPLACE TABLE MY_DATABASE.MY_SCHEMA.ORDERS (
    ORDER_ID INT,
    CUSTOMER_NAME VARCHAR,
    ORDER_DATE DATE,
    AMOUNT NUMBER(10, 2)
);

INSERT INTO MY_DATABASE.MY_SCHEMA.ORDERS VALUES
    (101, 'TechCorp', '2026-01-15', 5000.00),
    (102, 'LocalShop', '2026-02-20', 120.00);

CREATE OR REPLACE TABLE RAW.SALES.ORDERS (
    ORDER_ID INT,
    REGION VARCHAR,
    REVENUE NUMBER(10, 2)
);

INSERT INTO RAW.SALES.ORDERS VALUES
    (201, 'EMEA', 4500.00),
    (202, 'NA', 3200.00),
    (203, 'EMEA', 1200.00);
