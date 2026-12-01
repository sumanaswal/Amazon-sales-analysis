/* ============================================================
   PROJECT : UrbanThread E-commerce Sales Performance
   AUTHOR  : Suman Aswal
   DATE    : 29-Oct-2026
   DATABASE: PostgreSQL (urbanthread)
   PURPOSE : Clean raw Amazon India sales data and answer
             the client's business questions
   ============================================================ */

-- ---------- STAGE 1A: CREATE SCHEMAS AND RAW TABLE ----------
-- Why: keep the original data untouched in "raw"; 
-- all fixes go to "clean".

CREATE SCHEMA raw;
CREATE SCHEMA clean;

CREATE TABLE raw.amazon_sales (
    index            TEXT,
    order_id         TEXT,
    order_date       TEXT,
    status           TEXT,
    fulfilment       TEXT,
    sales_channel    TEXT,
    ship_service     TEXT,
    style            TEXT,
    sku              TEXT,
    category         TEXT,
    size             TEXT,
    asin             TEXT,
    courier_status   TEXT,
    qty              TEXT,
    currency         TEXT,
    amount           TEXT,
    ship_city        TEXT,
    ship_state       TEXT,
    ship_postal_code TEXT,
    ship_country     TEXT,
    promotion_ids    TEXT,
    b2b              TEXT,
    fulfilled_by     TEXT,
    unnamed_22       TEXT
);

-- ---------- STAGE 1B: IMPORT CSV DATA ----------
-- Purpose: Load the original Amazon sales CSV into the raw table.
--
-- Prerequisites:
-- 1. Database "urbanthread" must be selected.
-- 2. Schema and raw table must already exist.
-- 3. CSV file must contain a header row.
-- 4. CSV columns must match the table column order.
--
-- Import method: PostgreSQL psql \copy command.
--
-- IMPORTANT:
-- Replace the example path with the actual CSV file location.
-- Execute this command in the psql terminal, not as SQL.


-- \copy raw.amazon_sales FROM 'D:/UrbanThread/Amazon_Sales.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');


-- ---------- STAGE 1A: SANITY CHECK ----------
-- Result: 128,975 rows, 24 columns, no import errors.
-- Date format observed: MM-DD-YY (e.g. 04-30-22).

SELECT * FROM raw.amazon_sales LIMIT 10;
SELECT COUNT(*) FROM raw.amazon_sales;