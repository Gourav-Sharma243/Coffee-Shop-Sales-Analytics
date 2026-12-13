# Coffee Shop Sales Analytics

![Coffee Shop Sales report showing March 2023 KPIs, calendar heatmap, sales trends, store comparisons, product rankings, and hourly sales](Images/dashboard-preview.png)

An analysis of coffee shop transactions using **MySQL, Power Query, DAX, and Power BI**. The project combines SQL analysis with an interactive report to explore sales growth, store performance, product demand, and sales patterns by date and hour.

**Status:** SQL analysis and Power BI report completed.

## Project Overview

The report brings together three store locations and answers these questions:

- How are sales, orders, and quantities changing compared with the previous month?
- Which locations, product categories, and product types generate the most sales?
- How do sales vary across dates, weekdays, weekends, and hours?
- Which dates perform above or below the average daily sales?

## Dataset

| Detail | Description |
|---|---|
| Records | 149,116 transaction records |
| Period | January-June 2023 |
| Locations | Astoria, Hell's Kitchen, and Lower Manhattan |
| Fields | Transaction ID, date, time, quantity, store ID, store location, product ID, unit price, category, type, and detail |

## Dashboard Features

| Component | Purpose |
|---|---|
| Month slicer | Select the reporting period using month-year labels |
| KPI cards | Display total sales, orders, and quantity sold |
| Growth indicators | Show percentage changes, absolute differences, and direction arrows vs. last month |
| KPI sparklines | Show daily movement within the selected period |
| Calendar heatmap | Show daily sales intensity in a Monday-first calendar |
| Daily sales chart | Compare daily totals with an average-sales reference line |
| Weekday/weekend chart | Compare sales totals and percentage contributions |
| Store comparison | Compare location sales and previous-month changes |
| Product category comparison | Show category sales and growth |
| Product type comparison | Identify leading product types and their growth |
| Day-and-hour heatmap | Show sales patterns across weekdays and hours, with totals and data bars |
| Custom report-page tooltips | Reveal date-specific and weekday/hour details when hovering over supported visuals |

The single-page report uses a coffee-themed background, consistent colors, and compact labels to bring the analysis into one view.

### Custom Tooltips

Two custom tooltip views provide additional detail without adding more panels to the main report:

- **Calendar-date tooltip:** displays the selected date alongside total sales, total orders, total quantity sold, and a comparison indicator.
- **Weekday-and-hour tooltip:** displays the selected weekday and hour alongside the same three KPIs and a comparison indicator.

Both tooltip layouts include a donut visual and use dedicated formatting so the selected context and KPI values remain readable in the smaller view. Hovering reveals the supporting detail while keeping the main report focused on trends and comparisons.

## Report Snapshot: March 2023

These figures are taken from the completed report screenshot and retain its rounded display values.

| Metric | Displayed value | Change vs. previous month |
|---|---:|---|
| Total sales | $99K | +29.8%, or +22.7K |
| Total orders | 21,229 | +29.8%, or +4.9K |
| Total quantity sold | 30,406 | +29.1%, or +6.9K |
| Average daily sales | $3,188 | Reference line in the daily sales chart |

### Findings from the March View

- **Coffee generated the most category sales**, at approximately $38.30K, followed by Tea at $27.91K.
- **Barista Espresso led product-type sales**, contributing approximately $13.08K.
- **Hell's Kitchen had the highest store sales**, at approximately $33.11K. Lower Manhattan and Astoria followed at $32.89K and $32.84K.
- **Weekdays contributed 74.23% of sales**, while weekends contributed 25.77%.

These findings apply to the selected month. Weekday and weekend totals are not adjusted for the number of days in each group, so their shares do not establish which group has higher average sales per day.

## Tools

| Tool | Use |
|---|---|
| MySQL 8.0+ | Data preparation, aggregations, rankings, CTEs, and window functions |
| MySQL Workbench | CSV import, schema inspection, and SQL execution |
| Power Query | Report data preparation and date attributes |
| DAX | KPI measures, previous-month comparisons, and labels |
| Power BI Desktop | Report layout, charts, calendar, heatmaps, and filtering |
| Git and GitHub | Version control and documentation |

