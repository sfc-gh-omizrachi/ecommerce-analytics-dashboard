"""
E-commerce Analytics Dashboard - Local/Hybrid Version

This is a comprehensive e-commerce analytics dashboard designed to work in multiple environments:
- Local development with SnowCLI authentication
- Streamlit in Snowflake (SiS) environment with native session
- Hybrid deployment supporting both authentication methods

The dashboard provides real-time insights into key business metrics, customer segmentation,
product performance, and sales trends using synthetic e-commerce data stored in Snowflake.

Key Features:
- Hybrid authentication (SiS native session + SnowCLI fallback)
- Real-time business metrics (customers, orders, revenue, AOV)
- Interactive visualizations using Plotly
- Customer segmentation analysis
- Top-selling products analysis
- Monthly sales trend analysis with dual-axis charts
- Performance optimization with caching (5-minute TTL)
- Error handling with user-friendly messages
- Responsive design with custom CSS styling

Technical Architecture:
- Primary: get_active_session() for SiS environment
- Fallback: SnowCLI subprocess execution for local development
- Data caching with @st.cache_data for performance
- JSON parsing of SnowCLI output for local execution
- Fully qualified table names for database queries
- Temporary file management for SQL execution

Authentication Flow:
1. Try get_active_session() (SiS environment)
2. Fall back to SnowCLI subprocess execution (local development)
3. Handle authentication failures gracefully

Database Schema:
- Database: CURSOR_DB
- Schema: "e-commerce-retail"  
- Tables: customers, orders, products, order_items

Dependencies:
- streamlit: Web application framework
- pandas: Data manipulation and analysis
- plotly: Interactive visualizations
- snowflake-snowpark-python: SiS session management
- subprocess: SnowCLI command execution
- tempfile: Temporary SQL file management
- json: SnowCLI output parsing

Author: Generated for e-commerce analytics demonstration
Version: 1.0 (Hybrid authentication)
"""

# ====================================================================================
# IMPORTS AND DEPENDENCIES
# ====================================================================================

# Streamlit: Web application framework for building interactive dashboards  
import streamlit as st

# Pandas: Data manipulation and analysis library for handling DataFrames
import pandas as pd

# Plotly: Interactive visualization library for creating charts and graphs
import plotly.express as px      # High-level interface for statistical charts
import plotly.graph_objects as go # Low-level interface for custom chart configurations

# DateTime utilities: For handling date and time operations
from datetime import datetime, timedelta

# Warning suppression: Hide deprecation warnings for cleaner output
import warnings
warnings.filterwarnings('ignore')

# Page configuration
st.set_page_config(
    page_title="E-commerce Analytics Dashboard",
    page_icon="📊",
    layout="wide",
    initial_sidebar_state="collapsed"
)

# Custom CSS for better styling
st.markdown("""
<style>
    .main-header {
        font-size: 2.5rem;
        font-weight: 600;
        color: #1f77b4;
        text-align: center;
        margin-bottom: 2rem;
    }
    .metric-card {
        background-color: #f8f9fa;
        padding: 1rem;
        border-radius: 8px;
        border: 1px solid #dee2e6;
    }
    .stMetric > div > div > div > div {
        font-size: 2rem;
    }
</style>
""", unsafe_allow_html=True)

# ====================================================================================
# HYBRID SNOWFLAKE CONNECTION MANAGEMENT
# ====================================================================================

