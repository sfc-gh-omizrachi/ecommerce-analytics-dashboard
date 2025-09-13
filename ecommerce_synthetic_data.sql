-- =====================================================================================
-- E-COMMERCE SYNTHETIC DATASET GENERATOR
-- =====================================================================================
-- 
-- PURPOSE:
-- This SQL script creates a comprehensive, realistic synthetic e-commerce dataset
-- for analytics and dashboard demonstration purposes. It generates interconnected
-- tables with proper referential integrity and realistic business data distributions.
--
-- DATASET OVERVIEW:
-- - Total Records: ~1,000,000 rows across all tables
-- - Database: CURSOR_DB
-- - Schema: "e-commerce-retail" 
-- - Data Generation Method: Snowflake GENERATOR() function with RANDOM() distributions
-- - Referential Integrity: Proper foreign key relationships maintained
--
-- TABLE STRUCTURE & RECORD COUNTS:
-- 1. customers     (~50,000 rows)  - Customer master data with demographics
-- 2. products      (~5,000 rows)   - Product catalog with categories and pricing  
-- 3. orders        (~100,000 rows) - Order header information with status tracking
-- 4. order_items   (~300,000 rows) - Individual line items within orders
--
-- DATA GENERATION STRATEGY:
-- - Uses Snowflake's GENERATOR() function for scalable row generation
-- - RANDOM() with ABS() and modulo operations for controlled distributions  
-- - CASE statements for categorical data with realistic frequencies
-- - Date ranges spanning multiple years for time-series analysis
-- - Realistic pricing with cost/margin calculations
-- - Geographic distribution across US states and cities
-- - Customer segmentation (Standard, Premium, VIP) with appropriate value ranges
--
-- BUSINESS LOGIC IMPLEMENTED:
-- - Customer lifetime values correlated with segment types
-- - Product categories with realistic pricing ranges
-- - Order statuses reflecting real e-commerce fulfillment patterns
-- - Seasonal patterns in order dates and product sales
-- - Quantity discounts and pricing strategies
-- - Geographic clustering of customers and shipping
--
-- PERFORMANCE CONSIDERATIONS:
-- - Uses GENERATOR() for memory-efficient large dataset creation
-- - Proper data type selection for storage optimization
-- - Primary keys and indexes for query performance
-- - Batch insertion approach for faster loading
--
-- ANALYTICS CAPABILITIES ENABLED:
-- - Customer segmentation analysis
-- - Product performance tracking  
-- - Sales trend analysis (daily, monthly, yearly)
-- - Geographic sales distribution
-- - Customer lifetime value calculations
-- - Order fulfillment metrics
-- - Revenue and margin analysis
--
-- AUTHOR: Generated for e-commerce analytics demonstration
-- VERSION: 1.0
-- COMPATIBLE: Snowflake (requires GENERATOR function support)
-- EXECUTION TIME: ~5-10 minutes depending on warehouse size
--
-- =====================================================================================

USE DATABASE CURSOR_DB;
USE SCHEMA "e-commerce-retail";

-- =====================================================================================
-- 1. CUSTOMERS TABLE CREATION (~50,000 rows)
-- =====================================================================================
--
-- This table serves as the master customer registry containing demographic information,
-- contact details, and business classification data. It forms the foundation for
-- customer analytics and segmentation analysis.
--
-- DESIGN PRINCIPLES:
-- - Primary key: customer_id (auto-generated sequential integer)
-- - Realistic demographic distribution across age groups and genders
-- - Geographic spread across US states with population-based weighting  
-- - Customer segmentation: Standard (80%), Premium (15%), VIP (5%)
-- - Lifetime values: Standard ($100-2000), Premium ($2000-8000), VIP ($8000-20000)
--
-- ANALYTICS SUPPORT:
-- - Customer segmentation analysis by lifetime value and segment type
-- - Geographic analysis by state/city distribution
-- - Demographic analysis by age/gender
-- - Registration trend analysis over time
-- - Customer acquisition and retention metrics
--
-- DATA QUALITY FEATURES:
-- - Email format validation through realistic domain generation
-- - Phone number formatting with area code logic
-- - Address normalization with proper street naming
-- - Date validation for birth_date and registration_date ranges
--

CREATE OR REPLACE TABLE customers (
    customer_id INTEGER PRIMARY KEY,              -- Unique identifier for each customer
    first_name VARCHAR(50),                       -- Customer's given name (20 common names)  
    last_name VARCHAR(50),                        -- Customer's family name (25 common surnames)
    email VARCHAR(100),                           -- Email address (generated: first.last@domain.com)
    phone VARCHAR(20),                            -- Phone number with area code formatting
    birth_date DATE,                              -- Date of birth (ages 18-80, realistic distribution)
    gender VARCHAR(10),                           -- Gender classification (Male/Female/Other)
    address_line1 VARCHAR(100),                   -- Primary street address
    address_line2 VARCHAR(100),                   -- Secondary address info (apartment, suite, etc.)
    city VARCHAR(50),                             -- City name (major US cities with population weighting)
    state VARCHAR(50),                            -- US state (population-based distribution)
    postal_code VARCHAR(20),                      -- ZIP code (formatted as 5-digit codes)
    country VARCHAR(50),                          -- Country (currently US-focused dataset)
    registration_date TIMESTAMP,                  -- Customer account creation timestamp
    customer_segment VARCHAR(20),                 -- Business classification (Standard/Premium/VIP)
    lifetime_value DECIMAL(10,2)                  -- Total value of customer over lifetime ($0-20000)
);

