"""
E-commerce Analytics Dashboard - Streamlit in Snowflake (SiS)

This is a comprehensive e-commerce analytics dashboard built specifically for deployment
as a Streamlit in Snowflake (SiS) application. The dashboard provides real-time insights
into key business metrics, customer segmentation, product performance, and sales trends
using synthetic e-commerce data stored in Snowflake.

Key Features:
- Real-time business metrics (customers, orders, revenue, AOV)
- Interactive visualizations using Plotly
- Customer segmentation analysis
- Top-selling products analysis
- Monthly sales trend analysis
- Responsive design with caching for performance
- Native Snowflake integration using Snowpark

Technical Architecture:
- Built for Streamlit in Snowflake (SiS) environment
- Uses get_active_session() for native Snowflake connectivity
- Implements data caching with 5-minute TTL for performance
- Uses fully qualified table names (no USE statements for SiS compatibility)
- Responsive UI with custom CSS styling

Database Schema:
- Database: CURSOR_DB
- Schema: "e-commerce-retail"
- Tables: customers, orders, products, order_items

Author: Generated for e-commerce analytics demonstration
Version: 1.0 (SiS optimized)
Dependencies: streamlit, pandas, plotly, snowflake-snowpark-python
"""

# ====================================================================================
# IMPORTS AND DEPENDENCIES
# ====================================================================================

# Streamlit: Web application framework for building interactive dashboards
import streamlit as st

# Pandas: Data manipulation and analysis library for handling DataFrames
import pandas as pd

# Plotly: Interactive visualization library for creating charts and graphs
import plotly.express as px      # High-level interface for creating statistical charts
import plotly.graph_objects as go # Low-level interface for custom chart configurations

# DateTime utilities: For handling date and time operations (imported but not used in current version)
from datetime import datetime, timedelta

# Snowflake Snowpark: Native Python library for Snowflake data operations
# get_active_session() retrieves the current Snowflake session in SiS environment
from snowflake.snowpark.context import get_active_session

# ====================================================================================
# STREAMLIT PAGE CONFIGURATION
# ====================================================================================

# Configure the Streamlit page settings for optimal dashboard experience
st.set_page_config(
    page_title="E-commerce Analytics Dashboard",  # Browser tab title
    page_icon="📊",                              # Browser tab icon (emoji)
    layout="wide",                               # Use full width of browser window
    initial_sidebar_state="collapsed"           # Start with sidebar minimized
)

# ====================================================================================
# CUSTOM CSS STYLING
# ====================================================================================

# Inject custom CSS to enhance the visual appearance of the dashboard
# This creates a more professional and branded look beyond default Streamlit styling
st.markdown("""
<style>
    /* Main dashboard header styling */
    .main-header {
        font-size: 2.5rem;           /* Large, prominent header text */
        font-weight: 600;            /* Semi-bold font weight */
        color: #1f77b4;             /* Professional blue color */
        text-align: center;         /* Center-aligned text */
        margin-bottom: 2rem;        /* Spacing below header */
    }
    
    /* Metric card styling for KPI displays */
    .metric-card {
        background-color: #f8f9fa;  /* Light gray background */
        padding: 1rem;              /* Internal spacing */
        border-radius: 8px;         /* Rounded corners */
        border: 1px solid #dee2e6;  /* Subtle border */
    }
    
    /* Enhanced font size for metric values */
    .stMetric > div > div > div > div {
        font-size: 2rem;            /* Larger metric value text */
    }
</style>
""", unsafe_allow_html=True)

# ====================================================================================
# SNOWFLAKE SESSION MANAGEMENT
# ====================================================================================

@st.cache_resource
def get_session():
    """
    Initialize and return Snowflake session for SiS environment
    
    This function leverages Streamlit's @st.cache_resource decorator to ensure
    the Snowflake session is created only once and reused across user interactions.
    In a SiS environment, get_active_session() provides direct access to the
    current Snowflake session without requiring additional authentication.
    
    Returns:
        snowflake.snowpark.session.Session: Active Snowflake session object
        
    Note:
        - Uses @st.cache_resource to prevent repeated session creation
        - No USE statements needed as SiS manages database/schema context
        - Session is automatically authenticated in SiS environment
    """
    session = get_active_session()  # Get the active SiS session
    return session

