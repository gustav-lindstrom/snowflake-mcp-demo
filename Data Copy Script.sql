-- ============================================================================
-- DATA COPY SCRIPT - TPC-H SAMPLE DATA SETUP
-- ============================================================================
-- This script sets up the demo database by copying sample data from Snowflake's
-- built-in TPC-H sample dataset into your own database.
--
-- What this script does:
--   1. Creates the ERP_DB database (if it doesn't exist)
--   2. Creates the RAW_SCH schema for raw/bronze layer data
--   3. Copies 8 tables from SNOWFLAKE_SAMPLE_DATA.TPCH_SF1 into RAW_SCH
--   4. Verifies the data was copied successfully
--
-- TPC-H is a standard benchmark dataset representing a business with:
--   - Customers, Orders, Line Items (order details)
--   - Parts, Suppliers, Part Suppliers
--   - Nations and Regions (geographic data)
--
-- This data will serve as the Bronze layer in the Medallion Architecture.
-- ============================================================================

-- ============================================================================
-- STEP 1: CREATE DATABASE
-- ============================================================================
-- Creates the main database for this demo
-- The database will contain all schemas and tables for the Medallion Architecture
CREATE DATABASE IF NOT EXISTS ERP_DB;

-- Switch to the newly created database
USE DATABASE ERP_DB;

-- ============================================================================
-- STEP 2: CREATE RAW SCHEMA (BRONZE LAYER)
-- ============================================================================
-- Creates a schema to hold raw, unprocessed data
-- This represents the Bronze layer in the Medallion Architecture pattern
CREATE SCHEMA IF NOT EXISTS RAW_SCH;

-- Switch to the RAW_SCH schema
USE SCHEMA RAW_SCH;

-- ============================================================================
-- STEP 3: COPY SAMPLE DATA FROM SNOWFLAKE'S TPC-H DATASET
-- ============================================================================
-- Copies all tables from Snowflake's built-in TPC-H sample data
-- TPC-H SF1 = Scale Factor 1 (approximately 1GB of data)
-- 
-- Source: SNOWFLAKE_SAMPLE_DATA.TPCH_SF1
-- Destination: ERP_DB.RAW_SCH

-- CUSTOMER: Customer information and demographics
CREATE OR REPLACE TABLE RAW_SCH.CUSTOMER AS
SELECT * FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.CUSTOMER;

-- LINEITEM: Individual line items within orders (order details)
CREATE OR REPLACE TABLE RAW_SCH.LINEITEM AS
SELECT * FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.LINEITEM;

-- NATION: Country/region information
CREATE OR REPLACE TABLE RAW_SCH.NATION AS
SELECT * FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.NATION;

-- ORDERS: Order header information
CREATE OR REPLACE TABLE RAW_SCH.ORDERS AS
SELECT * FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.ORDERS;

-- PART: Product/part master data
CREATE OR REPLACE TABLE RAW_SCH.PART AS
SELECT * FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.PART;

-- PARTSUPP: Parts supplied by suppliers (many-to-many relationship)
CREATE OR REPLACE TABLE RAW_SCH.PARTSUPP AS
SELECT * FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.PARTSUPP;

-- REGION: Geographic region information
CREATE OR REPLACE TABLE RAW_SCH.REGION AS
SELECT * FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.REGION;

-- SUPPLIER: Supplier information
CREATE OR REPLACE TABLE RAW_SCH.SUPPLIER AS
SELECT * FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.SUPPLIER;

-- ============================================================================
-- STEP 4: VERIFY DATA COPY
-- ============================================================================
-- Counts rows in each table to verify the data was copied successfully
-- Expected row counts (approximate for TPC-H SF1):
--   CUSTOMER: ~150,000 rows
--   LINEITEM: ~6,000,000 rows
--   NATION: 25 rows
--   ORDERS: ~1,500,000 rows
--   PART: ~200,000 rows
--   PARTSUPP: ~800,000 rows
--   REGION: 5 rows
--   SUPPLIER: ~10,000 rows
SELECT 'CUSTOMER' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM RAW_SCH.CUSTOMER
UNION ALL
SELECT 'LINEITEM', COUNT(*) FROM RAW_SCH.LINEITEM
UNION ALL
SELECT 'NATION', COUNT(*) FROM RAW_SCH.NATION
UNION ALL
SELECT 'ORDERS', COUNT(*) FROM RAW_SCH.ORDERS
UNION ALL
SELECT 'PART', COUNT(*) FROM RAW_SCH.PART
UNION ALL
SELECT 'PARTSUPP', COUNT(*) FROM RAW_SCH.PARTSUPP
UNION ALL
SELECT 'REGION', COUNT(*) FROM RAW_SCH.REGION
UNION ALL
SELECT 'SUPPLIER', COUNT(*) FROM RAW_SCH.SUPPLIER
ORDER BY TABLE_NAME;

-- ============================================================================
-- SCRIPT COMPLETE!
-- ============================================================================
-- The Bronze layer is now set up with sample data.
-- Next steps:
--   1. Run the MCP Setup.sql script to configure the MCP server
--   2. Use Cursor AI to build Silver and Gold layers on top of this data
--   3. See AGENTS.md for instructions on how the AI should build the Medallion Architecture
-- ============================================================================