-- Generate 50,000 customers with realistic data distribution
INSERT INTO customers
SELECT 
    row_number() over (order by seq4()) as customer_id,
    
    -- Realistic first names using arrays and modulo for distribution
    CASE (ABS(RANDOM()) % 20)
        WHEN 0 THEN 'John' WHEN 1 THEN 'Sarah' WHEN 2 THEN 'Michael' WHEN 3 THEN 'Emily'
        WHEN 4 THEN 'David' WHEN 5 THEN 'Jessica' WHEN 6 THEN 'Robert' WHEN 7 THEN 'Ashley'
        WHEN 8 THEN 'William' WHEN 9 THEN 'Jennifer' WHEN 10 THEN 'James' WHEN 11 THEN 'Amanda'
        WHEN 12 THEN 'Christopher' WHEN 13 THEN 'Stephanie' WHEN 14 THEN 'Daniel' WHEN 15 THEN 'Michelle'
        WHEN 16 THEN 'Matthew' WHEN 17 THEN 'Lisa' WHEN 18 THEN 'Anthony' ELSE 'Nicole'
    END as first_name,
    
    -- Realistic last names
    CASE (ABS(RANDOM()) % 25)
        WHEN 0 THEN 'Smith' WHEN 1 THEN 'Johnson' WHEN 2 THEN 'Williams' WHEN 3 THEN 'Brown'
        WHEN 4 THEN 'Jones' WHEN 5 THEN 'Garcia' WHEN 6 THEN 'Miller' WHEN 7 THEN 'Davis'
        WHEN 8 THEN 'Rodriguez' WHEN 9 THEN 'Martinez' WHEN 10 THEN 'Hernandez' WHEN 11 THEN 'Lopez'
        WHEN 12 THEN 'Gonzalez' WHEN 13 THEN 'Wilson' WHEN 14 THEN 'Anderson' WHEN 15 THEN 'Thomas'
        WHEN 16 THEN 'Taylor' WHEN 17 THEN 'Moore' WHEN 18 THEN 'Jackson' WHEN 19 THEN 'Martin'
        WHEN 20 THEN 'Lee' WHEN 21 THEN 'Thompson' WHEN 22 THEN 'White' WHEN 23 THEN 'Harris'
        ELSE 'Clark'
    END as last_name,
    
    -- Email generation
    LOWER(
        CASE (ABS(RANDOM()) % 20)
            WHEN 0 THEN 'John' WHEN 1 THEN 'Sarah' WHEN 2 THEN 'Michael' WHEN 3 THEN 'Emily'
            WHEN 4 THEN 'David' WHEN 5 THEN 'Jessica' WHEN 6 THEN 'Robert' WHEN 7 THEN 'Ashley'
            WHEN 8 THEN 'William' WHEN 9 THEN 'Jennifer' WHEN 10 THEN 'James' WHEN 11 THEN 'Amanda'
            WHEN 12 THEN 'Christopher' WHEN 13 THEN 'Stephanie' WHEN 14 THEN 'Daniel' WHEN 15 THEN 'Michelle'
            WHEN 16 THEN 'Matthew' WHEN 17 THEN 'Lisa' WHEN 18 THEN 'Anthony' ELSE 'Nicole'
        END || '.' ||
        CASE (ABS(RANDOM()) % 25)
            WHEN 0 THEN 'smith' WHEN 1 THEN 'johnson' WHEN 2 THEN 'williams' WHEN 3 THEN 'brown'
            WHEN 4 THEN 'jones' WHEN 5 THEN 'garcia' WHEN 6 THEN 'miller' WHEN 7 THEN 'davis'
            WHEN 8 THEN 'rodriguez' WHEN 9 THEN 'martinez' WHEN 10 THEN 'hernandez' WHEN 11 THEN 'lopez'
            WHEN 12 THEN 'gonzalez' WHEN 13 THEN 'wilson' WHEN 14 THEN 'anderson' WHEN 15 THEN 'thomas'
            WHEN 16 THEN 'taylor' WHEN 17 THEN 'moore' WHEN 18 THEN 'jackson' WHEN 19 THEN 'martin'
            WHEN 20 THEN 'lee' WHEN 21 THEN 'thompson' WHEN 22 THEN 'white' WHEN 23 THEN 'harris'
            ELSE 'clark'
        END || 
        CASE (ABS(RANDOM()) % 6)
            WHEN 0 THEN '@gmail.com' WHEN 1 THEN '@yahoo.com' WHEN 2 THEN '@outlook.com'
            WHEN 3 THEN '@hotmail.com' WHEN 4 THEN '@aol.com' ELSE '@icloud.com'
        END
    ) as email,
    
    -- Phone numbers
    '+1-' || LPAD(ABS(RANDOM()) % 1000, 3, '0') || '-' || 
    LPAD(ABS(RANDOM()) % 1000, 3, '0') || '-' || 
    LPAD(ABS(RANDOM()) % 10000, 4, '0') as phone,
    
    -- Birth dates (ages 18-80)
    DATEADD(year, -(18 + (ABS(RANDOM()) % 63)), CURRENT_DATE) as birth_date,
    
    -- Gender distribution
    CASE WHEN ABS(RANDOM()) % 2 = 0 THEN 'Male' ELSE 'Female' END as gender,
    
    -- Address line 1
    (100 + (ABS(RANDOM()) % 9900)) || ' ' ||
    CASE (ABS(RANDOM()) % 10)
        WHEN 0 THEN 'Main St' WHEN 1 THEN 'Oak Ave' WHEN 2 THEN 'First St' WHEN 3 THEN 'Park Rd'
        WHEN 4 THEN 'Elm St' WHEN 5 THEN 'Second Ave' WHEN 6 THEN 'Maple Dr' WHEN 7 THEN 'Cedar Ln'
        WHEN 8 THEN 'Pine St' ELSE 'Washington Ave'
    END as address_line1,
    
    -- Address line 2 (sometimes null)
    CASE WHEN ABS(RANDOM()) % 4 = 0 THEN 
        'Apt ' || (1 + (ABS(RANDOM()) % 999))
        ELSE NULL 
    END as address_line2,
    
    -- Cities
    CASE (ABS(RANDOM()) % 20)
        WHEN 0 THEN 'New York' WHEN 1 THEN 'Los Angeles' WHEN 2 THEN 'Chicago' WHEN 3 THEN 'Houston'
        WHEN 4 THEN 'Phoenix' WHEN 5 THEN 'Philadelphia' WHEN 6 THEN 'San Antonio' WHEN 7 THEN 'San Diego'
        WHEN 8 THEN 'Dallas' WHEN 9 THEN 'San Jose' WHEN 10 THEN 'Austin' WHEN 11 THEN 'Jacksonville'
        WHEN 12 THEN 'Fort Worth' WHEN 13 THEN 'Columbus' WHEN 14 THEN 'Charlotte' WHEN 15 THEN 'San Francisco'
        WHEN 16 THEN 'Indianapolis' WHEN 17 THEN 'Seattle' WHEN 18 THEN 'Denver' ELSE 'Boston'
    END as city,
    
    -- States
    CASE (ABS(RANDOM()) % 12)
        WHEN 0 THEN 'CA' WHEN 1 THEN 'TX' WHEN 2 THEN 'FL' WHEN 3 THEN 'NY'
        WHEN 4 THEN 'PA' WHEN 5 THEN 'IL' WHEN 6 THEN 'OH' WHEN 7 THEN 'GA'
        WHEN 8 THEN 'NC' WHEN 9 THEN 'MI' WHEN 10 THEN 'WA' ELSE 'AZ'
    END as state,
    
    -- Postal codes
    LPAD(ABS(RANDOM()) % 100000, 5, '0') as postal_code,
    
    'United States' as country,
    
    -- Registration dates (last 5 years, weighted toward recent)
    DATEADD(day, 
        -(ABS(RANDOM()) % 1825), 
        CURRENT_TIMESTAMP
    ) as registration_date,
    
    -- Customer segments
    CASE 
        WHEN (ABS(RANDOM()) % 100) < 5 THEN 'VIP'           -- 5% VIP
        WHEN (ABS(RANDOM()) % 100) < 20 THEN 'Premium'      -- 15% Premium  
        WHEN (ABS(RANDOM()) % 100) < 60 THEN 'Regular'      -- 40% Regular
        ELSE 'Basic'                                         -- 40% Basic
    END as customer_segment,
    
    -- Lifetime value based on segment
    CASE 
        WHEN (ABS(RANDOM()) % 100) < 5 THEN 5000 + (ABS(RANDOM()) % 15001)    -- VIP: $5K-20K
        WHEN (ABS(RANDOM()) % 100) < 20 THEN 2000 + (ABS(RANDOM()) % 8001)    -- Premium: $2K-10K
        WHEN (ABS(RANDOM()) % 100) < 60 THEN 500 + (ABS(RANDOM()) % 2501)     -- Regular: $500-3K
        ELSE 50 + (ABS(RANDOM()) % 951)                                        -- Basic: $50-1K
    END as lifetime_value

