📌 Project Overview

This project demonstrates industry-level SQL analytics using a retail sales dataset.
The objective is to answer real-world business questions across sales performance, profitability, customer behavior, operations, and executive strategy using PostgreSQL.

The analysis progresses from basic KPIs to advanced window functions and executive insights, reflecting the workflow of a professional Data Analyst / Business Analyst.

# 🎯 Business Objectives

## The project is designed to support decision-making for:

**Sales Leadership –** revenue tracking & growth analysis

**Finance Teams –** profitability & cost optimization

**Marketing Teams –** customer segmentation & retention strategy

**Merchandising Teams –** product mix & inventory planning

**Operations Teams –** staffing & time-based performance

**Senior Management –** strategic & executive insights

🧩 Dataset Description

Table Name: retail_sales
```
Column Name 	| Data Type | Description
transaction_id  | INT       | Unique transaction identifier
sale_date       | DATE      | Transaction date
sale_time       | TIME      | Transaction time
customer_id     | INT       | Unique customer identifier
gender          | VARCHAR   | Customer gender
age             | INT       | Customer age
category        | VARCHAR   | Product category
quantity        | INT       | Units sold
price_per_unit  | FLOAT     | Price per unit
cogs            | FLOAT     | Cost of goods sold
total_sale      | FLOAT     | Total transaction value
🛠️ Tech Stack
```
Database: PostgreSQL

Language: SQL

Concepts Used:
 * Aggregations & joins

 * CASE statements

 * Date & time functions

 * CTEs (Common Table Expressions)

 * Window functions (RANK, LAG, rolling averages)

 * Business KPI calculations

 * Data cleaning & validation

```
🗂️ Project Structure
Retail_Sales_SQL_Project/
│
├── retail_sales_business_analysis.sql   -- Main SQL analysis file
├── retail_sales_dataset.csv             -- Source dataset
└── README.md                             -- Project documentation
```
# 📊 Analysis Sections & Business Questions

## **A. Sales Performance & Revenue Analysis :** 

**Business Value: Revenue health tracking & promotion planning**

 * Total revenue, quantity sold & average order value

 * Revenue contribution by category

 * Top revenue-generating transactions

 * Daily & seasonal sales trends

 * Average selling price by category

 * Best-performing weekdays

## **B. Profitability & Cost Analysis :**

**Business Value: Pricing & sourcing optimization**

 * Gross profit & gross margin calculation

 * Most profitable categories (not just highest revenue)

 * Detection of low or negative margin transactions

 * Cost-to-sales ratio comparison

 * High-revenue but low-profit categories

## **C. Customer Segmentation & Behavior :**

**Business Value: Targeted marketing & loyalty programs**

 * Age-based customer segmentation

 * Average order value by gender

 * Lifetime value by demographic group

 * Repeat vs one-time customer behavior

 * Revenue contribution from repeat customers

## **D. Category & Product Mix Optimization :**

**Business Value: Inventory & merchandising strategy**

 * Sales mix percentage by category

 * High-volume but low-revenue-per-unit categories

 * Price sensitivity across categories

 * Category performance by age group

## **E. Time-Based & Operational Analysis :** 

**Business Value: Staffing & operational planning**

 * Busiest hours based on transaction volume

 * Revenue distribution across time slots

 * Weekday vs weekend performance

 * Highest revenue per transaction by hour

## **F. Advanced SQL (Window Functions & CTEs) :** 

**Business Value: Demonstrates senior-level SQL capability**

 * Monthly revenue ranking by category

 * Month-over-month growth analysis

 * Top customers per category

 * Above-average purchase frequency detection

 * Outlier transaction detection

 * Rolling 7-day average revenue

## **G. Executive & Strategy-Level Insights :** 

**Business Value: Senior management decision support**

 * High-value customer segments for retention

 * Categories with declining sales despite stable customers

 * Profit per unit–based inventory prioritization

 * 80/20 Pareto analysis on customer revenue

 * Optimal time periods for flash sales

# ⚠️ Data Assumptions & Limitations

 * Dataset represents historical transactional data

 * No store/location-level granularity available

 * Analysis assumes total_sale and cogs are accurate

 * Time-based insights rely on available sale_time

 * Findings should be validated before operational deployment

# 📈 Key Skills Demonstrated

 * Translating business problems into SQL queries

 * Writing clean, readable, and scalable SQL

 * Using window functions for advanced analytics

 * Applying business logic, not just technical queries

 * Structuring SQL projects for real-world use

# 🚀 How This Project Helps My Profile

 * This project demonstrates:

 * Real-world analytical thinking

 * Strong SQL fundamentals + advanced techniques

 * Business-first approach to data analysis

 * Readiness for Data Analyst / Business Analyst roles

# 👤 Author

**Subhajit Mahapatra**
Aspiring Data Analyst | SQL | Python | Power BI