@st.cache_resource
def get_snowflake_connection():
    """
    Initialize Snowflake connection with hybrid authentication support
    
    This function implements a robust authentication strategy that works across
    different deployment environments:
    
    1. SiS Environment: Uses get_active_session() for native Snowflake session
    2. Local Environment: Falls back to SnowCLI subprocess execution
    3. Error Handling: Graceful degradation with user-friendly error messages
    
    Authentication Priority:
    1. Try get_active_session() (Streamlit in Snowflake)
    2. Fall back to "snowcli" string identifier for subprocess execution
    3. Return None on complete failure with error message
    
    Returns:
        snowflake.snowpark.session.Session: Active Snowflake session (SiS)
        str: "snowcli" identifier for subprocess execution (local)
        None: If all authentication methods fail
        
    Caching Strategy:
        - Uses @st.cache_resource to prevent repeated connection attempts
        - Session/connection state persists across Streamlit reruns
        - Clears automatically on app restart or cache invalidation
        
    Environment Setup:
        - SiS: Automatic session with warehouse/database context
        - Local: Requires SnowCLI configuration with "DOCAI Snowflake connection"
    """
    try:
        # First try to get active session (works in Snowflake environment)
        from snowflake.snowpark.context import get_active_session
        session = get_active_session()
        
        # Set the context to our e-commerce database
        session.sql("USE DATABASE CURSOR_DB").collect()
        session.sql('USE SCHEMA "e-commerce-retail"').collect()
        session.sql("USE WAREHOUSE COMPUTE_WH").collect()
        
        return session
    except:
        try:
            # If that fails, try SnowCLI connection (works locally)
            import subprocess
            import json
            
            # Use SnowCLI to execute queries - this leverages existing authentication
            st.info("🔗 Using SnowCLI for Snowflake connection...")
            return "snowcli"  # Return marker for SnowCLI mode
        except Exception as e:
            st.error(f"Failed to connect to Snowflake: {str(e)}")
            st.info("Please ensure you have SnowCLI configured or run this in a Snowflake environment.")
            return None

# Helper function to execute queries
def execute_query(query):
    """Execute query using available connection method"""
    session = get_snowflake_connection()
    if not session:
        return None
    
    if session == "snowcli":
        # Use SnowCLI for query execution
        import subprocess
        import tempfile
        import json
        
        try:
            with tempfile.NamedTemporaryFile(mode='w', suffix='.sql', delete=False) as f:
                f.write(query)
                temp_file = f.name
            
            result = subprocess.run([
                'snow', 'sql', '-f', temp_file, '--connection', 'DOCAI Snowflake connection', '--format', 'json'
            ], capture_output=True, text=True)
            
            import os
            os.unlink(temp_file)  # Clean up temp file
            
            if result.returncode == 0:
                # Parse JSON output from SnowCLI
                try:
                    data = json.loads(result.stdout.strip())
                    return data if isinstance(data, list) else []
                except json.JSONDecodeError as e:
                    st.error(f"Failed to parse query results: {e}")
                    return None
            else:
                st.error(f"Query failed: {result.stderr}")
                return None
                
        except Exception as e:
            st.error(f"Error executing query via SnowCLI: {str(e)}")
            return None
    else:
        # Use Snowpark session
        try:
            result = session.sql(query).collect()
            return [dict(row.asDict()) for row in result] if result else []
        except Exception as e:
            st.error(f"Error executing query: {str(e)}")
            return None

# Data fetching functions with caching
@st.cache_data(ttl=300)  # Cache for 5 minutes
def get_total_metrics():
    """Get key business metrics"""
    try:
        query = """
        SELECT 
            COUNT(DISTINCT c.customer_id) as total_customers,
            COUNT(DISTINCT o.order_id) as total_orders,
            COALESCE(SUM(o.total_amount), 0) as total_revenue,
            COALESCE(AVG(o.total_amount), 0) as avg_order_value
        FROM CURSOR_DB."e-commerce-retail".customers c
        LEFT JOIN CURSOR_DB."e-commerce-retail".orders o ON c.customer_id = o.customer_id
        WHERE o.order_status != 'Cancelled'
        """
        
        result = execute_query(query)
        if result and len(result) > 0:
            row = result[0]
            return {
                'total_customers': int(row['TOTAL_CUSTOMERS']),
                'total_orders': int(row['TOTAL_ORDERS']),
                'total_revenue': float(row['TOTAL_REVENUE']),
                'avg_order_value': float(row['AVG_ORDER_VALUE'])
            }
    except Exception as e:
        st.error(f"Error fetching metrics: {str(e)}")
    return None