## Workflow

### 1. Prepare the Data in MySQL

- Inspected records and column types using `SELECT` and `DESCRIBE`.
- Prepared transaction dates and times as `DATE` and `TIME`.
- Included a conditional rename for an imported transaction ID header containing unwanted encoding characters.
- Kept data preparation separate from analysis queries.

The repository CSV already uses `YYYY-MM-DD` dates. It does not require the earlier `STR_TO_DATE(..., '%d-%m-%Y')` conversion. Run the header rename only if those unwanted characters are present.

### 2. Analyze Sales with SQL

The analysis script covers monthly KPIs, April-to-May growth, daily totals, weekday/weekend comparisons, store performance, average daily sales, product rankings, and hourly sales patterns.

It uses `LAG()` for previous-month comparisons and CTEs with `AVG() OVER ()` to compare individual daily totals with their overall average. SQL examples focus on April and May, while the report allows selection across the available months.

### 3. Prepare the Date Table in Power Query

- Created a separate date table and removed duplicate dates from that table.
- Retained repeated transaction dates in the sales table because multiple transactions can occur on one date.
- Added month names, month numbers, day names, and week numbers.
- Used Monday as the first day of the week.
- Sorted month labels by month number for the single-year dataset.

### 4. Build the Power BI Report

- Created sales, orders, quantity, and previous-month comparison measures.
- Added readable month-year labels and signed growth indicators.
- Used `DIVIDE()` and handled missing or zero previous-month values.
- Built the KPI cards, sparklines, calendar, trend chart, comparisons, and hourly heatmap.
- Added a month slicer to select the reporting period.
- Designed custom report-page tooltips for calendar dates and weekday/hour selections.

## Power BI Tables, Columns, and Measures

The report contains two tables: `Coffee Shop Sales` for transaction data and sales calculations, and `Date Table` for calendar fields. The model also includes measures and helper fields for labels, tooltips, and formatting.

### Coffee Shop Sales: Source Columns

| Column | Description |
|---|---|
| `transaction_id` | Transaction identifier |
| `transaction_date` | Date of the transaction |
| `transaction_time` | Time of the transaction |
| `transaction_qty` | Units sold in the transaction |
| `store_id` | Store identifier |
| `store_location` | Store location name |
| `product_id` | Product identifier |
| `unit_price` | Price per unit |
| `product_category` | Product category |
| `product_type` | Product type within a category |
| `product_detail` | Detailed product description |

### Date Table: Calendar Columns

| Column | Role in the report |
|---|---|
| `Date` | Calendar date |
| `Day Name` | Day label for calendar and weekday views |
| `Day Number` | Numeric day field for calendar display |
| `Month` | Month label |
| `Month Number` | Numeric month field used for chronological sorting |
| `Month Year` | Reporting-period label, such as Mar 2023 |
| `Week Day Number` | Numeric weekday field used for ordering |
| `Week Number` | Week-of-year field used in the calendar layout |
| `Weekday / Weekend` | Classification for the weekday/weekend comparison |

### KPI and Comparison Measures

| Measures | Purpose |
|---|---|
| `Total Sales`, `Total Order`, `Total Quantity Sold` | Headline sales, order, and quantity metrics |
| `Current Month Sales`, `Current Month Orders`, `Current Month Qty` | Current-month values used in comparisons |
| `Previous Month Sales`, `Previous Month Orders`, `Previous Month Qty` | Previous-month values used in comparisons |
| `MoM Growth & Diff Sales`, `MoM Growth & Diff Order`, `MoM Growth & Diff Qty` | Formatted growth percentages and absolute differences |
| `Daily Avg Sales` | Daily-average measure used in sales analysis |

### Report Helper Fields and Measures

