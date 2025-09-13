# 📊 E-commerce Analytics Dashboard

> **A comprehensive, production-ready e-commerce analytics solution built with Streamlit and Snowflake**

## 🎯 Project Overview

This project demonstrates a complete end-to-end e-commerce analytics solution featuring:
- **1M+ synthetic records** across customers, products, orders, and order items
- **Dual deployment modes**: Local development + Streamlit in Snowflake (SiS) 
- **Real-time analytics** with interactive visualizations
- **Production-ready code** with comprehensive documentation and error handling

## 🏗️ Architecture & Components

### 📁 File Structure
```
📦 E-commerce Analytics Dashboard
├── 🐍 streamlit_app.py              # SiS-optimized dashboard (production)
├── 🐍 ecommerce_dashboard.py        # Local/hybrid dashboard (development)
├── 📊 ecommerce_synthetic_data.sql  # 1M+ row dataset generator
├── 🚀 launch_dashboard.py           # Connection tester + launcher utility
├── 🧪 test_queries.py               # Query validation and testing suite
├── 🛠️ deploy_streamlit_sis.sql     # SiS deployment script
├── 📝 requirements.txt              # Python dependencies
└── 📖 README_Dashboard.md           # This comprehensive guide
```

### 🔧 Component Details

| Component | Purpose | Key Features |
|-----------|---------|-------------|
| **streamlit_app.py** | Production SiS dashboard | Native Snowflake session, optimized performance |
| **ecommerce_dashboard.py** | Development/hybrid dashboard | SnowCLI fallback, local testing support |
| **ecommerce_synthetic_data.sql** | Dataset generator | 1M+ realistic records, proper relationships |
| **launch_dashboard.py** | Development utility | Connection testing, error handling |
| **test_queries.py** | Quality assurance | Query validation, performance timing |
| **deploy_streamlit_sis.sql** | Deployment automation | One-click SiS deployment |

## 🚀 Quick Start

### Prerequisites
- Snowflake account with access to CURSOR_DB database
- Python 3.8+ environment
- Snowflake authentication configured

### Installation

1. **Install Dependencies**
   ```bash
   pip install -r requirements.txt
   ```

2. **Launch Dashboard**
   ```bash
   streamlit run ecommerce_dashboard.py
   ```

   Or use the launcher script:
   ```bash
   python launch_dashboard.py
   ```

3. **Open Browser**
   - Dashboard will open at `http://localhost:8501`
   - If not, click the provided link in terminal

## 📈 Dashboard Features

### Key Visualizations
- **📊 Business Metrics**: Total customers, orders, revenue, and average order value
- **🏆 Top Products**: Best-selling products by revenue with category breakdown
- **👥 Customer Segmentation**: Customer distribution across VIP, Premium, Regular, and Basic segments
- **📈 Sales Trends**: Monthly revenue and order count trends over the last 12 months

### Technical Features
- **⚡ Performance**: Cached queries with 5-minute TTL using `@st.cache_data`
- **🔒 Security**: Proper Snowflake authentication using `get_active_session()`
- **🎨 Clean UI**: Responsive layout with Plotly visualizations
- **🔄 Refresh**: Manual data refresh capability
- **⚠️ Error Handling**: Graceful error handling and user feedback

## 🏗️ Architecture

### Data Source
- **Database**: CURSOR_DB
- **Schema**: e-commerce-retail
- **Warehouse**: COMPUTE_WH

### Tables Used
- `customers` (50,000 rows) - Customer demographics and segments
- `products` (10,000 rows) - Product catalog with categories
- `orders` (200,000 rows) - Order history and status
- `order_items` (740,000 rows) - Individual order line items

### Query Performance
- All queries optimized with appropriate filters
- Caching implemented to reduce Snowflake credits usage
- Indexes on key columns for fast joins

## 🧪 Testing

### Quick Test
```bash
python test_queries.py
```

This will:
- Test Snowflake connection
- Verify all tables exist
- Run sample queries
- Display basic statistics

### Manual Verification
```sql
-- Check data availability
SELECT 'customers' as table_name, COUNT(*) as rows FROM customers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL  
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items;
```

## 📱 Usage Tips

1. **First Load**: Initial load may take 10-15 seconds while data caches
2. **Refresh Data**: Use sidebar refresh button to update cache
3. **Performance**: Dashboard is optimized for datasets up to 1M rows
4. **Mobile**: Responsive design works on tablets and mobile devices

## 🔧 Configuration

### Snowflake Settings
The dashboard automatically configures:
```python
session.sql("USE DATABASE CURSOR_DB").collect()
session.sql('USE SCHEMA "e-commerce-retail"').collect() 
session.sql("USE WAREHOUSE COMPUTE_WH").collect()
```

### Cache Settings
```python
@st.cache_data(ttl=300)  # 5-minute cache
```

## 🐛 Troubleshooting

### Common Issues

**"Failed to connect to Snowflake"**
- Ensure you're running in a Snowflake environment
- Check authentication credentials
- Verify database/schema access

**"No data available"**
- Confirm synthetic data was generated
- Run test_queries.py to verify
- Check table names and schema

**Slow Performance**
- Reduce date ranges in queries
- Check warehouse size (recommend SMALL or MEDIUM)
- Clear cache and restart if needed

### Performance Optimization
```sql
-- Check warehouse status
SHOW WAREHOUSES;

-- Optimize warehouse size
ALTER WAREHOUSE COMPUTE_WH SET WAREHOUSE_SIZE = 'SMALL';
```

## 📊 Sample Output

### Key Metrics
- **Total Customers**: ~49K unique customers  
- **Total Orders**: ~198K orders (excluding cancelled)
- **Total Revenue**: ~$52M in sales
- **Average Order Value**: ~$263 per order

### Top Product Categories
- Electronics: High-value items
- Clothing: High volume  
- Home & Garden: Steady sales
- Books: Lower value, consistent

## 🛠️ Customization

### Adding New Visualizations
1. Add query function with `@st.cache_data`
2. Create Plotly chart
3. Add to main dashboard layout

### Modifying Queries
- Edit functions in dashboard file
- Test with test_queries.py
- Clear cache after changes

## 📄 Files Structure

```
├── ecommerce_dashboard.py      # Main Streamlit app
├── requirements.txt            # Python dependencies
├── test_queries.py            # Query testing script
├── launch_dashboard.py        # Dashboard launcher
└── README_Dashboard.md        # This documentation
```

## 🎯 Next Steps

### Possible Enhancements
- [ ] Date range filters
- [ ] Geographic analysis
- [ ] Cohort analysis
- [ ] Real-time alerts
- [ ] Export functionality

### Advanced Features
- [ ] Drill-down capabilities
- [ ] Custom KPI builders
- [ ] Automated reports
- [ ] Integration with other tools

---

**🚀 Happy Analyzing!** 

For questions or issues, check the troubleshooting section or review the query test results.