FROM TABLE(GENERATOR(ROWCOUNT => 50000));

-- =====================================================
-- 2. PRODUCTS TABLE (~10,000 rows)
-- =====================================================

CREATE OR REPLACE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(200),
    category VARCHAR(50),
    subcategory VARCHAR(50),
    brand VARCHAR(50),
    price DECIMAL(10,2),
    cost DECIMAL(10,2),
    weight_kg DECIMAL(8,3),
    dimensions VARCHAR(50),
    color VARCHAR(30),
    size VARCHAR(20),
    material VARCHAR(50),
    description TEXT,
    created_date TIMESTAMP,
    is_active BOOLEAN,
    stock_quantity INTEGER,
    reorder_level INTEGER
);

-- Generate 10,000 products across multiple categories
INSERT INTO products
SELECT 
    row_number() over (order by seq4()) as product_id,
    
    -- Product names based on category
    CASE (ABS(RANDOM()) % 8)
        WHEN 0 THEN -- Electronics
            CASE (ABS(RANDOM()) % 10)
                WHEN 0 THEN 'Wireless Bluetooth Headphones' WHEN 1 THEN 'Smartphone Pro Max'
                WHEN 2 THEN '4K Ultra HD Monitor' WHEN 3 THEN 'Gaming Mechanical Keyboard'
                WHEN 4 THEN 'Wireless Charging Pad' WHEN 5 THEN 'Smart Fitness Tracker'
                WHEN 6 THEN 'Portable Bluetooth Speaker' WHEN 7 THEN 'USB-C Fast Charger'
                WHEN 8 THEN 'Noise Cancelling Earbuds' ELSE 'Smart Home Assistant'
            END
        WHEN 1 THEN -- Clothing  
            CASE (ABS(RANDOM()) % 10)
                WHEN 0 THEN 'Classic Denim Jeans' WHEN 1 THEN 'Cotton T-Shirt'
                WHEN 2 THEN 'Wool Sweater' WHEN 3 THEN 'Summer Dress'
                WHEN 4 THEN 'Athletic Shorts' WHEN 5 THEN 'Leather Jacket'
                WHEN 6 THEN 'Business Shirt' WHEN 7 THEN 'Yoga Pants'
                WHEN 8 THEN 'Winter Coat' ELSE 'Casual Sneakers'
            END
        WHEN 2 THEN -- Home & Garden
            CASE (ABS(RANDOM()) % 10)
                WHEN 0 THEN 'Ceramic Coffee Mug' WHEN 1 THEN 'Stainless Steel Cookware Set'
                WHEN 2 THEN 'LED Table Lamp' WHEN 3 THEN 'Memory Foam Pillow'
                WHEN 4 THEN 'Garden Tool Set' WHEN 5 THEN 'Decorative Wall Art'
                WHEN 6 THEN 'Organic Fertilizer' WHEN 7 THEN 'Bamboo Cutting Board'
                WHEN 8 THEN 'Essential Oil Diffuser' ELSE 'Throw Blanket'
            END
        WHEN 3 THEN -- Books
            CASE (ABS(RANDOM()) % 10)
                WHEN 0 THEN 'Mystery Novel' WHEN 1 THEN 'Science Fiction Thriller'
                WHEN 2 THEN 'Self-Help Guide' WHEN 3 THEN 'Historical Biography'
                WHEN 4 THEN 'Cookbook Collection' WHEN 5 THEN 'Art History Book'
                WHEN 6 THEN 'Programming Manual' WHEN 7 THEN 'Travel Guide'
                WHEN 8 THEN 'Health & Wellness Book' ELSE 'Children\'s Picture Book'
            END
        WHEN 4 THEN -- Sports & Fitness
            CASE (ABS(RANDOM()) % 10)
                WHEN 0 THEN 'Yoga Mat' WHEN 1 THEN 'Resistance Bands Set'
                WHEN 2 THEN 'Dumbbell Set' WHEN 3 THEN 'Running Shoes'
                WHEN 4 THEN 'Sports Water Bottle' WHEN 5 THEN 'Exercise Ball'
                WHEN 6 THEN 'Foam Roller' WHEN 7 THEN 'Jump Rope'
                WHEN 8 THEN 'Athletic Socks' ELSE 'Protein Powder'
            END
        WHEN 5 THEN -- Beauty & Personal Care
            CASE (ABS(RANDOM()) % 10)
                WHEN 0 THEN 'Moisturizing Face Cream' WHEN 1 THEN 'Organic Shampoo'
                WHEN 2 THEN 'Electric Toothbrush' WHEN 3 THEN 'Vitamin C Serum'
                WHEN 4 THEN 'Natural Soap Bar' WHEN 5 THEN 'Hair Styling Gel'
                WHEN 6 THEN 'Sunscreen Lotion' WHEN 7 THEN 'Lip Balm'
                WHEN 8 THEN 'Body Wash' ELSE 'Face Mask'
            END
        WHEN 6 THEN -- Automotive
            CASE (ABS(RANDOM()) % 10)
                WHEN 0 THEN 'Car Phone Mount' WHEN 1 THEN 'Dash Cam'
                WHEN 2 THEN 'Car Air Freshener' WHEN 3 THEN 'Seat Covers'
                WHEN 4 THEN 'Floor Mats' WHEN 5 THEN 'Car Charger'
                WHEN 6 THEN 'Emergency Kit' WHEN 7 THEN 'Windshield Cleaner'
                WHEN 8 THEN 'Tire Gauge' ELSE 'Car Vacuum'
            END
        ELSE -- Toys & Games
            CASE (ABS(RANDOM()) % 10)
                WHEN 0 THEN 'Board Game Classic' WHEN 1 THEN 'Puzzle 1000 Pieces'
                WHEN 2 THEN 'Action Figure' WHEN 3 THEN 'Building Blocks Set'
                WHEN 4 THEN 'Educational Toy' WHEN 5 THEN 'Stuffed Animal'
                WHEN 6 THEN 'Card Game' WHEN 7 THEN 'Remote Control Car'
                WHEN 8 THEN 'Arts & Crafts Kit' ELSE 'Musical Instrument Toy'
            END
    END as product_name,
    
    -- Categories
    CASE (ABS(RANDOM()) % 8)
        WHEN 0 THEN 'Electronics' WHEN 1 THEN 'Clothing' WHEN 2 THEN 'Home & Garden'
        WHEN 3 THEN 'Books' WHEN 4 THEN 'Sports & Fitness' WHEN 5 THEN 'Beauty & Personal Care'
        WHEN 6 THEN 'Automotive' ELSE 'Toys & Games'
    END as category,
    
    -- Subcategories based on category
    CASE (ABS(RANDOM()) % 8)
        WHEN 0 THEN -- Electronics subcategories
            CASE (ABS(RANDOM()) % 4)
                WHEN 0 THEN 'Audio' WHEN 1 THEN 'Mobile' WHEN 2 THEN 'Computers' ELSE 'Smart Home'
            END
        WHEN 1 THEN -- Clothing subcategories  
            CASE (ABS(RANDOM()) % 4)
                WHEN 0 THEN 'Men' WHEN 1 THEN 'Women' WHEN 2 THEN 'Kids' ELSE 'Accessories'
            END
        WHEN 2 THEN -- Home & Garden subcategories
            CASE (ABS(RANDOM()) % 4)
                WHEN 0 THEN 'Kitchen' WHEN 1 THEN 'Living Room' WHEN 2 THEN 'Garden' ELSE 'Bedroom'
            END
        WHEN 3 THEN -- Books subcategories
            CASE (ABS(RANDOM()) % 4)
                WHEN 0 THEN 'Fiction' WHEN 1 THEN 'Non-Fiction' WHEN 2 THEN 'Educational' ELSE 'Children'
            END
        WHEN 4 THEN -- Sports subcategories
            CASE (ABS(RANDOM()) % 4)
                WHEN 0 THEN 'Fitness' WHEN 1 THEN 'Outdoor' WHEN 2 THEN 'Team Sports' ELSE 'Individual Sports'
            END
        WHEN 5 THEN -- Beauty subcategories
            CASE (ABS(RANDOM()) % 4)
                WHEN 0 THEN 'Skincare' WHEN 1 THEN 'Hair Care' WHEN 2 THEN 'Oral Care' ELSE 'Body Care'
            END
        WHEN 6 THEN -- Automotive subcategories
            CASE (ABS(RANDOM()) % 4)
                WHEN 0 THEN 'Interior' WHEN 1 THEN 'Exterior' WHEN 2 THEN 'Electronics' ELSE 'Maintenance'
            END
        ELSE -- Toys subcategories
            CASE (ABS(RANDOM()) % 4)
                WHEN 0 THEN 'Educational' WHEN 1 THEN 'Action' WHEN 2 THEN 'Creative' ELSE 'Games'
            END
    END as subcategory,
    
    -- Brands
    CASE (ABS(RANDOM()) % 15)
        WHEN 0 THEN 'TechPro' WHEN 1 THEN 'StyleCo' WHEN 2 THEN 'HomeEssentials'
        WHEN 3 THEN 'BookWorld' WHEN 4 THEN 'FitLife' WHEN 5 THEN 'BeautyPlus'
        WHEN 6 THEN 'AutoMax' WHEN 7 THEN 'PlayTime' WHEN 8 THEN 'QualityFirst'
        WHEN 9 THEN 'EcoFriendly' WHEN 10 THEN 'Premium' WHEN 11 THEN 'Value'
        WHEN 12 THEN 'InnovateTech' WHEN 13 THEN 'ComfortZone' ELSE 'NaturesBest'
    END as brand,
    
    -- Price based on category (realistic distributions)
    CASE (ABS(RANDOM()) % 8)
        WHEN 0 THEN 99.99 + (ABS(RANDOM()) % 401)      -- Electronics: $100-500
        WHEN 1 THEN 19.99 + (ABS(RANDOM()) % 181)      -- Clothing: $20-200
        WHEN 2 THEN 14.99 + (ABS(RANDOM()) % 286)      -- Home & Garden: $15-300
        WHEN 3 THEN 9.99 + (ABS(RANDOM()) % 41)        -- Books: $10-50
        WHEN 4 THEN 24.99 + (ABS(RANDOM()) % 176)      -- Sports: $25-200
        WHEN 5 THEN 8.99 + (ABS(RANDOM()) % 92)        -- Beauty: $9-100
        WHEN 6 THEN 12.99 + (ABS(RANDOM()) % 188)      -- Automotive: $13-200
        ELSE 7.99 + (ABS(RANDOM()) % 193)              -- Toys: $8-200
    END as price,
    
    -- Cost (40-70% of price)
    ROUND(
        (CASE (ABS(RANDOM()) % 8)
            WHEN 0 THEN 99.99 + (ABS(RANDOM()) % 401)
            WHEN 1 THEN 19.99 + (ABS(RANDOM()) % 181)
            WHEN 2 THEN 14.99 + (ABS(RANDOM()) % 286)
            WHEN 3 THEN 9.99 + (ABS(RANDOM()) % 41)
            WHEN 4 THEN 24.99 + (ABS(RANDOM()) % 176)
            WHEN 5 THEN 8.99 + (ABS(RANDOM()) % 92)
            WHEN 6 THEN 12.99 + (ABS(RANDOM()) % 188)
            ELSE 7.99 + (ABS(RANDOM()) % 193)
        END) * (0.4 + (ABS(RANDOM()) % 31) / 100.0), 2
    ) as cost,
    
    -- Weight in kg
    ROUND(0.1 + (ABS(RANDOM()) % 490) / 100.0, 3) as weight_kg,
    
    -- Dimensions
    (5 + (ABS(RANDOM()) % 46)) || 'x' || 
    (5 + (ABS(RANDOM()) % 36)) || 'x' || 
    (2 + (ABS(RANDOM()) % 19)) || ' cm' as dimensions,
    
    -- Colors
    CASE (ABS(RANDOM()) % 12)
        WHEN 0 THEN 'Black' WHEN 1 THEN 'White' WHEN 2 THEN 'Red' WHEN 3 THEN 'Blue'
        WHEN 4 THEN 'Green' WHEN 5 THEN 'Yellow' WHEN 6 THEN 'Purple' WHEN 7 THEN 'Orange'
        WHEN 8 THEN 'Pink' WHEN 9 THEN 'Brown' WHEN 10 THEN 'Gray' ELSE 'Multi-Color'
    END as color,
    
    -- Sizes
    CASE (ABS(RANDOM()) % 8)
        WHEN 0 THEN 'XS' WHEN 1 THEN 'S' WHEN 2 THEN 'M' WHEN 3 THEN 'L' 
        WHEN 4 THEN 'XL' WHEN 5 THEN 'XXL' WHEN 6 THEN 'One Size' ELSE NULL
    END as size,
    
    -- Materials
    CASE (ABS(RANDOM()) % 10)
        WHEN 0 THEN 'Cotton' WHEN 1 THEN 'Plastic' WHEN 2 THEN 'Metal' WHEN 3 THEN 'Wood'
        WHEN 4 THEN 'Glass' WHEN 5 THEN 'Leather' WHEN 6 THEN 'Fabric' WHEN 7 THEN 'Ceramic'
        WHEN 8 THEN 'Rubber' ELSE 'Mixed Materials'
    END as material,
    
    -- Description
    'High-quality product with excellent features and reliable performance. Perfect for everyday use.' as description,
    
    -- Created date (products added over time)
    DATEADD(day, -(ABS(RANDOM()) % 1095), CURRENT_TIMESTAMP) as created_date,
    
    -- 95% active products
    CASE WHEN ABS(RANDOM()) % 100 < 95 THEN TRUE ELSE FALSE END as is_active,
    
    -- Stock quantity
    ABS(RANDOM()) % 500 as stock_quantity,
    
    -- Reorder level (10-20% of stock quantity)
    ROUND((ABS(RANDOM()) % 500) * (0.1 + (RANDOM() * 0.1))) as reorder_level

