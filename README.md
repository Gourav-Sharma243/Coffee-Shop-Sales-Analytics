# Coffee Shop Sales Analytics

SQL analysis of coffee shop transactions across three store locations. This project covers data preparation, sales reporting, month-over-month comparisons, and queries for a planned Power BI dashboard.

**Status:** SQL analysis completed. Power BI dashboard planned.

## Dataset

| Detail | Value |
|---|---|
| Transaction records | 149,116 |
| Columns | 11 |
| Date range | January 1 to June 30, 2023 |
| Store locations | Astoria, Hell's Kitchen, Lower Manhattan |
| Selected analysis month | May 2023 |
| Comparison month | April 2023 |

The data includes transaction IDs, dates, times, quantities, unit prices, store locations, and product categories, types, and details.

## Tools

- MySQL 8.0+ for SQL analysis, CTEs, and window functions.
- MySQL Workbench for importing data and running queries.
- Git and GitHub for version control.
- Power BI for the next stage of the project.

## Project Files

| Path | Purpose |
|---|---|
| `Data/Coffee Shop Sales.csv` | Transaction dataset |
| `SQL/coffee_shop_data_cleaning.sql` | Date/time type conversion and column-name cleanup |
| `SQL/coffee_shop_sales_analysis.sql` | KPI calculations and sales analysis |
| `Images/` | Image assets for the dashboard |
| `PowerBI/` | Folder reserved for Power BI work |

## Data Preparation

The cleaning script previews the data, checks the table structure with `DESCRIBE`, and prepares fields for analysis:

- Converts `transaction_date` to `DATE`.
- Converts `transaction_time` to `TIME`.
- Renames the transaction ID header if it contains unwanted characters from import encoding.
- Checks the updated table structure.

The repository CSV already contains dates in `YYYY-MM-DD` format. It does not need the earlier `STR_TO_DATE(..., '%d-%m-%Y')` conversion. The column-renaming statement is conditional: skip it if the column is already named `transaction_id`.

An independent check of the CSV found no empty fields or duplicate transaction IDs. No rows were removed as part of that check.

## Analysis Covered

- Total sales, orders, and quantity sold.
- April-to-May percentage changes for all three metrics.
- Selected-date metrics and daily totals for a calendar heatmap.
- Weekday versus weekend sales.
- Sales by store location.
- Average daily sales and daily sales trends.
- Daily sales classified as above, below, or equal to the monthly daily average.
- Sales by product category and the top 10 product types.
- Product-type rankings within the Coffee category.
- Sales by hour, day of week, and a selected weekday/hour combination.

## Results

These results were independently calculated from the repository CSV using Python and decimal arithmetic. They document the dataset's results; the MySQL scripts were not executed during this README verification.

Sales amounts below use the dataset's unit prices without currency conversion. Exact amounts are shown here; several SQL queries display rounded amounts with a `K` suffix for thousands.

### April vs. May

| Metric | April 2023 | May 2023 | Month-over-month change |
|---|---:|---:|---:|
| Total sales | 118,941.08 | 156,727.76 | +31.77% |
| Total orders | 25,335 | 33,527 | +32.33% |
| Quantity sold | 36,469 | 48,233 | +32.26% |

May's average daily sales were **5,055.73** across 31 dates with transactions. The SQL display values are `156.73K` for total sales and `5.1K` for average daily sales.

### May Sales by Store

| Store location | Total sales |
|---|---:|
| Hell's Kitchen | 52,598.93 |
| Astoria | 52,428.76 |
| Lower Manhattan | 51,700.07 |

Hell's Kitchen recorded the highest sales, 170.17 above Astoria.

### May Sales by Product Category

| Product category | Total sales |
|---|---:|
| Coffee | 60,362.85 |
| Tea | 44,539.85 |
| Bakery | 18,565.52 |
| Drinking Chocolate | 16,319.75 |
| Coffee beans | 8,768.95 |
| Branded | 2,889.00 |
| Loose Tea | 2,395.15 |
| Flavours | 1,905.60 |
| Packaged Chocolate | 981.09 |

Coffee generated the most sales. At the product-type level, Barista Espresso ranked first with sales of 20,423.75.

### Other May Results

| Analysis | Result |
|---|---|
| Highest-sales hour, combined across May | 10:00-10:59, with sales of 19,639.13 |
| Highest-sales date | May 19, with sales of 5,657.88 |
| Combined weekday sales | 116,627.84 |
| Combined weekend sales | 40,099.92 |
| May 18 metrics | Sales: 5,583.47; orders: 1,192; quantity: 1,659 |
| Mondays from 08:00-08:59, combined | Sales: 2,697.03; orders: 572; quantity: 819 |

Weekday and weekend results are combined totals. They do not adjust for the different numbers of days in each group.

## How the Queries Improved

- Organized the analysis into named sections with comments and consistent aliases.
- Used `LAG()` to compare monthly totals with the previous month's totals.
- Added `NULLIF(previous_total, 0)` to avoid division by zero in percentage calculations.
- Corrected the daily comparison to use average daily sales rather than average transaction value.
- Used CTEs to separate daily totals from the average calculation and classification.
- Used `AVG(total_sales) OVER ()` to keep each daily row while adding the overall daily average.
- Sorted product and store rankings by numeric sales rather than the formatted `K` text.
- Used date/time functions to group transactions by hour and day of week.

These changes improve readability and calculation logic. Query execution times were not benchmarked.

## Running the SQL

1. Open MySQL Workbench and connect to a MySQL 8.0+ server.
2. Create or select a database for the project.
3. Import `Data/Coffee Shop Sales.csv` as a table named `coffee_shop_sales` using the Table Data Import Wizard.
4. Check the imported column names, types, and sample values.
5. Run the applicable statements in `SQL/coffee_shop_data_cleaning.sql`. Skip the header rename if the ID column is already correct.
6. Run individual sections or the complete `SQL/coffee_shop_sales_analysis.sql` script.

## Calculation Notes

| Metric | Definition |
|---|---|
| Total sales | `SUM(unit_price * transaction_qty)` |
| Total orders | `COUNT(transaction_id)` |
| Quantity sold | `SUM(transaction_qty)` |
| Average daily sales | Average of the daily sales totals |
| Month-over-month change | `(current - previous) / previous * 100` |

- Each transaction record is counted as one order for this analysis. This is not a count of unique customers.
- Month-number filters assume a single year of data. Add year filters or date ranges before extending the dataset across multiple years.
- April's percentage change is `NULL` because the comparison queries include only April and May. May is compared with April.
- Daily averages include only dates with records. All 31 dates in May are present in this CSV.
- `LIMIT 10` returns fewer rows if fewer product types match. The Coffee category has five product types in May.
- `CONCAT(..., 'K')` produces text. Use numeric totals when feeding results directly into Power BI charts and apply display formatting there.
