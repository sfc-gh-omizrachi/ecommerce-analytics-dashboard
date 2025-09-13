-- =====================================================================================
-- STREAMLIT IN SNOWFLAKE (SiS) DEPLOYMENT SCRIPT
-- E-commerce Analytics Dashboard Deployment
-- =====================================================================================
--
-- PURPOSE:
-- This script deploys the e-commerce analytics dashboard as a native Streamlit 
-- application within Snowflake, providing secure, scalable, and integrated 
-- analytics accessible through Snowsight.
--
-- DEPLOYMENT OVERVIEW:
-- - Application Name: ecommerce_analytics_dashboard
-- - Database: CURSOR_DB
-- - Schema: "e-commerce-retail"
-- - Compute Warehouse: COMPUTE_WH
-- - Root Location: Snowflake internal stage
-- - Main File: streamlit_app.py
--
-- PREREQUISITES:
-- 1. Synthetic e-commerce dataset must be loaded (run ecommerce_synthetic_data.sql)
-- 2. Application files must be uploaded to Snowflake stage:
--    - streamlit_app.py (main application file)
--    - requirements.txt (Python dependencies)
-- 3. Proper role permissions for Streamlit creation and usage
-- 4. Active warehouse for query execution
--
-- DEPLOYMENT STEPS:
-- 1. Set database/schema/warehouse context
-- 2. Create Streamlit application with configuration
-- 3. Grant usage permissions to appropriate roles
-- 4. Validate deployment with SHOW STREAMLITS command
--
-- ACCESS METHODS:
-- - Snowsight UI: Projects > Streamlit > ecommerce_analytics_dashboard
-- - Direct URL: https://app.snowflake.com/[account]/[region]/[deployment_id]
-- - SQL: SELECT SYSTEM$GET_STREAMLIT_URL('ecommerce_analytics_dashboard')
--
-- SECURITY MODEL:
-- - Inherits Snowflake role-based access control
-- - Uses native session authentication
-- - Secure data access through existing database permissions
-- - No external authentication required
--
-- PERFORMANCE CHARACTERISTICS:
-- - Scales with Snowflake warehouse size
-- - Automatic session management
-- - Built-in caching through Streamlit decorators
-- - Query pushdown optimization
--
-- MAINTENANCE:
-- - Update application: Re-upload files and recreate Streamlit
-- - Scaling: Adjust QUERY_WAREHOUSE size as needed
-- - Monitoring: Use Snowflake query history for performance tracking
--
-- AUTHOR: Generated for e-commerce analytics demonstration
-- VERSION: 1.0
-- EXECUTION TIME: < 1 minute
-- REQUIRES: Snowflake account with Streamlit support
--
-- =====================================================================================

USE DATABASE CURSOR_DB;
USE SCHEMA "e-commerce-retail";
USE WAREHOUSE COMPUTE_WH;

-- Create the Streamlit app
CREATE OR REPLACE STREAMLIT ecommerce_analytics_dashboard
ROOT_LOCATION = '@CURSOR_DB."e-commerce-retail".streamlit_stage'
MAIN_FILE = 'streamlit_app.py'
QUERY_WAREHOUSE = 'COMPUTE_WH'
TITLE = 'E-commerce Analytics Dashboard'
COMMENT = 'Interactive e-commerce analytics dashboard with real-time insights from synthetic dataset';

-- Grant usage to roles that need access
GRANT USAGE ON STREAMLIT ecommerce_analytics_dashboard TO ROLE ACCOUNTADMIN;

-- Show the created Streamlit app
SHOW STREAMLITS;
