#!/usr/bin/env python3
"""
E-commerce Analytics Dashboard Launcher

This utility script provides a convenient way to test the Snowflake connection
and launch the Streamlit dashboard with proper error handling and user guidance.

FUNCTIONALITY:
- Tests Snowflake connectivity before launching dashboard
- Validates database access and data availability
- Launches Streamlit with optimized settings
- Provides user-friendly error messages and setup instructions

USAGE:
    python launch_dashboard.py

REQUIREMENTS:
- Valid Snowflake environment (SiS, SnowSQL, or configured SnowCLI)
- Required Python packages: streamlit, snowflake-snowpark-python
- Proper database permissions for CURSOR_DB."e-commerce-retail"

EXECUTION FLOW:
1. Performs connection test using get_active_session()
2. Validates database/schema/warehouse access
3. Checks data availability (customer count)
4. Launches Streamlit dashboard on port 8501
5. Handles user interruption and errors gracefully

AUTHOR: Generated for e-commerce analytics demonstration
VERSION: 1.0
COMPATIBLE: Snowflake environments with Snowpark support
"""

# ====================================================================================
# IMPORTS AND DEPENDENCIES
# ====================================================================================

import subprocess  # For launching Streamlit as subprocess
import sys        # For Python executable path and system functions

# ====================================================================================
# CONNECTION TESTING FUNCTIONS
# ====================================================================================

def test_connection():
    """
    Test Snowflake connection and validate environment setup
    
    This function performs comprehensive connection testing including:
    - Snowpark session establishment
    - Database/schema/warehouse access validation  
    - Data availability verification
    - Error reporting with user-friendly messages
    
    Returns:
        bool: True if connection successful and data accessible, False otherwise
        
    Connection Test Steps:
    1. Import get_active_session from snowflake.snowpark.context
    2. Establish session and set database context
    3. Execute test query to verify data access
    4. Report connection status and data statistics
    
    Error Handling:
    - Catches all exceptions during connection process
    - Provides specific error messages for troubleshooting
    - Suggests setup instructions for failed connections
    """
    print("🔍 Testing Snowflake connection...")
    try:
        from snowflake.snowpark.context import get_active_session
        session = get_active_session()
        session.sql("USE DATABASE CURSOR_DB").collect()
        session.sql('USE SCHEMA "e-commerce-retail"').collect()
        session.sql("USE WAREHOUSE COMPUTE_WH").collect()
        
        # Quick data check
        result = session.sql("SELECT COUNT(*) FROM customers").collect()
        customer_count = result[0][0] if result else 0
        
        print(f"✅ Connected to Snowflake successfully")
        print(f"📊 Found {customer_count:,} customers in database")
        return True
        
    except Exception as e:
        print(f"❌ Connection test failed: {str(e)}")
        print("\n💡 Make sure you're running this in a Snowflake environment")
        print("   with proper authentication (Snowsight, SnowSQL, etc.)")
        return False

def launch_dashboard():
    """
    Launch the Streamlit dashboard with optimized settings
    
    This function starts the Streamlit application using subprocess to ensure
    proper process management and user control. Configured for optimal
    performance and user experience.
    
    Streamlit Configuration:
    - Port: 8501 (standard Streamlit port)
    - Headless mode: Prevents automatic browser opening
    - Module execution: Uses python -m streamlit for compatibility
    
    Error Handling:
    - Catches KeyboardInterrupt for graceful user-initiated shutdown
    - Handles general exceptions with informative error messages
    - Provides process control for long-running dashboard
    """
    print("\n🚀 Launching E-commerce Analytics Dashboard...")
    try:
        subprocess.run([
            sys.executable, "-m", "streamlit", "run", 
            "ecommerce_dashboard.py",
            "--server.port", "8501",
            "--server.headless", "true"
        ])
    except KeyboardInterrupt:
        print("\n👋 Dashboard stopped by user")
    except Exception as e:
        print(f"❌ Failed to launch dashboard: {str(e)}")

if __name__ == "__main__":
    print("🎯 E-commerce Analytics Dashboard Launcher")
    print("=" * 50)
    
    if test_connection():
        launch_dashboard()
    else:
        print("\n❌ Cannot launch dashboard without valid connection")
        print("\n📋 Setup Instructions:")
        print("1. Ensure you're in a Snowflake environment")
        print("2. Install requirements: pip install -r requirements.txt") 
        print("3. Run: streamlit run ecommerce_dashboard.py")