| Fields or measures | Role |
|---|---|
| `Hour` | Hour field for time-of-day analysis |
| `Sales` | Row-level sales field |
| `Colour For Bars` | Conditional bar formatting |
| `Label for Product Category` | Category chart labels |
| `Label for Product Type` | Product-type chart labels |
| `Label for Store Location` | Store comparison labels |
| `Tool Tip For Hour` | Hourly visual tooltip content |
| `Foot Note`, `New MoM Label` | Supporting report text and labels |

The model also contains a helper measure named `Placeholder`; it is separate from the business KPIs.

## Metric Definitions

| Metric | Calculation |
|---|---|
| Total sales | Sum of unit price multiplied by transaction quantity |
| Total orders | Count of non-blank transaction IDs |
| Quantity sold | Sum of transaction quantity |
| Average daily sales | Average of daily sales totals in the selected period |
| Month-over-month difference | Current-month total minus previous-month total |
| Month-over-month growth | Difference divided by previous-month total, multiplied by 100 |

Each transaction record is treated as one order. Order counts do not represent unique customers.

## Improvements Made During Development

- **Corrected the daily-average comparison:** calculated daily totals first, then averaged those totals instead of using average transaction value.
- **Made query stages easier to follow:** separated daily aggregation, average calculation, and classification with CTEs.
- **Kept daily detail during averaging:** used `AVG(total_sales) OVER ()` to add the overall daily average without collapsing daily rows.
- **Handled zero denominators:** used `NULLIF()` in SQL and `DIVIDE()` in DAX for percentage calculations.
- **Ranked by numeric sales:** sorted store and product results by actual amounts rather than K-formatted text.
- **Improved date presentation:** used month-year labels, chronological month sorting, and a Monday-first calendar.
- **Added context to headline metrics:** included previous-month differences, direction arrows, sparklines, and an average-sales reference line.
- **Added detail on hover:** created custom tooltip views so users can inspect date and hour-level KPIs without crowding the main report.

These changes improve calculation logic, readability, and presentation. Query performance was not benchmarked.

## Repository Files

| Path | Contents |
|---|---|
| `Data/Coffee Shop Sales.csv` | Transaction dataset |
| `SQL/coffee_shop_data_cleaning.sql` | Data preparation script |
| `SQL/coffee_shop_sales_analysis.sql` | Sales analysis queries |
| `PowerBI/Dashboard.pbix` | Completed Power BI report |
| `Images/dashboard-preview.png` | Dashboard screenshot displayed at the top of this README |
| `Images/` | Report image assets |
| `README.md` | Project overview and instructions |

## Open the Report

1. Download or clone the repository.
2. Open `PowerBI/Dashboard.pbix` in Power BI Desktop.
3. If refreshing requires a different local file path, update the file source through **Transform data > Data source settings** to point to your local dataset. Apply the changes and refresh.
4. Select a month in the slicer to explore the report.

## Run the SQL

1. Connect to MySQL 8.0+ in MySQL Workbench.
2. Create or select a database.
3. Import the CSV as `coffee_shop_sales` using the Table Data Import Wizard.
4. Inspect the imported names, types, and sample values.
5. Run the applicable cleaning statements. Skip the ID rename if the column is already named `transaction_id`.
6. Execute the analysis script or run individual sections.

## Assumptions and Scope

- SQL filters using only `MONTH()` assume a single year. Add year filters or date ranges before extending the data across multiple years.
- For multiple years, sort month-year labels by a year-and-month key rather than month number alone.
- April's growth is `NULL` in SQL comparisons restricted to April and May because March is excluded from that query's input.
- Daily averages include dates with records; missing dates are not automatically counted as zero-sales days.
- `K` means thousands. `CONCAT(..., 'K')` produces text, so chart calculations should use numeric amounts with display formatting applied separately.
- The analysis covers sales revenue and transaction activity. Profit, margin, and customer retention are outside its scope because the required cost and customer data are not included.

## Author

[Gourav Sharma](https://github.com/Gourav-Sharma243)