# ====================================================================================
# DATA RETRIEVAL FUNCTIONS
# ====================================================================================

@st.cache_data(ttl=300)  # Cache for 5 minutes (300 seconds)
def get_total_metrics():
    """
    Retrieve key business metrics from the e-commerce database
    
    This function calculates and returns fundamental KPIs including total customers,
    orders, revenue, and average order value. Data is cached for 5 minutes to improve
    performance and reduce database load.
    
    Returns:
        dict: Dictionary containing business metrics with keys:
            - 'total_customers': Number of unique customers
            - 'total_orders': Number of completed orders (excluding cancelled)
            - 'total_revenue': Sum of all order amounts
            - 'avg_order_value': Average value per order
        None: If query fails or returns no data
        
    Database Tables Used:
        - CURSOR_DB."e-commerce-retail".customers: Customer master data
        - CURSOR_DB."e-commerce-retail".orders: Order transaction data
        
    Query Logic:
        - Uses LEFT JOIN to include all customers (even without orders)
        - Excludes cancelled orders from calculations
        - Uses COALESCE to handle NULL values in aggregations
    """
    try:
        # Get the cached Snowflake session
        session = get_session()
        
        # SQL query to calculate key business metrics
        query = """
        SELECT 
            COUNT(DISTINCT c.customer_id) as total_customers,    -- Unique customer count
            COUNT(DISTINCT o.order_id) as total_orders,         -- Total completed orders
            COALESCE(SUM(o.total_amount), 0) as total_revenue,  -- Sum of all order values
            COALESCE(AVG(o.total_amount), 0) as avg_order_value -- Average order value
        FROM CURSOR_DB."e-commerce-retail".customers c
        LEFT JOIN CURSOR_DB."e-commerce-retail".orders o ON c.customer_id = o.customer_id
        WHERE o.order_status != 'Cancelled'  -- Exclude cancelled orders
        """
        
        # Execute query and collect results
        result = session.sql(query).collect()
        if result:
            row = result[0]  # Get first (and only) row of results
            # Convert Snowflake row to Python dictionary with proper data types
            return {
                'total_customers': int(row['TOTAL_CUSTOMERS']),    # Convert to integer
                'total_orders': int(row['TOTAL_ORDERS']),         # Convert to integer
                'total_revenue': float(row['TOTAL_REVENUE']),     # Convert to float
                'avg_order_value': float(row['AVG_ORDER_VALUE'])  # Convert to float
            }
    except Exception as e:
        # Display error in Streamlit UI and log the exception
        st.error(f"Error fetching metrics: {str(e)}")
    return None  # Return None if query fails

