# Superstore Sales Dashboard — MySQL + Power BI

> End-to-end sales analysis project using MySQL for data extraction and Power BI for interactive dashboard development — analyzing **9,994 orders** across 4 regions, 3 customer segments, and 3 product categories.

---

## 🔧 Tools Used
- **MySQL** — Data storage, querying, and analysis
- **Power BI** — Dashboard development, DAX measures, data modeling
- **SQL** — Joins, CTEs, Window Functions, Aggregations

---

## 🎯 Business Problem

A retail company needed visibility into:
- Which regions and products are driving the most revenue
- Where profit margins are weakest
- Which customer segments are most valuable
- How return rates vary across product categories

---

## 📊 Dashboard Overview

### KPIs Tracked
| Metric | Value |
|---|---|
| Total Sales | $2.27M |
| Total Profit | $282.86K |
| Total Orders | 4,931 |
| Profit Margin % | 12.45% |

### Visuals Built
- Monthly revenue trend (line chart)
- Sales by product category (bar chart)
- Sales by region with % breakdown (donut chart)
- Top 10 products by revenue and profit (table)
- Region and year slicers for dynamic filtering

---

## 🗄️ Database Structure

3 tables connected via relationships:

```
orders (9,994 rows)     people (4 rows)      returns (296 rows)
─────────────────       ──────────────       ─────────────────
order_id                person               returned
order_date              region               order_id
ship_date
customer_id
segment
region ──────────────── region
product_id
category
sub_category
sales
quantity
discount
profit
order_id ──────────────────────────────────── order_id
```

---

## 🧠 SQL Queries Written

### 1. Monthly Revenue Trend
```sql
SELECT 
    LEFT(order_date, 7) AS month,
    ROUND(SUM(sales), 2) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY LEFT(order_date, 7)
ORDER BY month;
```

### 2. Sales by Region with Manager Name (JOIN)
```sql
SELECT 
    o.region,
    p.person AS regional_manager,
    ROUND(SUM(o.sales), 2) AS total_sales,
    ROUND(SUM(o.profit), 2) AS total_profit,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN people p ON o.region = p.region
GROUP BY o.region, p.person
ORDER BY total_sales DESC;
```

### 3. Top 10 Products by Revenue
```sql
SELECT 
    product_name,
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(quantity) AS units_sold
FROM orders
GROUP BY product_name, category, sub_category
ORDER BY total_sales DESC
LIMIT 10;
```

### 4. Customer Segment Performance
```sql
SELECT 
    segment,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(sales), 2) AS avg_order_value
FROM orders
GROUP BY segment
ORDER BY total_sales DESC;
```

### 5. Return Rate by Category (JOIN)
```sql
SELECT 
    o.category,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT r.order_id) AS returned_orders,
    ROUND(COUNT(DISTINCT r.order_id) * 100.0 / 
    COUNT(DISTINCT o.order_id), 2) AS return_rate_pct
FROM orders o
LEFT JOIN returns r ON o.order_id = r.order_id
GROUP BY o.category
ORDER BY return_rate_pct DESC;
```

### 6. Window Function — Sales Rank by State
```sql
SELECT 
    state,
    region,
    ROUND(SUM(sales), 2) AS total_sales,
    RANK() OVER (PARTITION BY region ORDER BY SUM(sales) DESC) AS rank_in_region
FROM orders
GROUP BY state, region
ORDER BY region, rank_in_region;
```

---

## 📐 DAX Measures Created

```dax
Total Sales = SUM(orders[sales])

Total Profit = SUM(orders[profit])

Profit Margin % = DIVIDE(SUM(orders[profit]), SUM(orders[sales])) * 100

Total Orders = DISTINCTCOUNT(orders[order_id])

Return Rate % = DIVIDE(COUNTROWS(returns), DISTINCTCOUNT(orders[order_id])) * 100

Avg Order Value = DIVIDE(SUM(orders[sales]), DISTINCTCOUNT(orders[order_id]))
```

---

## 💡 Key Insights Found

- **Technology** is the highest revenue category but **Office Supplies** has better profit margins
- **West region** leads in total sales — California alone accounts for the highest state-level revenue
- **Consumer segment** has the most customers but **Corporate segment** has higher average order value
- Furniture category has the highest return rate — impacting overall profit margins

---

## 📸 Dashboard Screenshot

![Sales Dashboard](dashboard.png)

---

## 💡 What I'd Add Next
- YoY growth comparison using DAX time intelligence functions
- Forecasting visual for next quarter revenue
- Drill-through pages for individual product and customer analysis

---

## 📁 Files in This Repo
- `superstore_analysis.sql` — All 6 SQL queries used for analysis
- `dashboard.png` — Power BI dashboard screenshot
- `dashboard.pdf` — Full exported dashboard report