@st.cache_data(ttl=300)
def get_top_products(limit=10):
    """Get top-selling products by revenue"""
    try:
        query = f"""
        SELECT 
            p.product_name,
            p.category,
            SUM(oi.quantity) as total_quantity_sold,
            SUM(oi.total_price) as total_revenue
        FROM CURSOR_DB."e-commerce-retail".products p
        JOIN CURSOR_DB."e-commerce-retail".order_items oi ON p.product_id = oi.product_id
        JOIN CURSOR_DB."e-commerce-retail".orders o ON oi.order_id = o.order_id
        WHERE o.order_status != 'Cancelled'
        GROUP BY p.product_name, p.category
        ORDER BY total_revenue DESC
        LIMIT {limit}
        """
        
        result = execute_query(query)
        if result and len(result) > 0:
            data = []
            for row in result:
                data.append({
                    'product_name': row['PRODUCT_NAME'],
                    'category': row['CATEGORY'],
                    'total_quantity_sold': int(row['TOTAL_QUANTITY_SOLD']),
                    'total_revenue': float(row['TOTAL_REVENUE'])
                })
            return pd.DataFrame(data)
    except Exception as e:
        st.error(f"Error fetching top products: {str(e)}")
    return None

@st.cache_data(ttl=300)
def get_monthly_sales_trend():
    """Get monthly sales trend for the last 12 months"""
    try:
        query = """
        SELECT 
            DATE_TRUNC('MONTH', o.order_date) as month,
            COUNT(DISTINCT o.order_id) as order_count,
            SUM(o.total_amount) as total_revenue,
            COUNT(DISTINCT o.customer_id) as unique_customers
        FROM CURSOR_DB."e-commerce-retail".orders o
        WHERE o.order_status != 'Cancelled'
            AND o.order_date >= DATEADD('MONTH', -12, CURRENT_DATE())
        GROUP BY DATE_TRUNC('MONTH', o.order_date)
        ORDER BY month
        """
        
        result = execute_query(query)
        if result and len(result) > 0:
            data = []
            for row in result:
                data.append({
                    'month': row['MONTH'],
                    'order_count': int(row['ORDER_COUNT']),
                    'total_revenue': float(row['TOTAL_REVENUE']),
                    'unique_customers': int(row['UNIQUE_CUSTOMERS'])
                })
            return pd.DataFrame(data)
    except Exception as e:
        st.error(f"Error fetching sales trend: {str(e)}")
    return None

@st.cache_data(ttl=300)
def get_customer_segments():
    """Get customer segmentation data"""
    try:
        query = """
        SELECT 
            customer_segment,
            COUNT(*) as customer_count,
            AVG(lifetime_value) as avg_lifetime_value,
            SUM(lifetime_value) as total_lifetime_value
        FROM CURSOR_DB."e-commerce-retail".customers
        GROUP BY customer_segment
        ORDER BY avg_lifetime_value DESC
        """
        
        result = execute_query(query)
        if result and len(result) > 0:
            data = []
            for row in result:
                data.append({
                    'customer_segment': row['CUSTOMER_SEGMENT'],
                    'customer_count': int(row['CUSTOMER_COUNT']),
                    'avg_lifetime_value': float(row['AVG_LIFETIME_VALUE']),
                    'total_lifetime_value': float(row['TOTAL_LIFETIME_VALUE'])
                })
            return pd.DataFrame(data)
    except Exception as e:
        st.error(f"Error fetching customer segments: {str(e)}")
    return None