@st.cache_data(ttl=300)  # Cache for 5 minutes (300 seconds)
def get_top_products(limit=10):
    """
    Retrieve top-selling products ranked by total revenue
    
    This function identifies the best-performing products by calculating total revenue
    and quantity sold for each product. Results are sorted by revenue in descending
    order and limited to the specified number of products.
    
    Args:
        limit (int): Maximum number of products to return (default: 10)
        
    Returns:
        pandas.DataFrame: DataFrame containing product performance data with columns:
            - 'product_name': Name of the product
            - 'category': Product category
            - 'total_quantity_sold': Total units sold across all orders
            - 'total_revenue': Total revenue generated by the product
        None: If query fails or returns no data
        
    Database Tables Used:
        - CURSOR_DB."e-commerce-retail".products: Product master data
        - CURSOR_DB."e-commerce-retail".order_items: Individual order line items
        - CURSOR_DB."e-commerce-retail".orders: Order header information
        
    Query Logic:
        - Joins products, order_items, and orders tables
        - Groups by product name and category
        - Sums quantity and revenue (total_price) for each product
        - Excludes cancelled orders
        - Orders by total revenue descending
    """
    try:
        # Get the cached Snowflake session
        session = get_session()
        
        # SQL query to find top-selling products by revenue
        # Using f-string to inject the limit parameter (safe since limit is controlled)
        query = f"""
        SELECT 
            p.product_name,                              -- Product name for display
            p.category,                                  -- Product category for grouping/coloring
            SUM(oi.quantity) as total_quantity_sold,     -- Total units sold across all orders
            SUM(oi.total_price) as total_revenue         -- Total revenue from this product
        FROM CURSOR_DB."e-commerce-retail".products p
        JOIN CURSOR_DB."e-commerce-retail".order_items oi ON p.product_id = oi.product_id
        JOIN CURSOR_DB."e-commerce-retail".orders o ON oi.order_id = o.order_id
        WHERE o.order_status != 'Cancelled'             -- Exclude cancelled orders
        GROUP BY p.product_name, p.category             -- Group by product and category
        ORDER BY total_revenue DESC                     -- Sort by revenue (highest first)
        LIMIT {limit}                                   -- Limit results to specified count
        """
        
        # Execute query and collect results
        result = session.sql(query).collect()
        if result:
            # Convert Snowflake result set to list of dictionaries
            data = []
            for row in result:
                data.append({
                    'product_name': row['PRODUCT_NAME'],                      # Keep original string
                    'category': row['CATEGORY'],                             # Keep original string
                    'total_quantity_sold': int(row['TOTAL_QUANTITY_SOLD']),  # Convert to integer
                    'total_revenue': float(row['TOTAL_REVENUE'])             # Convert to float
                })
            # Return as pandas DataFrame for easy manipulation in Plotly
            return pd.DataFrame(data)
    except Exception as e:
        # Display error in Streamlit UI and log the exception
        st.error(f"Error fetching top products: {str(e)}")
    return None  # Return None if query fails

@st.cache_data(ttl=300)  # Cache for 5 minutes (300 seconds)
def get_monthly_sales_trend():
    """
    Retrieve monthly sales trends for the last 12 months
    
    This function provides time-series data showing sales performance over time,
    including order count, revenue, and unique customer counts per month.
    Essential for identifying seasonal patterns and growth trends.
    
    Returns:
        pandas.DataFrame: DataFrame containing monthly trend data with columns:
            - 'month': Month (truncated to first day of month)
            - 'order_count': Number of orders in that month
            - 'total_revenue': Total revenue for that month
            - 'unique_customers': Number of unique customers who ordered
        None: If query fails or returns no data
        
    Database Tables Used:
        - CURSOR_DB."e-commerce-retail".orders: Order transaction data
        
    Query Logic:
        - Uses DATE_TRUNC to group orders by month
        - Filters to last 12 months using DATEADD function
        - Excludes cancelled orders
        - Calculates distinct counts and sums per month
    """
    try:
        session = get_session()
        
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
        
        result = session.sql(query).collect()
        if result:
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
        session = get_session()
        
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
        
        result = session.sql(query).collect()
        if result:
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

# ====================================================================================
# MAIN DASHBOARD FUNCTION
# ====================================================================================