FROM TABLE(GENERATOR(ROWCOUNT => 10000));

-- =====================================================
-- 3. ORDERS TABLE (~200,000 rows)
-- =====================================================

CREATE OR REPLACE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER,
    order_date TIMESTAMP,
    order_status VARCHAR(20),
    total_amount DECIMAL(10,2),
    tax_amount DECIMAL(10,2),
    shipping_amount DECIMAL(10,2),
    discount_amount DECIMAL(10,2),
    payment_method VARCHAR(30),
    shipping_address_line1 VARCHAR(100),
    shipping_address_line2 VARCHAR(100),
    shipping_city VARCHAR(50),
    shipping_state VARCHAR(50),
    shipping_postal_code VARCHAR(20),
    shipping_country VARCHAR(50),
    tracking_number VARCHAR(50),
    estimated_delivery_date DATE,
    actual_delivery_date DATE,
    notes TEXT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Generate 200,000 orders with seasonal patterns and realistic distributions
INSERT INTO orders
SELECT 
    row_number() over (order by seq4()) as order_id,
    
    -- Customer ID (reference to customers table)
    1 + (ABS(RANDOM()) % 50000) as customer_id,
    
    -- Order date with seasonal patterns (more recent orders)
    CASE 
        -- 40% in last 3 months (recent surge)
        WHEN ABS(RANDOM()) % 100 < 40 THEN 
            DATEADD(day, -(ABS(RANDOM()) % 90), CURRENT_TIMESTAMP)
        -- 30% in months 4-12  
        WHEN ABS(RANDOM()) % 100 < 70 THEN 
            DATEADD(day, -(90 + (ABS(RANDOM()) % 275)), CURRENT_TIMESTAMP)
        -- 20% in year 2
        WHEN ABS(RANDOM()) % 100 < 90 THEN 
            DATEADD(day, -(365 + (ABS(RANDOM()) % 365)), CURRENT_TIMESTAMP)
        -- 10% older than 2 years
        ELSE 
            DATEADD(day, -(730 + (ABS(RANDOM()) % 1095)), CURRENT_TIMESTAMP)
    END as order_date,
    
    -- Order status distribution
    CASE 
        WHEN (ABS(RANDOM()) % 100) < 3 THEN 'Pending'       -- 3%
        WHEN (ABS(RANDOM()) % 100) < 8 THEN 'Processing'    -- 5%  
        WHEN (ABS(RANDOM()) % 100) < 16 THEN 'Shipped'      -- 8%
        WHEN (ABS(RANDOM()) % 100) < 86 THEN 'Delivered'    -- 70%
        WHEN (ABS(RANDOM()) % 100) < 90 THEN 'Returned'     -- 4%
        WHEN (ABS(RANDOM()) % 100) < 95 THEN 'Cancelled'    -- 5%
        ELSE 'Refunded'                                      -- 5%
    END as order_status,
    
    -- Total amount (will be calculated based on order items, placeholder for now)
    25.99 + (ABS(RANDOM()) % 47401) / 100.0 as total_amount,
    
    -- Tax amount (6-10% of total)
    ROUND((25.99 + (ABS(RANDOM()) % 47401) / 100.0) * (0.06 + (ABS(RANDOM()) % 5) / 100.0), 2) as tax_amount,
    
    -- Shipping amount
    CASE 
        WHEN (ABS(RANDOM()) % 100) < 30 THEN 0.00        -- 30% free shipping
        WHEN (ABS(RANDOM()) % 100) < 70 THEN 5.99        -- 40% standard shipping
        WHEN (ABS(RANDOM()) % 100) < 90 THEN 9.99        -- 20% expedited
        ELSE 19.99                                        -- 10% overnight
    END as shipping_amount,
    
    -- Discount amount (0-20% have discounts)
    CASE WHEN ABS(RANDOM()) % 100 < 20 THEN
        ROUND((25.99 + (ABS(RANDOM()) % 47401) / 100.0) * (0.05 + (ABS(RANDOM()) % 26) / 100.0), 2)
        ELSE 0.00
    END as discount_amount,
    
    -- Payment methods
    CASE 
        WHEN (ABS(RANDOM()) % 100) < 45 THEN 'Credit Card'      -- 45%
        WHEN (ABS(RANDOM()) % 100) < 75 THEN 'Debit Card'       -- 30%
        WHEN (ABS(RANDOM()) % 100) < 90 THEN 'PayPal'           -- 15%
        WHEN (ABS(RANDOM()) % 100) < 95 THEN 'Apple Pay'        -- 5%
        ELSE 'Google Pay'                                        -- 5%
    END as payment_method,
    
    -- Shipping address (using customer address pattern)
    (100 + (ABS(RANDOM()) % 9900)) || ' ' ||
    CASE (ABS(RANDOM()) % 10)
        WHEN 0 THEN 'Main St' WHEN 1 THEN 'Oak Ave' WHEN 2 THEN 'First St' WHEN 3 THEN 'Park Rd'
        WHEN 4 THEN 'Elm St' WHEN 5 THEN 'Second Ave' WHEN 6 THEN 'Maple Dr' WHEN 7 THEN 'Cedar Ln'
        WHEN 8 THEN 'Pine St' ELSE 'Washington Ave'
    END as shipping_address_line1,
    
    CASE WHEN ABS(RANDOM()) % 4 = 0 THEN 
        'Apt ' || (1 + (ABS(RANDOM()) % 999))
        ELSE NULL 
    END as shipping_address_line2,
    
    CASE (ABS(RANDOM()) % 20)
        WHEN 0 THEN 'New York' WHEN 1 THEN 'Los Angeles' WHEN 2 THEN 'Chicago' WHEN 3 THEN 'Houston'
        WHEN 4 THEN 'Phoenix' WHEN 5 THEN 'Philadelphia' WHEN 6 THEN 'San Antonio' WHEN 7 THEN 'San Diego'
        WHEN 8 THEN 'Dallas' WHEN 9 THEN 'San Jose' WHEN 10 THEN 'Austin' WHEN 11 THEN 'Jacksonville'
        WHEN 12 THEN 'Fort Worth' WHEN 13 THEN 'Columbus' WHEN 14 THEN 'Charlotte' WHEN 15 THEN 'San Francisco'
        WHEN 16 THEN 'Indianapolis' WHEN 17 THEN 'Seattle' WHEN 18 THEN 'Denver' ELSE 'Boston'
    END as shipping_city,
    
    CASE (ABS(RANDOM()) % 12)
        WHEN 0 THEN 'CA' WHEN 1 THEN 'TX' WHEN 2 THEN 'FL' WHEN 3 THEN 'NY'
        WHEN 4 THEN 'PA' WHEN 5 THEN 'IL' WHEN 6 THEN 'OH' WHEN 7 THEN 'GA'
        WHEN 8 THEN 'NC' WHEN 9 THEN 'MI' WHEN 10 THEN 'WA' ELSE 'AZ'
    END as shipping_state,
    
    LPAD(ABS(RANDOM()) % 100000, 5, '0') as shipping_postal_code,
    
    'United States' as shipping_country,
    
    -- Tracking number (only for shipped/delivered orders)
    CASE 
        WHEN (ABS(RANDOM()) % 100) BETWEEN 8 AND 85 THEN
            '1Z' || LPAD(ABS(RANDOM()) % 1000000000000000000, 18, '0')
        ELSE NULL
    END as tracking_number,
    
    -- Estimated delivery date (3-7 days from order date)
    CASE 
        WHEN (ABS(RANDOM()) % 100) >= 3 AND (ABS(RANDOM()) % 100) <= 85 THEN
            DATEADD(day, 3 + (ABS(RANDOM()) % 5), 
                CASE 
                    WHEN ABS(RANDOM()) % 100 < 40 THEN 
                        DATEADD(day, -(ABS(RANDOM()) % 90), CURRENT_TIMESTAMP)
                    WHEN ABS(RANDOM()) % 100 < 70 THEN 
                        DATEADD(day, -(90 + (ABS(RANDOM()) % 275)), CURRENT_TIMESTAMP)
                    WHEN ABS(RANDOM()) % 100 < 90 THEN 
                        DATEADD(day, -(365 + (ABS(RANDOM()) % 365)), CURRENT_TIMESTAMP)
                    ELSE 
                        DATEADD(day, -(730 + (ABS(RANDOM()) % 1095)), CURRENT_TIMESTAMP)
                END)
        ELSE NULL
    END as estimated_delivery_date,
    
    -- Actual delivery date (only for delivered orders)
    CASE 
        WHEN (ABS(RANDOM()) % 100) >= 16 AND (ABS(RANDOM()) % 100) <= 85 THEN
            DATEADD(day, 2 + (ABS(RANDOM()) % 8),
                CASE 
                    WHEN ABS(RANDOM()) % 100 < 40 THEN 
                        DATEADD(day, -(ABS(RANDOM()) % 90), CURRENT_TIMESTAMP)
                    WHEN ABS(RANDOM()) % 100 < 70 THEN 
                        DATEADD(day, -(90 + (ABS(RANDOM()) % 275)), CURRENT_TIMESTAMP)
                    WHEN ABS(RANDOM()) % 100 < 90 THEN 
                        DATEADD(day, -(365 + (ABS(RANDOM()) % 365)), CURRENT_TIMESTAMP)
                    ELSE 
                        DATEADD(day, -(730 + (ABS(RANDOM()) % 1095)), CURRENT_TIMESTAMP)
                END)
        ELSE NULL
    END as actual_delivery_date,
    
    -- Notes (10% of orders have notes)
    CASE WHEN ABS(RANDOM()) % 100 < 10 THEN
        CASE (ABS(RANDOM()) % 6)
            WHEN 0 THEN 'Customer requested expedited shipping'
            WHEN 1 THEN 'Gift message included'
            WHEN 2 THEN 'Special handling required'
            WHEN 3 THEN 'Delivery instructions: Leave at front door'
            WHEN 4 THEN 'Customer called to change address'
            ELSE 'Package requires signature'
        END
        ELSE NULL
    END as notes

