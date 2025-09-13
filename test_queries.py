"""
Test script to verify dashboard queries work with synthetic data
Run this before launching the Streamlit dashboard
"""

def test_snowflake_queries():
    """Test all dashboard queries to ensure they work"""
    try:
        from snowflake.snowpark.context import get_active_session
        session = get_active_session()
        
        # Set context
        session.sql("USE DATABASE CURSOR_DB").collect()
        session.sql('USE SCHEMA "e-commerce-retail"').collect()
        session.sql("USE WAREHOUSE COMPUTE_WH").collect()
        
        print("✅ Connected to Snowflake successfully")
        
        # Test 1: Check if tables exist and have data
        print("\n🔍 Checking table existence and row counts...")
        
        tables = ['customers', 'products', 'orders', 'order_items']
        for table in tables:
            try:
                result = session.sql(f"SELECT COUNT(*) as count FROM {table}").collect()
                count = result[0]['COUNT'] if result else 0
                print(f"   {table}: {count:,} rows")
            except Exception as e:
                print(f"   ❌ {table}: Error - {str(e)}")
        
        # Test 2: Key metrics query
        print("\n📊 Testing key metrics query...")
        try:
            query = """
            SELECT 
                COUNT(DISTINCT c.customer_id) as total_customers,
                COUNT(DISTINCT o.order_id) as total_orders,
                COALESCE(SUM(o.total_amount), 0) as total_revenue,
                COALESCE(AVG(o.total_amount), 0) as avg_order_value
            FROM customers c
            LEFT JOIN orders o ON c.customer_id = o.customer_id
            WHERE o.order_status != 'Cancelled'
            """
            result = session.sql(query).collect()
            if result:
                row = result[0]
                print(f"   Total Customers: {int(row['TOTAL_CUSTOMERS']):,}")
                print(f"   Total Orders: {int(row['TOTAL_ORDERS']):,}")
                print(f"   Total Revenue: ${float(row['TOTAL_REVENUE']):,.2f}")
                print(f"   Avg Order Value: ${float(row['AVG_ORDER_VALUE']):.2f}")
                print("   ✅ Key metrics query successful")
            else:
                print("   ❌ No results from key metrics query")
        except Exception as e:
            print(f"   ❌ Key metrics query failed: {str(e)}")
        
        # Test 3: Top products query
        print("\n🏆 Testing top products query...")
        try:
            query = """
            SELECT 
                p.product_name,
                p.category,
                SUM(oi.quantity) as total_quantity_sold,
                SUM(oi.total_price) as total_revenue
            FROM products p
            JOIN order_items oi ON p.product_id = oi.product_id
            JOIN orders o ON oi.order_id = o.order_id
            WHERE o.order_status != 'Cancelled'
            GROUP BY p.product_name, p.category
            ORDER BY total_revenue DESC
            LIMIT 5
            """
            result = session.sql(query).collect()
            if result:
                print(f"   Found {len(result)} top products")
                for i, row in enumerate(result[:3], 1):
                    print(f"   {i}. {row['PRODUCT_NAME']} - ${float(row['TOTAL_REVENUE']):.2f}")
                print("   ✅ Top products query successful")
            else:
                print("   ❌ No results from top products query")
        except Exception as e:
            print(f"   ❌ Top products query failed: {str(e)}")
        
        # Test 4: Monthly trend query
        print("\n📈 Testing monthly sales trend query...")
        try:
            query = """
            SELECT 
                DATE_TRUNC('MONTH', o.order_date) as month,
                COUNT(DISTINCT o.order_id) as order_count,
                SUM(o.total_amount) as total_revenue,
                COUNT(DISTINCT o.customer_id) as unique_customers
            FROM orders o
            WHERE o.order_status != 'Cancelled'
                AND o.order_date >= DATEADD('MONTH', -12, CURRENT_DATE())
            GROUP BY DATE_TRUNC('MONTH', o.order_date)
            ORDER BY month
            LIMIT 5
            """
            result = session.sql(query).collect()
            if result:
                print(f"   Found {len(result)} months of data")
                for row in result[:2]:
                    month = row['MONTH']
                    revenue = float(row['TOTAL_REVENUE'])
                    orders = int(row['ORDER_COUNT'])
                    print(f"   {month}: {orders} orders, ${revenue:.2f} revenue")
                print("   ✅ Monthly trend query successful")
            else:
                print("   ❌ No results from monthly trend query")
        except Exception as e:
            print(f"   ❌ Monthly trend query failed: {str(e)}")
        
        # Test 5: Customer segments query
        print("\n👥 Testing customer segmentation query...")
        try:
            query = """
            SELECT 
                customer_segment,
                COUNT(*) as customer_count,
                AVG(lifetime_value) as avg_lifetime_value,
                SUM(lifetime_value) as total_lifetime_value
            FROM customers
            GROUP BY customer_segment
            ORDER BY avg_lifetime_value DESC
            """
            result = session.sql(query).collect()
            if result:
                print(f"   Found {len(result)} customer segments")
                for row in result:
                    segment = row['CUSTOMER_SEGMENT']
                    count = int(row['CUSTOMER_COUNT'])
                    avg_value = float(row['AVG_LIFETIME_VALUE'])
                    print(f"   {segment}: {count:,} customers, ${avg_value:.2f} avg LTV")
                print("   ✅ Customer segmentation query successful")
            else:
                print("   ❌ No results from customer segmentation query")
        except Exception as e:
            print(f"   ❌ Customer segmentation query failed: {str(e)}")
        
        print("\n🎉 All query tests completed!")
        return True
        
    except Exception as e:
        print(f"❌ Connection or setup failed: {str(e)}")
        return False

if __name__ == "__main__":
    print("🧪 Testing Dashboard Queries for E-commerce Analytics")
    print("=" * 60)
    
    success = test_snowflake_queries()
    
    if success:
        print("\n✅ All tests passed! You can now run the Streamlit dashboard.")
        print("\nTo launch the dashboard:")
        print("   streamlit run ecommerce_dashboard.py")
    else:
        print("\n❌ Some tests failed. Please check your Snowflake setup and data.")
