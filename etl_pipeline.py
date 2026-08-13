import pandas as pd

# Load the raw data
file_path = 'DataCoSupplyChainDataset.csv'
df = pd.read_csv(file_path, encoding='latin-1')


# --- DIMENSION: CUSTOMER ---
customer_cols = [
    'Customer Id', 'Customer Fname', 'Customer Lname', 'Customer Segment', 
    'Customer City', 'Customer State', 'Customer Country', 'Customer Zipcode'
]

# Extract columns, drop duplicate customer IDs to create a unique dimension table
dim_customer = df[customer_cols].drop_duplicates(subset=['Customer Id']).copy()

# --- DIMENSION: PRODUCT ---
product_cols = [
    'Product Card Id', 'Product Name', 'Product Price', 
    'Category Name', 'Department Name'
]

# Extract columns, drop duplicate product IDs
dim_product = df[product_cols].drop_duplicates(subset=['Product Card Id']).copy()


# --- PROFILING ---
print("--- Dim_Customer Missing Data ---")
print(dim_customer.isnull().sum())
print("\n--- Dim_Product Missing Data ---")
print(dim_product.isnull().sum())
# --- CLEANING DIMENSIONS ---
# Impute missing values to maintain referential integrity
dim_customer['Customer Lname'] = dim_customer['Customer Lname'].fillna('Unknown')
dim_customer['Customer Zipcode'] = dim_customer['Customer Zipcode'].fillna('Unknown')

# --- EXPORT DIMENSIONS ---
# Save the cleaned dimensions to your project folder
dim_customer.to_csv('dim_customer.csv', index=False)
dim_product.to_csv('dim_product.csv', index=False)

print("Dim_Customer and Dim_Product cleaned and exported successfully.")
# --- DIMENSION: DATE ---
# 1. Convert raw strings to datetime objects
df['order date (DateOrders)'] = pd.to_datetime(df['order date (DateOrders)'])
df['shipping date (DateOrders)'] = pd.to_datetime(df['shipping date (DateOrders)'])

# 2. Create Dim_Date at the day grain (stripping out the time)
dim_date = pd.DataFrame({'Date': df['order date (DateOrders)'].dt.date.unique()})
dim_date['Date'] = pd.to_datetime(dim_date['Date']) # Temporarily convert to extract parts

# 3. Extract date attributes
dim_date['Year'] = dim_date['Date'].dt.year
dim_date['Quarter'] = dim_date['Date'].dt.quarter
dim_date['Month'] = dim_date['Date'].dt.month
dim_date['Day'] = dim_date['Date'].dt.day
dim_date['DayOfWeek'] = dim_date['Date'].dt.dayofweek

# 4. Convert back to standard date format for clean export
dim_date['Date'] = dim_date['Date'].dt.date


# --- FACT: FULFILLMENT ---
fact_cols = [
    'Order Id', 'Order Item Id', 'Customer Id', 'Product Card Id', 
    'order date (DateOrders)', 'shipping date (DateOrders)', 'Type', 
    'Shipping Mode', 'Delivery Status', 'Late_delivery_risk', 
    'Days for shipping (real)', 'Days for shipment (scheduled)', 
    'Sales', 'Order Profit Per Order', 'Order Region', 'Order Country'
]
fact_fulfillment = df[fact_cols].copy()

# Strip time from fact table dates so they perfectly match the Dim_Date 'Date' column
fact_fulfillment['order date (DateOrders)'] = fact_fulfillment['order date (DateOrders)'].dt.date
fact_fulfillment['shipping date (DateOrders)'] = fact_fulfillment['shipping date (DateOrders)'].dt.date


# --- PROFILING ---
print("--- Fact_Fulfillment Missing Data ---")
print(fact_fulfillment.isnull().sum())
# --- EXPORT REMAINING TABLES ---
dim_date.to_csv('dim_date.csv', index=False)
fact_fulfillment.to_csv('fact_fulfillment.csv', index=False)

print("Phase 1 Complete: All tables exported successfully.")