def main():
    """
    Main dashboard function that renders the complete e-commerce analytics interface
    
    This function orchestrates the entire dashboard layout and functionality, including:
    1. Header and branding
    2. Sidebar controls for data refresh
    3. Key Performance Indicators (KPIs) section
    4. Interactive visualizations (charts and graphs)
    5. Data tables and detailed breakdowns
    6. Footer with technical information
    
    Dashboard Layout Structure:
    - Header: Title and subtitle with custom styling
    - Sidebar: Control panel with refresh button and environment info
    - Metrics Row: 4-column KPI display (customers, orders, revenue, AOV)
    - Charts Row 1: Top products (bar chart) + Customer segments (pie chart)  
    - Charts Row 2: Monthly trends (dual-axis line chart)
    - Data Table: Customer segment summary with formatted values
    - Footer: Technical credits and information
    
    Data Flow:
    - All data is fetched via cached functions for performance
    - Error handling displays user-friendly messages
    - Responsive design adapts to different screen sizes
    - Real-time refresh capability through sidebar controls
    """
    # Header
    st.markdown('<h1 class="main-header">📊 E-commerce Analytics Dashboard</h1>', unsafe_allow_html=True)
    st.markdown('<p style="text-align: center; color: #666; font-size: 1.1rem;">🚀 Powered by Streamlit in Snowflake</p>', unsafe_allow_html=True)
    
    # Sidebar for refresh
    with st.sidebar:
        st.header("Dashboard Controls")
        if st.button("🔄 Refresh Data", type="primary"):
            st.cache_data.clear()
            st.rerun()
        
        st.markdown("---")
        st.markdown("**Environment:** Streamlit in Snowflake")
        st.markdown("**Database:** CURSOR_DB")
        st.markdown("**Schema:** e-commerce-retail")
        st.markdown("**Warehouse:** COMPUTE_WH")
    
    # Key Metrics Row
    st.subheader("📈 Key Business Metrics")
    
    metrics = get_total_metrics()
    if metrics:
        col1, col2, col3, col4 = st.columns(4)
        
        with col1:
            st.metric(
                label="👥 Total Customers",
                value=f"{metrics['total_customers']:,}",
                help="Unique customers in the database"
            )
        
        with col2:
            st.metric(
                label="🛒 Total Orders",
                value=f"{metrics['total_orders']:,}",
                help="Total orders excluding cancelled ones"
            )
        
        with col3:
            st.metric(
                label="💰 Total Revenue",
                value=f"${metrics['total_revenue']:,.2f}",
                help="Total revenue from all orders"
            )
        
        with col4:
            st.metric(
                label="📊 Avg Order Value",
                value=f"${metrics['avg_order_value']:.2f}",
                help="Average value per order"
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
                height=400,
                color_discrete_sequence=px.colors.qualitative.Set3
            )
            fig.update_layout(
                yaxis={'categoryorder': 'total ascending'},
                showlegend=True,
                legend=dict(orientation="v", yanchor="top", y=1, xanchor="left", x=1.02)
            )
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
                height=400,
                color_discrete_sequence=px.colors.qualitative.Pastel
            )
            fig.update_traces(textposition='inside', textinfo='percent+label')
            fig.update_layout(showlegend=True)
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
            marker=dict(size=8),
            yaxis='y'
        ))
        
        # Add order count line
        fig.add_trace(go.Scatter(
            x=trend_data['month'],
            y=trend_data['order_count'],
            mode='lines+markers',
            name='Order Count',
            line=dict(color='#ff7f0e', width=3),
            marker=dict(size=8),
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
            height=500,
            hovermode='x unified'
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
        display_segments['customer_count'] = display_segments['customer_count'].apply(lambda x: f"{x:,}")
        
        display_segments = display_segments.rename(columns={
            'customer_segment': 'Segment',
            'customer_count': 'Customer Count',
            'avg_lifetime_value': 'Avg Lifetime Value',
            'total_lifetime_value': 'Total Lifetime Value'
        })
        
        st.dataframe(
            display_segments, 
            use_container_width=True
        )
    
    # Footer
    st.markdown("---")
    st.markdown(
        """
        <div style='text-align: center; color: #666; font-size: 0.9rem;'>
            <p>🏔️ Streamlit in Snowflake | 📊 E-commerce Analytics | 🔄 Real-time Data</p>
            <p style='font-size: 0.8rem;'>Built with Snowpark, Streamlit, and Plotly</p>
        </div>
        """, 
        unsafe_allow_html=True
    )

# ====================================================================================
# APPLICATION ENTRY POINT
# ====================================================================================

if __name__ == "__main__":
    """
    Application entry point for Streamlit in Snowflake (SiS) deployment
    
    This conditional block ensures the main() function is called when the script
    is executed directly by Streamlit. In a SiS environment, this is automatically
    handled by the Streamlit runtime.
    
    Execution Flow:
    1. Streamlit loads and executes this script
    2. Page configuration is applied
    3. CSS styling is injected
    4. Session management is initialized
    5. main() function renders the dashboard
    6. User interactions trigger cached data refreshes
    """
    main()  # Render the complete dashboard interface
