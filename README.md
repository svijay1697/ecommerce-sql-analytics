# E-Commerce Sales, Logistics & Customer Retention Analytics (MySQL)

## 📌 Business Problem
An e-commerce marketplace needs visibility into revenue growth, regional delivery bottlenecks, payment behavior, and customer retention. This project models a normalized 6-table relational database (~42,000 rows across 10,000 orders) and uses analytical SQL to deliver executive KPIs and RFM customer segmentation.

## 🗄️ Database Architecture
The database is designed in **MySQL 8.0+ (InnoDB)** with primary/foreign keys, composite keys, and targeted secondary indexes for query performance.

![ER Diagram](assets/er_diagram.png)

**Tables:** `orders`, `order_items`, `customers`, `products`, `category_translation`, `payments`.

## 🔍 Key Analyses Performed
1. **Executive KPI Summary:** Total delivered orders, unique customers, GMV, Net Revenue, Freight, and AOV.
2. **Monthly Revenue & MoM Growth %:** Time-series trend using CTEs and `LAG()` window functions.
3. **Top 10 Product Categories:** English-translated category performance using `LEFT JOIN` and `COALESCE`.
4. **Delivery SLA Performance by State:** Actual vs. estimated delivery times and late-delivery rates.
5. **Payment Mix & Installments:** Reconciled against delivered orders with revenue share percentages.
6. **Customer Retention:** One-time vs. repeat buyer share and average lifetime value.
7. **RFM Customer Segmentation:** Categorized buyers into *Champions*, *High-Value Active*, *At-Risk High-Value*, and *Dormant* segments using `NTILE()` and frequency rules.

## 📊 Key Findings *(Update with your query outputs)*
| Metric | Value |
| :--- | :--- |
| **Total Delivered Orders** | `[e.g., 9,648]` |
| **Gross Merchandise Value (GMV)** | `[e.g., $1.54M]` |
| **Average Order Value (AOV)** | `[e.g., $142.50]` |
| **Repeat Buyer Rate** | `[e.g., 3.1%]` |
| **Top Revenue Category** | `[e.g., health_beauty]` |

## 💡 Business Recommendations
* **Win-Back Campaigns:** Target the **At-Risk High-Value** RFM segment with personalized discount codes to recover high-spending lapsed buyers.
* **Logistics SLA Optimization:** Audit carrier partners in the top 3 states with the highest late-delivery rates to reduce customer churn.
* **Loyalty Incentives:** Introduce post-purchase email triggers to convert one-time buyers into repeat customers.

## ⚙️ How to Run
1. Run `sql/01_schema_corrected.sql` in MySQL Workbench to create the database and tables.
2. Run `sql/ecommerce_analytics_10k_data.sql` to populate the 10,000-order dataset.
3. Run `sql/02_business_analysis_corrected.sql` to execute all 7 analytical queries.
