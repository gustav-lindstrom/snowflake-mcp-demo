-- ============================================================================
-- SNOWFLAKE MCP SERVER SETUP SCRIPT
-- ============================================================================
-- This script configures Snowflake for use with Cursor AI via MCP (Model Context Protocol)
-- 
-- Prerequisites:
--   1. A Snowflake account (sign up at https://signup.snowflake.com/)
--   2. The ERP_DB database must exist (run Data Copy Script.sql first)
--   3. ACCOUNTADMIN role or equivalent permissions
--
-- What this script does:
--   1. Creates a compute warehouse for running queries
--   2. Creates an MCP server with SQL execution capabilities
--   3. Configures network policies (open for demo purposes)
--   4. Creates a programmatic access token for authentication
--   5. Displays your Organization and Account names (needed for MCP URL)
-- ============================================================================

$$
___  ___                                 _____                       
|  \/  |                                /  __ \                      
| .  . | ___  __ _ ___ _   _ _ __ ___   | /  \/ __ _ _ __ ___  _ __  
| |\/| |/ _ \/ _` / __| | | | '__/ _ \  | |    / _` | '_ ` _ \| '_ \ 
| |  | |  __/ (_| \__ \ |_| | | |  __/  | \__/\ (_| | | | | | | |_) |
\_|  |_/\___|\__,_|___/\__,_|_|  \___|   \____/\__,_|_| |_| |_| .__/ 
                                                              | |    
                                                              |_|
$$

-- ============================================================================
-- STEP 1: CREATE COMPUTE WAREHOUSE
-- ============================================================================
-- Creates a medium-sized warehouse for running queries
-- The warehouse will auto-suspend after inactivity to save credits
CREATE WAREHOUSE IF NOT EXISTS DEMO_WH_M WAREHOUSE_SIZE=medium;

-- Activate the warehouse for use
USE WAREHOUSE DEMO_WH_M;

-- Switch to the ERP_DB database (must exist - run Data Copy Script.sql first)
USE DATABASE ERP_DB;

-- ============================================================================
-- STEP 2: CREATE MCP SERVER WITH SQL EXECUTION TOOL
-- ============================================================================
-- This creates an MCP server that exposes a SQL execution tool to Cursor AI
-- The AI can use this tool to run any SQL statement against your Snowflake database
CREATE OR REPLACE MCP SERVER DEMO_MCP_SERVER FROM SPECIFICATION
$$
tools:
  - name: "General_SQL_Executor"
    type: "SYSTEM_EXECUTE_SQL"
    title: "SQL Execution Tool"
    description: "A universal tool that allows the agent to execute ANY SQL statement directly against the Snowflake database. Use this to select data, create tables, insert data, modify schemas, or manage account settings. If you need to know what data is available, start by querying INFORMATION_SCHEMA or using SHOW TABLES."
$$;

-- Verify the MCP server was created successfully
SHOW MCP SERVERS;

-- ============================================================================
-- STEP 3: ENABLE CORTEX CROSS-REGION PROCESSING
-- ============================================================================
-- Allows Cortex AI requests to be processed on any hyperscaler and region
-- This provides flexibility for AI-powered features
ALTER ACCOUNT SET cortex_enabled_cross_region = 'any_region';

-- ============================================================================
-- STEP 4: CONFIGURE NETWORK POLICIES
-- ============================================================================
-- WARNING: This creates an open network policy (allows connections from anywhere)
-- This is for demo purposes only. In production, restrict to specific IP addresses.
CREATE NETWORK POLICY IF NOT EXISTS open_internet_policy ALLOWED_IP_LIST = ('0.0.0.0/0');

-- Apply the network policy at the account level
ALTER ACCOUNT SET NETWORK_POLICY = open_internet_policy;

-- Apply the network policy to your specific user
-- IMPORTANT: Replace 'USERNAME' with your Snowflake username
ALTER USER USERNAME SET NETWORK_POLICY = open_internet_policy;

-- ============================================================================
-- STEP 5: CREATE PROGRAMMATIC ACCESS TOKEN (PAT)
-- ============================================================================
-- Creates a token for programmatic access (used by Cursor AI to authenticate)
-- IMPORTANT: Replace 'USERNAME' with your Snowflake username
-- 
-- After running this, you'll need to:
--   1. Go to Admin → Users & Roles → Your User → Security tab
--   2. Find the token named 'ADMIN_PAT'
--   3. Copy the token value (you won't see it again after closing)
--   4. Use it in your mcp.json configuration file
ALTER USER USERNAME 
ADD PROGRAMMATIC ACCESS TOKEN ADMIN_PAT
DAYS_TO_EXPIRY = 365
ROLE_RESTRICTION = 'ACCOUNTADMIN'; -- Token will have ACCOUNTADMIN role

-- ============================================================================
-- STEP 6: DISPLAY ORGANIZATION AND ACCOUNT NAMES
-- ============================================================================
-- These values are required to construct the MCP server URL in mcp.json
-- Copy these values and use them in your Cursor MCP configuration
SELECT 
    CURRENT_ORGANIZATION_NAME() AS OrgName, 
    CURRENT_ACCOUNT_NAME() AS AccountName;

-- The MCP URL format will be:
-- https://<OrgName>-<AccountName>.snowflakecomputing.com/api/v2/databases/ERP_DB/schemas/public/mcp-servers/DEMO_MCP_SERVER

-- ============================================================================
-- OPTIONAL: ADVANCED MCP SERVER WITH CORTEX ANALYST
-- ============================================================================
-- This creates a more advanced MCP server that uses Cortex Analyst
-- for semantic understanding of business metrics
-- Note: This requires a semantic model to be set up first
CREATE OR REPLACE MCP SERVER DEMO_MCP_ANALYST_AGENT FROM SPECIFICATION
$$
tools:
  - name: "Supply Chain Semantic Model"
    identifier: "@DASH_DB.PUBLIC.MODELS/tpch_semantic_model.yaml"
    type: "CORTEX_ANALYST_MESSAGE"
    description: "Primary tool for analytics. Use this to query sales, inventory, and supplier data. It understands business metrics like 'Revenue', 'Backlog', and 'Customer segments'. It handles all table joins automatically."
    title: "Supply Chain Analyst"
$$;

-- ============================================================================
-- SETUP COMPLETE!
-- ============================================================================
-- Next steps:
--   1. Copy your Organization Name and Account Name from the query above
--   2. Retrieve your Programmatic Access Token from Admin → Users & Roles
--   3. Update the mcp.json file with these values
--   4. Restart Cursor and test the connection
-- ============================================================================