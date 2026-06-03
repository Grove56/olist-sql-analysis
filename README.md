# Olist E-Commerce — Operations & Sales Analysis

A SQL + Power BI reporting project analyzing ~99,000 orders from the Olist Brazilian E-Commerce dataset (2016–2018). Using PostgreSQL, I transformed data from nine related tables into a dataset and built a dashboard focused on sales performance, delivery operations, and customer satisfaction.


**Built with:** PostgreSQL (data prep) · Power BI (dashboard) · DBeaver / pgAdmin

**Skills demonstrated:** SQL joins · CTEs · aggregation · data modeling · KPI design · Power BI dashboarding · business analysis

---

## Dashboard

![Olist Operations & Sales dashboard](results/dashboard.png)

**At a glance:**
- **R$13.59M** total revenue across **99,441** orders (average order **R$136.68**)
- **91.9%** of delivered orders arrived on time; average review score **4.09 / 5**
- **Delivery performance showed a strong relationship with customer satisfaction** 

---

## Questions explored

### How did revenue change over time?

Revenue increased steadily through 2017, with a noticeable spike in November 2017 during Black Friday. The decline at the end of the chart is caused by incomplete data rather than an actual drop in sales.

### Which states generated the most revenue?

Revenue was heavily concentrated in São Paulo (R$5.2M), followed by Rio de Janeiro (R$1.8M) and Minas Gerais (R$1.6M). A relatively small number of states accounted for a large share of sales.

### Which product categories generated the most revenue?

Health & beauty (R$1.3M), watches & gifts (R$1.2M), and bed/bath/table (R$1.0M) were the top revenue-generating categories. Revenue was distributed fairly evenly across the leading categories rather than being dominated by a single one.

### How reliable were deliveries?

89.2% of orders were delivered on time, 7.9% arrived late, and 3.0% were never delivered. On-time deliveries took roughly 11 days on average, while late deliveries took around 31 days.

### How did delivery performance affect customer reviews?

Delivery performance had a strong relationship with customer satisfaction. Orders delivered on time received an average review score of 4.29, compared with 2.57 for late deliveries and 1.75 for orders that were never delivered.


---

## Data preparation

The dashboard is built on a single clean orders table (queries/clean_orders_feeder.sql) with one row per order. This avoids a fan-out issue where order_items and order_payments both have multiple rows per order, so joining them directly would inflate revenue and order counts. Instead, each table is aggregated first in its own CTE before being joined. The query also handles duplicate reviews, assigns delivery status, and calculates delivery time.

Category revenue is a separate aggregation at category grain ([`queries/01_revenue_by_category.sql`](queries/01_revenue_by_category.sql)).

**SQL techniques used:** multi-table joins · multi-CTE pre-aggregation and deduplication · `CASE WHEN` with NULL handling · date arithmetic · deliberate grain control.

---

## Repo structure

```
olist-sql-analysis/
├── README.md
├── queries/
│   ├── clean_orders_feeder.sql      # one row per order — the dashboard data layer
│   └── 01_revenue_by_category.sql   # top product categories by revenue
└── results/
    └── dashboard.png                # the Power BI dashboard
```

## Data

[Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — ~100K orders placed on the Olist marketplace, 2016–2018, across nine related tables.
