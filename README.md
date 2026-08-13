# Supply Chain & Order Fulfillment Intelligence

## Project Overview
This project is an enterprise-grade analytics solution designed to identify multi-million-dollar systemic supply chain bottlenecks. Using a 180,000-row operational dataset, this project tracks deteriorating fulfillment, pinpoints severe late delivery rates, and exposes the negative financial impacts on high-margin product categories. 

The architecture bridges the gap between high-level executive KPIs and row-level logistical failures using a strict Star Schema and an interactive diagnostic Power BI dashboard.

## Tech Stack
* **Python (Pandas):** Initial Extraction, Transformation, and Loading (ETL).
* **MySQL Workbench 8.0 CE:** Relational database management, bulk data ingestion, and advanced SQL querying (CTEs, Window Functions).
* **Power BI & DAX:** Semantic data modeling, cross-filtering, and dynamic visual diagnostics.

## Architecture & Workflow

### 1. Data Extraction & ETL (Python)
* Ingested the raw 93MB CSV flat file, handling `utf-8` encoding failures and structural anomalies.
* Standardized messy columns (e.g., stripping floating-point decimals from Zip Codes).
* Utilized Pandas `.dt` accessors to programmatically generate a robust `dim_date` table.
* Enforced one-to-many relationships and exported four clean structural files: `dim_customer`, `dim_product`, `dim_date`, and `fact_fulfillment`.

### 2. Database Design & Bulk Loading (MySQL)
* Engineered a centralized Star Schema database (`supply_chain_db`).
* Bypassed fragile UI import wizards by writing a centralized `LOAD DATA INFILE` script to securely bulk-load 180,519 rows while preserving full referential integrity.
* Overcame strict `--secure-file-priv` restrictions and handled hidden `\r\n` line-ending formatting bugs during ingestion.

### 3. Data Modeling & Diagnostics (Power BI)
* Connected to the local MySQL instance and manually enforced `1:*` cardinality with single cross-filter direction across the model.
* Engineered a continuous time-series X-axis using DAX (`STARTOFMONTH`) to eliminate daily transaction noise.
* Built a custom `_Key Measures` table to lock in critical DAX calculations (Total Revenue, Profit Margin %, Late Delivery Rate %).

## Dashboard Deliverables

### Page 1: Executive Health
<img alt="Executive_Summary" src="https://github.com/user-attachments/assets/fc62c18b-8b5d-4f32-beb1-2ef09c189a11" />

Features a customized scatter plot utilizing conditional gradient formatting to isolate critical outliers—specifically highlighting high-margin products suffering from unacceptable >50% late delivery rates without obscuring smaller data points.

### Page 2: Logistics Drill-Down
<img alt="Logistics_drilldown" src="https://github.com/user-attachments/assets/5c99b268-5aed-4d0f-9022-b00694997b3d" />

Utilizes a Decomposition Tree injected with 'Total Revenue' tooltip context to strip out statistical noise and find genuine million-dollar liabilities. A row-level transactional table leverages Power BI's cross-filtering engine to enable immediate ERP-style order lookup.

### Page 3: Customer Impact & Trend Analysis
<img alt="Geospatial_analysis" src="https://github.com/user-attachments/assets/489bb04a-2fbe-4528-9988-80d7b2aac7f2" />

Features a continuous dual-axis trend chart and geospatial mapping explicitly tagged by Country/City schema categories. A Top-15 risk matrix uses severe conditional formatting to instantly flag the highest-revenue liabilities.

## Key Business Insights Discovered
1. **Systemic Failure:** Mathematically proved a stagnant, multi-year ~55% global late delivery rate across the entire supply chain.
2. **Margin At Risk:** Isolated "Golf Bags & Carts" as a critical failure—a product holding nearly a 15% profit margin but suffering from a ~70% late delivery rate.
3. **Volume vs. Percentage Traps:** Demonstrated that while First Class shipping had a 95% failure rate, it only represented negligible revenue. The true bottleneck was Standard Class shipping, which suffered a 38% failure rate while holding over $22M+ in revenue.

## Repository Structure
* `/scripts/` - Python ETL scripts used for initial cleaning.
* `/sql/` - The database schema creation and bulk-loading queries.
* `/dashboards/` - High-resolution exports of the Power BI interface.