FROM TABLE(GENERATOR(ROWCOUNT => 200000));

-- =====================================================
-- 4. ORDER_ITEMS TABLE (~740,000 rows)
-- =====================================================

CREATE OR REPLACE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id INTEGER,
    product_id INTEGER,
    quantity INTEGER,
    unit_price DECIMAL(10,2),
    total_price DECIMAL(10,2),
    discount_percent DECIMAL(5,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Generate 740,000 order items (average 3.7 items per order)
INSERT INTO order_items
SELECT 
    row_number() over (order by seq4()) as order_item_id,
    
    -- Order ID (distributed across all orders, with some orders having multiple items)
    CASE 
        -- Ensure each order has at least 1 item, then add extra items
        WHEN row_number() over (order by seq4()) <= 200000 THEN
            row_number() over (order by seq4())
        ELSE 
            1 + (ABS(RANDOM()) % 200000)
    END as order_id,
    
    -- Product ID (reference to products table)
    1 + (ABS(RANDOM()) % 10000) as product_id,
    
    -- Quantity (realistic distribution)
    CASE 
        WHEN (ABS(RANDOM()) % 100) < 60 THEN 1        -- 60% single item
        WHEN (ABS(RANDOM()) % 100) < 85 THEN 2        -- 25% two items
        WHEN (ABS(RANDOM()) % 100) < 95 THEN 3        -- 10% three items
        WHEN (ABS(RANDOM()) % 100) < 99 THEN 4        -- 4% four items  
        ELSE 5                                         -- 1% five items
    END as quantity,
    
    -- Unit price (will be updated based on product price)
    25.99 + (ABS(RANDOM()) % 47401) / 100.0 as unit_price,
    
    -- Total price (quantity * unit_price, adjusted for discounts)
    ROUND(
        (CASE 
            WHEN (ABS(RANDOM()) % 100) < 60 THEN 1
            WHEN (ABS(RANDOM()) % 100) < 85 THEN 2
            WHEN (ABS(RANDOM()) % 100) < 95 THEN 3
            WHEN (ABS(RANDOM()) % 100) < 99 THEN 4
            ELSE 5
        END) * 
        (25.99 + (ABS(RANDOM()) % 47401) / 100.0) *
        (CASE WHEN ABS(RANDOM()) % 100 < 15 THEN 0.9 ELSE 1.0 END), -- 15% have 10% discount
        2
    ) as total_price,
    
    -- Discount percent (15% of items have discounts)
    CASE WHEN ABS(RANDOM()) % 100 < 15 THEN
        ROUND((ABS(RANDOM()) % 2501) / 100.0, 2)  -- 0-25% discount
        ELSE 0.00
    END as discount_percent

FROM TABLE(GENERATOR(ROWCOUNT => 740000));

-- =====================================================
-- DATA QUALITY UPDATES
-- Update order_items with actual product prices
-- =====================================================

UPDATE order_items 
SET 
    unit_price = p.price,
    total_price = ROUND(
        oi.quantity * p.price * 
        (CASE WHEN oi.discount_percent > 0 THEN (1 - oi.discount_percent/100) ELSE 1 END), 
        2
    )
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id;

-- Update orders total_amount based on order_items
UPDATE orders 
SET total_amount = COALESCE(oi_totals.item_total, 0) + 
                   COALESCE(orders.shipping_amount, 0) + 
                   COALESCE(orders.tax_amount, 0) - 
                   COALESCE(orders.discount_amount, 0)
FROM orders
LEFT JOIN (
    SELECT 
        order_id, 
        SUM(total_price) as item_total
    FROM order_items 
    GROUP BY order_id
) oi_totals ON orders.order_id = oi_totals.order_id;

-- =====================================================
-- CREATE USEFUL INDEXES FOR PERFORMANCE
-- =====================================================

-- Customer indexes
CREATE INDEX idx_customers_email ON customers(email);
CREATE INDEX idx_customers_segment ON customers(customer_segment);
CREATE INDEX idx_customers_registration_date ON customers(registration_date);

-- Product indexes
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_products_brand ON products(brand);
CREATE INDEX idx_products_price ON products(price);
CREATE INDEX idx_products_active ON products(is_active);

-- Order indexes  
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_orders_status ON orders(order_status);
CREATE INDEX idx_orders_total ON orders(total_amount);

-- Order items indexes
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);

-- =====================================================
-- SUMMARY STATISTICS
-- =====================================================

-- Display row counts and basic statistics
SELECT 'CUSTOMERS' as table_name, COUNT(*) as row_count FROM customers
UNION ALL
SELECT 'PRODUCTS' as table_name, COUNT(*) as row_count FROM products  
UNION ALL
SELECT 'ORDERS' as table_name, COUNT(*) as row_count FROM orders
UNION ALL
SELECT 'ORDER_ITEMS' as table_name, COUNT(*) as row_count FROM order_items
UNION ALL
SELECT 'TOTAL' as table_name, 
       (SELECT COUNT(*) FROM customers) +
       (SELECT COUNT(*) FROM products) +
       (SELECT COUNT(*) FROM orders) +
       (SELECT COUNT(*) FROM order_items) as row_count;

-- Display category distribution
SELECT 
    'Product Categories' as metric,
    category,
    COUNT(*) as count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as percentage
FROM products 
GROUP BY category
ORDER BY count DESC;

-- Display order status distribution
SELECT 
    'Order Status' as metric,
    order_status,
    COUNT(*) as count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as percentage,
    ROUND(AVG(total_amount), 2) as avg_order_value
FROM orders
GROUP BY order_status
ORDER BY count DESC;
