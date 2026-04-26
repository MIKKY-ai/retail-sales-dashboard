# Retail Sales Dashboard

Interactive Power BI dashboard built on the Superstore dataset. Goal was to practice end-to-end BI: SQL → cleaning → modelling → visual.

## Background

I wanted to get hands-on with Power BI before applying for analytics roles. Used the well-known Superstore dataset because it's messy enough to be useful — products across multiple regions, returns, discounts, profit margins.

## Dataset

**Sample - Superstore.xls** — public retail dataset, ~10K rows of orders across:
- 4 regions, 49 states
- 17 product sub-categories under 3 main categories (Furniture, Office Supplies, Technology)
- 3 customer segments (Consumer, Corporate, Home Office)
- Period: 2014–2017

Combined value: roughly £2.3M in sales.

## What the dashboard shows

**Page 1 — Executive Summary**
- KPI cards: Total Sales, Profit, Orders, Profit Margin %
- Sales trend over time (line chart)
- Top 10 products by sales
- Sales by region (map)

**Page 2 — Product Performance**
- Sales vs profit by category (scatter)
- Discount impact on margin
- Best and worst sub-categories

**Page 3 — Customer Segments**
- Sales by segment over time
- Customer concentration (Pareto)
- Average order value by segment

## Tools used

- **SQL** (PostgreSQL) — initial cleaning + aggregation
- **Power BI Desktop** — modelling, DAX measures, visuals
- **Excel** — initial profiling

## Key DAX measures

A few of the more interesting ones (full list in `sql/dax_measures.txt`):

```dax
Profit Margin % =
DIVIDE([Total Profit], [Total Sales], 0)

Sales YoY % =
VAR CurrentYearSales = [Total Sales]
VAR PreviousYearSales =
    CALCULATE([Total Sales], SAMEPERIODLASTYEAR('Date'[Date]))
RETURN
    DIVIDE(CurrentYearSales - PreviousYearSales, PreviousYearSales)

Top 10 Products =
TOPN(10, VALUES(Products[Product Name]), [Total Sales], DESC)
```

## Insights

- **Technology** is the most profitable category, but **Furniture** has the highest sales volume with terrible margins (8% vs 17% for Tech)
- **West region** outperforms Central/South on both volume and margin
- **Discount > 30%** consistently drives products into a loss — most of the negative profit rows have heavy discounts
- **Corporate segment** has the highest average order value (£245) but Consumer has 3x the order volume

## Folder structure

```
retail-sales-dashboard/
├── sql/
│   ├── data_cleaning.sql        # initial cleaning queries
│   ├── kpi_aggregations.sql     # views used by Power BI
│   └── dax_measures.txt         # full DAX measure list
├── dashboards/
│   ├── superstore_dashboard.pbix    # Power BI file
│   └── screenshots/             # PNG previews of each page
├── data/
│   └── README.md                # dataset source
└── README.md
```

## How to view

The `.pbix` file in `dashboards/` opens in Power BI Desktop (free download from Microsoft). Screenshots are also in the `dashboards/screenshots/` folder if you don't have Power BI installed.

## What I learned

- DAX is weird coming from SQL — context transition takes a while to click
- Star schema modelling (separate dim and fact tables) makes a huge difference for performance
- The "discount = bad profit" insight was the most actionable thing — turned out to be the kind of finding a real business would care about
