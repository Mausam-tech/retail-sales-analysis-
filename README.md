# Retail Sales Analysis (SQL)

Finding what drives revenue in 2,000 retail transactions from 2022 to 2023, using PostgreSQL and DBeaver.

## Business question
Which categories, periods and times of day bring in the most revenue?

## Data
One table, `retail_sales`: date, time, customer ID, gender, age, category, quantity (`quantiy`), unit price, cost (`cogs`) and total sale.

## Cleaning
- Converted `sale_date` from text to `DATE`.
- Merged `M`/`F` into `Male`/`Female`.
- 3 rows have no sale amount. They are kept in the table but left out of sales counts and averages.

## Key findings
| Area | Finding |
|---|---|
| Total | 911,720 revenue from 1,997 sales |
| Year on year | Revenue +1.3%, transactions +4.6%, average order value -3.1% |
| Category | Electronics 34.4%, Clothing 34.1%, Beauty 31.5% of revenue |
| Month | December was the best month in both years |
| Time of day | Evening (6 PM onward) brought in 52.2% of revenue |

Growth came from more transactions, while the average sale got smaller.

## Recommendation
Plan stock and staff around December and the evening shift.

## Limitations
- The three categories are close, so none is a dominant driver.
- Customer IDs appear with different ages and genders, so customer-level results are unreliable.
- No product, store, region or discount data.
- Two years is too little to confirm seasonal patterns.
- Profit was not analysed because the meaning of `cogs` is not documented.

## SQL skills used
Aggregation, `CASE`, date functions, CTEs, window functions (`RANK`, `LAG`) and KPIs.

## How to run
1. Import the CSV into PostgreSQL as `retail_sales`, keeping `sale_date` as text.
2. Run `retail_sales_analysis.sql`. Run the setup section only once.
