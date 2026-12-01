# UrbanThread: E-commerce Sales Performance

**From a messy Amazon India order export to a clean dataset, a reconciled dashboard and decisions a small seller can act on.**

`PostgreSQL` · `Excel (Power Query, pivots)` · `Power BI` · `DAX`

> **Portfolio project.** The data is the public Kaggle "Amazon Sale Report". The client (Priya Nair, founder of UrbanThread, a women's-wear shop) and her brief are **fictional**, written to practise a real freelance workflow.

![Executive Summary](06_Final_Deliverables/Screenshots/01_Executive_Summary.png)

---

## The problem

Priya exports her orders to a CSV but does not trust her own numbers. She wanted a clean dataset, a dashboard to open every Monday, and answers to five questions:

1. Which categories and styles bring the most revenue, and which are dead weight?
2. Which states and cities drive sales, and where do cancellations and returns hurt most?
3. How is revenue trending, and are there spikes or dips to understand?
4. How much revenue is lost to cancellations and returns, and does it relate to fulfilment type, size or category?
5. Which sizes and fulfilment methods should she stock?

The export had **128,975 order lines**, two date formats, inconsistent state and city names, and cancelled orders that still carried a value. It has **no cost data**, so everything is reported as **net revenue, never profit**.

## Key findings

- **A concentrated catalogue.** 3 of 9 categories earn 91% of net revenue, and the best 20% of styles earn 76%. At the other end, 557 of 1,368 styles (41%) sold under 20 units in three months and earned under 3%.
- **Losses are bigger than they look.** Cancelled and returned orders cost **at least ₹83 lakh (10.6% of order value)**. It is a minimum, because 41% of cancelled lines have no price in the export. Easy Ship orders are 28% of net revenue but **55% of the lost value**.
- **Two dips, not one decline.** Amazon-shipped revenue fell 41% in the week of 9 May; Easy Ship revenue fell 48% in the week of 23 May. A monthly average hid both. Net revenue per day was 14% lower in June than in April.
- **Size matters.** XS is cancelled 16.6% of the time and returned 8.3% (Easy Ship); 3XL is 12.7% and 6.1%. The pattern holds inside every category and both fulfilment types.
- **Data traps avoided.** Only 6 of 8,597 repeated order IDs were true duplicates (the rest are multi-item orders). Returns are recorded only for Easy Ship orders, so the blended 1.9% return rate was replaced by the real 6.8%.

## Result

A client-ready package: a clean dataset (128,968 order lines), a three-page dashboard, an Excel summary, commented SQL scripts, a data-quality log and a plain-English answer sheet with five recommendations. Net revenue is **₹6.97 Cr across 97,965 orders**. Every number reconciles across SQL, Excel and Power BI, and every assumption and open client question is documented.

| Products & Regions | Trends |
|---|---|
| ![Products and Regions](06_Final_Deliverables/screenshots/02_Products_Regions.png) | ![Trends](06_Final_Deliverables/screenshots/03_Trends.png) |

---

## How the work was done

| Stage | What was done | Output |
|---|---|---|
| **1. Audit (SQL)** | Loaded the raw file untouched into its own schema, then ran 30+ audit queries and logged more than 25 data problems with size, severity and planned fix | `sql/01_audit.sql`, Issue Log |
| **2. Clean (SQL)** | Built `clean.sales` from mapping tables (status, state, city), not hand edits. 7 rows removed, each recorded with a reason. Raw 128,975 = 7 removed + 128,968 clean | `sql/02_cleaning.sql`, cleaned CSV |
| **3. Analyse (SQL)** | CTEs, window functions and joins answer the five questions; each result is tied back to total net revenue | `sql/03_analysis.sql` |
| **4. Summarise (Excel)** | KPI sheet, five pivot tables, and a Checks sheet proving Excel equals SQL | `UrbanThread_Sales_Summary.xlsx` |
| **5. Present (Power BI)** | Star-schema model, DAX measures, three pages, slicers; a reconciliation file shows every figure on screen matches SQL and Excel | `UrbanThread_Dashboard.pbix`, PDF |
| **6. Communicate** | Plain-English answers, assumptions, open client questions and a one-page case study | `documentation/`, `UrbanThread_Answers_for_Priya` |

### Data-quality highlights

| Problem found | Size | How it was handled |
|---|---|---|
| Repeated order IDs | 8,597 extra rows | Only 6 were exact duplicates (+1 conflicting line); the rest are valid multi-item orders. Duplicates checked again after dates were converted |
| Two date formats in one column | 73,866 rows `MM-DD-YY`, 55,109 rows `MM-DD-YYYY` | Converted to one `DATE`; month-first order proven by values above 12 and a continuous daily series; 0 conversion failures |
| 13 detailed order statuses | all rows | Mapped to five groups (Completed, Cancelled, Returned, In progress, Lost/Damaged) in a mapping table |
| Cancelled lines still carrying an amount | 10,766 of 18,329 (59%) | Every revenue measure filters on status group; amount alone is never summed |
| State spelling (case, typos, abbreviations, old names) | 70 spellings | 36 states and union territories plus "Unknown"; abbreviations resolved from city and postal code, not guessed |
| City free text (postal codes, areas, aliases) | 8,955 spellings | Alias and stem rules for major cities; real towns with similar names never merged; limits documented |
| Returns visible for one channel only | Amazon-shipped lines (72% of Completed) | Return rate reported for Easy Ship only, with the limitation stated on the dashboard |

### Definitions

| Measure | Definition |
|---|---|
| **Net revenue** | Sum of `amount` for Completed order lines with an amount above zero. Not profit |
| **Orders** | Distinct order IDs with at least one such line |
| **Cancellation rate** | Cancelled lines ÷ all order lines |
| **Easy Ship return rate** | Returned lines ÷ (Completed + Returned lines), Easy Ship orders of 4 Apr to 19 Jun |
| **Trend months** | 1 April to 27 June; 31 March and 28-29 June are incomplete days |

---

## Repository structure

```
.
├── README.md
├── UrbanThread_Dashboard.pbix
├── UrbanThread_Dashboard_pages.pdf
├── UrbanThread_Sales_Summary.xlsx
├── UrbanThread_Case_Study.pdf
├── UrbanThread_Answers_for_Priya.docx / .pdf
├── sql/
│   ├── 01_audit.sql
│   ├── 02_cleaning.sql
│   └── 03_analysis.sql
├── documentation/
│   ├── Issue_Log.xlsx
│   ├── Assumptions_and_Notes.docx
│   ├── Questions_for_Client.docx
│   ├── Key_Numbers.xlsx
│   └── Dashboard_Reconciliation.xlsx
└── screenshots/
    ├── 01_Executive_Summary.png
    ├── 02_Products_Regions.png
    ├── 03_Trends.png
    └── 04_Data_Model.png
```

## Reproduce it

1. Download the **Amazon Sale Report** CSV from Kaggle (not included in this repository; check the dataset's licence).
2. In PostgreSQL create a database, and then run `sql/01_setup`.
3. Run `sql/01_audit.sql` (read-only checks), then `sql/02_cleaning.sql` (builds `clean.sales`), then `sql/03_analysis.sql`.
4. Open the Excel workbook or the Power BI file; both read the cleaned export of `clean.sales`.

Each query carries a comment block (what it checks, why, and the finding), and every cleaning rule points to an Issue Log ID.

## Limitations

- **Net revenue is not profit:** the export has no costs.
- **Cancelled value is a minimum:** 41% of cancelled lines have no amount.
- **Returns on Amazon-shipped orders are not in the data.**
- **The last two days are incomplete** (orders still pending), and 31 March is a partial day.
- **No customer ID, listing dates or stock levels:** no customer analysis, and low-selling styles are not called "failing".
- **Causes are not in the data.** Open questions for the client are listed in `documentation/Questions_for_Client.docx`.

## Skills shown

SQL (CTEs, window functions, joins, `FILTER`, mapping tables), data auditing and cleaning with a documented trail, Excel (Power Query, pivot tables, calculated fields, reconciliation checks), Power BI (star schema, DAX with `CALCULATE` and `KEEPFILTERS`, slicers, design), and plain-English reporting.

## About

Built by **Suman Aswal** · Open to freelance data analysis and dashboard work.
