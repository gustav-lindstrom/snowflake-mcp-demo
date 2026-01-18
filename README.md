# ❄️ Snowflake MCP Demo with Cursor AI

This repository demonstrates how to set up a Snowflake MCP (Model Context Protocol) server and use it with Cursor AI to build a Medallion Architecture data pipeline.

**This demo showcases how low the barrier to entry is** - you can go from zero to a fully functional AI-powered data pipeline in minutes with just a free Snowflake trial account and Cursor AI.

## ⚠️ IMPORTANT DISCLAIMER

**THIS DEMO IS FOR DEMONSTRATION PURPOSES ONLY.**

**DO NOT** attempt to use these scripts or configurations in:
- Production environments
- Organizational/enterprise environments
- Any environment where data security, compliance, or operational stability matters
- Any environment with real business data

The configurations in this demo (including open network policies, broad permissions, and simplified security settings) are designed to minimize setup complexity for demonstration purposes only. They are **NOT suitable for production use** and could expose your systems to security risks.

Use this demo only in isolated trial accounts or sandbox environments where security and compliance are not concerns.

## Prerequisites

### 1. Sign Up for Snowflake Trial

Before you begin, you'll need a Snowflake account:

1. Visit [https://signup.snowflake.com/](https://signup.snowflake.com/)
2. Sign up for a free trial account
3. Complete the registration process
4. Note down your **Organization Name** and **Account Name** (you'll need these later)

### 2. Download and Install Cursor

1. Download Cursor from [https://cursor.com/download](https://cursor.com/download)
2. Install Cursor on your system (macOS, Windows, or Linux)
3. Create a free Cursor account if you don't have one already
4. Open Cursor and sign in

## Setup Instructions

### Step 1: Clone or Download This Repository

```bash
git clone <repository-url>
cd snowflake-mcp-demo
```

Or download and extract the repository files to a local directory.

### Step 2: Set Up Snowflake Database and Sample Data

1. Log in to your Snowflake account via the web interface
2. Open a new SQL worksheet
3. Run the `Data Copy Script.sql` file:
   - This script creates the `ERP_DB` database
   - Creates the `RAW_SCH` schema
   - Copies sample TPC-H data from Snowflake's sample data into your database
   - Verifies the data was copied successfully

**Note:** The script uses Snowflake's built-in sample data (`SNOWFLAKE_SAMPLE_DATA.TPCH_SF1`), so no external data files are needed.

### Step 3: Configure MCP Server in Snowflake

1. In your Snowflake SQL worksheet, run the `MCP Setup.sql` file
2. This script will:
   - Create a warehouse (`DEMO_WH_M`)
   - Create an MCP server with SQL execution capabilities
   - Set up network policies (allows connections from anywhere for demo purposes)
   - Create a programmatic access token (PAT) for authentication
   - Display your Organization Name and Account Name

3. **Important:** Copy the following values from the script output:
   - **Organization Name** (from the `CURRENT_ORGANIZATION_NAME()` query)
   - **Account Name** (from the `CURRENT_ACCOUNT_NAME()` query)
   - **Programmatic Access Token** (you'll need to retrieve this from Snowflake)

### Step 4: Retrieve Your Programmatic Access Token

1. In Snowflake, navigate to: **Admin** → **Users & Roles**
2. Find your user (e.g., `USERNAME`)
3. Click on your user → **Security** tab
4. Find the token named `ADMIN_PAT` and copy it
5. **Important:** Save this token - you won't be able to see it again after closing the dialog

### Step 5: Configure Cursor MCP Settings

1. In Cursor, open the MCP configuration file:
   - The file is typically located at: `~/.cursor/mcp.json` (macOS/Linux) or `%APPDATA%\Cursor\mcp.json` (Windows)
   - Or create/edit `mcp.json` in your project root (this repository includes a template)

2. Update the `mcp.json` file with your Snowflake details:

```json
{
  "mcpServers": {
    "Snowflake MCP Server": {
      "url": "https://<ORGNAME>-<ACCOUNTNAME>.snowflakecomputing.com/api/v2/databases/ERP_DB/schemas/public/mcp-servers/DEMO_MCP_SERVER",
      "headers": {
        "Authorization": "Bearer <SNOWFLAKE_TOKEN_HERE>"
      }
    }
  }
}
```

Replace:
- `<ORGNAME>` with your Organization Name (from Step 3)
- `<ACCOUNTNAME>` with your Account Name (from Step 3)
- `<SNOWFLAKE_TOKEN_HERE>` with your Programmatic Access Token (from Step 4)

3. Save the file and restart Cursor if needed

### Step 6: Verify MCP Connection

1. Open a new chat in Cursor
2. Try asking the AI assistant: "Show me all tables in the ERP_DB database"
3. The AI should be able to connect to Snowflake and execute queries

## Using the Demo

### Example Queries You Can Try

Once set up, you can ask Cursor AI to:

- "Show me all tables in the ERP_DB database"
- "Create a Bronze layer table for orders"
- "Build a Silver layer materialized view that cleanses the customer data"
- "Create a Gold layer view that shows total revenue by region"
- "What's the schema of the ORDERS table?"

### Medallion Architecture

This demo follows the Medallion Architecture pattern:
- **Bronze Layer:** Raw data ingestion (already set up in `RAW_SCH`)
- **Silver Layer:** Cleaned and deduplicated data (create materialized views)
- **Gold Layer:** Aggregated business metrics (create views)

The AI assistant is configured to follow best practices for this architecture. See `AGENTS.md` for detailed instructions on how the AI should operate.

## Files in This Repository

- **`README.md`** - This file, setup instructions
- **`MCP Setup.sql`** - Snowflake MCP server configuration script
- **`Data Copy Script.sql`** - Script to copy sample data into your database
- **`mcp.json`** - Template for Cursor MCP configuration
- **`AGENTS.md`** - Instructions for the AI agent on how to build the Medallion Architecture

## Troubleshooting

### Connection Issues

- **Verify your token:** Make sure the Programmatic Access Token is correct and hasn't expired
- **Check network policy:** The setup script creates an open network policy. If you're in a restricted environment, you may need to adjust this
- **Verify URL format:** Ensure the MCP URL uses the correct format: `https://<ORGNAME>-<ACCOUNTNAME>.snowflakecomputing.com/...`

### SQL Execution Errors

- **Check warehouse:** Ensure the warehouse `DEMO_WH_M` is running (it auto-suspends after inactivity)
- **Verify database:** Make sure `ERP_DB` exists and contains the sample data
- **Check permissions:** Your user needs `ACCOUNTADMIN` role (or appropriate permissions)

### Cursor AI Not Responding

- **Restart Cursor:** Sometimes a restart is needed after MCP configuration changes
- **Check MCP logs:** Look for any error messages in Cursor's developer console
- **Verify JSON syntax:** Ensure your `mcp.json` file has valid JSON syntax

## Security Notes

⚠️ **Critical Security Warnings:**

- The demo uses an open network policy (`0.0.0.0/0`) - **NEVER use this in production**
- The Programmatic Access Token has `ACCOUNTADMIN` role - **NEVER use this in production**
- These configurations are for demo purposes only and should **NEVER** be used in organizational or production environments
- Store your token securely and never commit it to version control

## Next Steps

1. Explore the sample data using natural language queries in Cursor
2. Build your Medallion Architecture layers (Bronze → Silver → Gold)
3. Experiment with different data transformations and aggregations
4. Review the `AGENTS.md` file to understand how the AI assistant is configured

## Support

Further reading:
- Snowflake Documentation: [https://docs.snowflake.com/](https://docs.snowflake.com/)
- Cursor Documentation: [https://cursor.com/docs](https://cursor.com/docs)
- MCP Protocol: [https://modelcontextprotocol.io/](https://modelcontextprotocol.io/)

---

**Gustav Lindström, Forefront, 2025-12-18**