# Main dashboard function
def main():
    # Header
    st.markdown('<h1 class="main-header">📊 E-commerce Analytics Dashboard</h1>', unsafe_allow_html=True)
    
    # Check connection
    session = get_snowflake_connection()
    if not session:
        st.stop()
    
    # Sidebar for refresh
    with st.sidebar:
        st.header("Dashboard Controls")
        if st.button("🔄 Refresh Data", type="primary"):
            st.cache_data.clear()
            st.rerun()
        
        st.markdown("---")
        st.markdown("**Data Source:** Snowflake")
        st.markdown("**Database:** CURSOR_DB")
        st.markdown("**Schema:** e-commerce-retail")
    
    # Key Metrics Row
    st.subheader("📈 Key Business Metrics")
    
    metrics = get_total_metrics()
    if metrics:
        col1, col2, col3, col4 = st.columns(4)
        
        with col1:
            st.metric(
                label="👥 Total Customers",
                value=f"{metrics['total_customers']:,}",
                delta=None
            )
        
        with col2:
            st.metric(
                label="🛒 Total Orders",
                value=f"{metrics['total_orders']:,}",
                delta=None
            )
        
        with col3:
            st.metric(
                label="💰 Total Revenue",
                value=f"${metrics['total_revenue']:,.2f}",
                delta=None
            )
        
        with col4:
            st.metric(
                label="📊 Avg Order Value",
                value=f"${metrics['avg_order_value']:.2f}",
                delta=None
            )
    else:
        st.error("Unable to load key metrics")
    
    st.markdown("---")
    
    # Charts Row 1
    col1, col2 = st.columns(2)
    
    with col1:
        st.subheader("🏆 Top Selling Products")
        top_products = get_top_products(10)
        if top_products is not None and not top_products.empty:
            # Create horizontal bar chart
            fig = px.bar(
                top_products.head(10),
                x='total_revenue',
                y='product_name',
                orientation='h',
                title='Top 10 Products by Revenue',
                labels={'total_revenue': 'Revenue ($)', 'product_name': 'Product'},
                color='category',
                height=400
            )
            fig.update_layout(yaxis={'categoryorder': 'total ascending'})
            st.plotly_chart(fig, use_container_width=True)
        else:
            st.info("No product data available")
    
    with col2:
        st.subheader("👥 Customer Segmentation")
        segments = get_customer_segments()
        if segments is not None and not segments.empty:
            # Create pie chart
            fig = px.pie(
                segments,
                values='customer_count',
                names='customer_segment',
                title='Customer Distribution by Segment',
                height=400
            )
            fig.update_traces(textposition='inside', textinfo='percent+label')
            st.plotly_chart(fig, use_container_width=True)
        else:
            st.info("No customer segment data available")
    
    st.markdown("---")
    
    # Monthly Trend Chart
    st.subheader("📊 Monthly Sales Trend")
    trend_data = get_monthly_sales_trend()
    if trend_data is not None and not trend_data.empty:
        # Create dual-axis chart
        fig = go.Figure()
        
        # Add revenue line
        fig.add_trace(go.Scatter(
            x=trend_data['month'],
            y=trend_data['total_revenue'],
            mode='lines+markers',
            name='Revenue ($)',
            line=dict(color='#1f77b4', width=3),
            yaxis='y'
        ))
        
        # Add order count line
        fig.add_trace(go.Scatter(
            x=trend_data['month'],
            y=trend_data['order_count'],
            mode='lines+markers',
            name='Order Count',
            line=dict(color='#ff7f0e', width=3),
            yaxis='y2'
        ))
        
        # Update layout
        fig.update_layout(
            title='Monthly Revenue and Order Trends',
            xaxis_title='Month',
            yaxis=dict(
                title='Revenue ($)',
                side='left',
                title_font=dict(color='#1f77b4'),
                tickfont=dict(color='#1f77b4')
            ),
            yaxis2=dict(
                title='Order Count',
                side='right',
                overlaying='y',
                title_font=dict(color='#ff7f0e'),
                tickfont=dict(color='#ff7f0e')
            ),
            legend=dict(x=0.02, y=0.98),
            height=500
        )
        
        st.plotly_chart(fig, use_container_width=True)
    else:
        st.info("No trend data available")
    
    # Data Summary Table
    st.markdown("---")
    st.subheader("📋 Customer Segment Summary")
    if segments is not None and not segments.empty:
        # Format the data for display
        display_segments = segments.copy()
        display_segments['avg_lifetime_value'] = display_segments['avg_lifetime_value'].apply(lambda x: f"${x:,.2f}")
        display_segments['total_lifetime_value'] = display_segments['total_lifetime_value'].apply(lambda x: f"${x:,.2f}")
        display_segments = display_segments.rename(columns={
            'customer_segment': 'Segment',
            'customer_count': 'Customer Count',
            'avg_lifetime_value': 'Avg Lifetime Value',
            'total_lifetime_value': 'Total Lifetime Value'
        })
        st.dataframe(display_segments, use_container_width=True)
    
    # Footer
    st.markdown("---")
    st.markdown(
        """
        <div style='text-align: center; color: #666; font-size: 0.9rem;'>
            <p>🚀 Powered by Snowflake & Streamlit | 📊 Real-time E-commerce Analytics</p>
        </div>
        """, 
        unsafe_allow_html=True
    )

if __name__ == "__main__":
    main()
