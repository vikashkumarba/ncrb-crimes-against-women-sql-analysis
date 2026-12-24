# NCRB 2015: District/Area-wise Crimes Against Women — SQL Analysis

**Prepared by:** Vikash Kumar  
**Project type:** India Social Issue Analysis  
**Tools:** Microsoft SQL Server / SQL Server Management Studio (SSMS)

## 1. Project overview

This project analyzes reported crimes against women across Indian states, Union Territories, and district/area records in **2015**, using NCRB data. The aim is to summarize reported case counts, compare administrative areas and crime categories, identify concentrations in the reported data, and demonstrate SQL analysis and data-quality techniques.

**Official data source:** [District/Area-wise Crimes Committed Against Women During 2015 — Open Government Data (OGD) Platform India](https://www.data.gov.in/resource/district-area-wise-crimes-committed-against-women-during-2015)  
**Source agency:** National Crime Records Bureau (NCRB), Ministry of Home Affairs, Government of India.

## 2. Data provenance and cleaning

| Stage | Dataset/table | Rows | Columns | Notes |
|---|---|---:|---:|---|
| Raw source CSV | `District-wise_Crimes_committed_against_Women_2015_1.csv` | 853 | 19 | Includes 816 area records, 36 state/UT subtotal rows, and one footer/source row |
| Imported SQL analysis table | `dbo.NCRB_Analysis` | 816 | 20 | Subtotals/footer excluded; `Dominant_Crime_Type` derived |
| Intermediate cleaned table | `NCRB_Cleaned` | 816 | 7 | Intermediate analysis/cleaning output |
| Final cleaned table | `NCRB_Cleaned_Final` | 816 | 20 | Retains all 816 analysis records and all 20 columns |

- Fifteen crime-count fields were initially stored as `NVARCHAR` in the imported analysis table and converted to `INT` using `TRY_CONVERT` in the final typed table.
- `Year` was already an `INT` field.
- Final validation found **0 records with NULL** in the fifteen numeric crime-count fields.
- **0 area records were removed** between `NCRB_Analysis` and `NCRB_Cleaned_Final`.
- The 37 excluded raw-source rows are subtotal/footer records, **not** records removed during SQL table cleaning. Avoid summing subtotal rows alongside district/area records because this would double-count.
- A corrected numeric comparison for `Rape > Total_Crimes_against_Women` returned **0 inconsistent records**, according to the project documentation.

## 3. Project KPIs

### National totals · Q19–Q22

The two images pair SQL excerpts with figures from the project report. They are report summaries, not live SSMS captures.

![Four queries covering total reported crimes and three selected categories](./national-totals.jpg)


| Metric | Value |
|---|---:|
| Area-level records | 816 |
| States/UTs represented | 36 |
| Reporting year | 2015 |
| Total reported crimes against women | 327,394 |
| Reported rape cases | 34,651 |
| Reported dowry deaths | 7,634 |
| Reported cruelty by husband/relatives cases | 113,403 |
| Average reported crimes per area-level record | 401.22 |
| Area-level records reporting zero total crimes | 27 |
| Area-level records with over 500 total crimes | 224 |

These values are from the 816-row analysis dataset and associated SSMS results, not from summing the raw CSV's subtotal rows.

## 4. Selected findings

### State totals · Q31

Uttar Pradesh recorded 2,309 more cases than West Bengal. The share column divides each state total by 327,394 and rounds to two decimal places.

![Top five states by reported cases, with the SQL ranking query](./state-ranking.jpg)


- **Total reported crimes:** Uttar Pradesh (35,527), West Bengal (33,218), Maharashtra (31,126), Rajasthan (28,165), Madhya Pradesh (24,135).
- **Reported rape cases:** Madhya Pradesh (4,391), Maharashtra (4,144), Rajasthan (3,644).
- **Reported cruelty by husband/relatives:** West Bengal (20,163), Rajasthan (14,383), Assam (11,225).
- **Reported dowry deaths:** Uttar Pradesh (2,335), Bihar (1,154).
- **Reported kidnapping/abduction:** Uttar Pradesh (10,135), Bihar (5,158), Maharashtra (5,096).

**Interpretation caution:** These are *absolute reported case counts*, not population-adjusted crime rates or direct measures of personal safety. Reporting practices, population size, classification and administrative coverage can influence comparisons. The dataset covers one year, so it does not support claims about multi-year trends or causation.

## 5. SQL methods and analytical coverage

The SQL script contains **Q1–Q60**, covering dataset exploration, auditing and cleaning, KPIs, univariate analysis, bivariate analysis, multivariate analysis, `GROUP BY`, `HAVING`, subqueries, CTEs, views, and window functions. It includes a corrected numeric validation query and a separate batch (`GO`) for `CREATE VIEW`.

The project report is organized into 12 sections: Executive Summary; Social Issue & Background; Dataset Source & Description; End User & Guiding Question; Data Audit & Cleaning; SQL Methodology; KPI Analysis; Univariate Analysis; Bivariate Analysis; Multivariate Analysis; Key Insights & Recommendations; and Limitations & Conclusion.

## 6. Project files

- [SQL script](VikashKumar_SQLL2_India.sql)
- [Analysis report](VikashKumar_SQLL2_India_Report.docx)
- [National totals illustration](./national-totals.jpg) and [state ranking illustration](./state-ranking.jpg).

## 7. Running the SQL project in SSMS

1. Open **SQL Server Management Studio** and connect to your SQL Server instance.
2. Select the intended project database. **Do not run the script against an unrelated database.**
3. Open `VikashKumar_SQLL2_India.sql` and read its setup notes.
4. If `dbo.NCRB_Analysis` already exists with the verified 816 records, do **not** reimport the CSV. Otherwise, import `a prepared 816-row CSV matching the setup schema (required separately)` using SSMS Import Flat File or the script's optional load instructions; adjust the file path and permissions as needed.
5. Verify row count and schema before running Q1–Q60. Review any `CREATE TABLE` / `CREATE VIEW` statements before re-running in an existing database.
6. Compare Q19–Q22 and Q31 with the report figures above.

## 8. Limitations and responsible use

- Only **2015** is covered; no year-over-year trend can be inferred.
- District/area records are administrative units and are not equally populated.
- Counts represent **reported and recorded cases** and may not represent all incidents.
- Categories and totals should be interpreted according to NCRB's definitions; do not assume all categories are mutually exclusive without checking the source methodology.
- This project is an educational SQL analysis, not a ranking of the safety of residents or a causal assessment of policies.

