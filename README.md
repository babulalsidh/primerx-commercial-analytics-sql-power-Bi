# PrimeRx Commercial Analytics Case Study — Nexavir (DRG001)

Alert-to-Treatment Flow & Commercial Opportunity Analysis (ProcDNA Case Study 2026–27

## Project Overview & Main Motive

PrimeRx is a pharmaceutical company operating across the U.S. healthcare landscape with its flagship therapy **Nexavir (`DRG001`)**. Diagnostic lab alerts indicate patients who may need treatment, yet many alerted Healthcare Professionals (HCPs) either delay prescribing or prescribe competing drugs (`Rivalex DRG002`, `Omniphar DRG003`, `Celudrin DRG004`).

- **Built for:** Commercial Leadership, Brand & Marketing Teams, Sales Operations, and National Field Force Planning (40 sales representatives).
- **Problem solved:** Connects diagnostic lab-alert signals with doctor-level prescription activity and hospital/account mappings to uncover missed conversions, competitor leakage, underperforming accounts, and high-return outreach segments.
- **Main goal:** Convert raw alert, sales, and affiliation tables into a prioritized commercial action plan and quarterly sales-rep call allocation.


## Datasets & Data Quality Checks

All three relational datasets span 18 months (**July 2023 – December 2024**) and join on `HCP_ID`:

| Dataset | File | Rows | Key Columns | Purpose |
| :--- | :--- | :---: | :--- | :--- |
| Alerts | `Alerts.csv` | 9,537 | `Alert_ID`, `Alert_Date`, `HCP_ID`, `Lab_Result` | Doctor-level lab alerts (`Positive` / `Negative`) across 220 unique HCPs |
| Sales | `sales.csv` | 5,917 | `Prescription_ID`, `Prescription_Date`, `HCP_ID`, `Drug_Name`, `Drug_ID`, `Prescription_Volume` | Prescription volume across `DRG001`–`DRG004` for 177 unique HCPs |
| Affiliation | `affiliation.csv` | 216 | `HCP_ID`, `Account_ID`, `Account_Name` | Maps 216 unique HCPs to hospitals, clinics, and health systems |

- **Integrity checks:** Zero missing values and zero duplicate primary keys across `Alert_ID`, `Prescription_ID`, and `HCP_ID` (Affiliation).
- **Category whitelist checks:** `Lab_Result` contains only `Positive` and `Negative`; `Drug_ID` maps consistently to `DRG001` = Nexavir (53.8% overall share), `DRG002` = Rivalex (20.9%), `DRG003` = Omniphar (15.1%), and `DRG004` = Celudrin (10.3%).

## Tools, Technologies & Dashboards
**SQL (MySQL):** 11 analytical scripts (`Q1A.sql`–`Q6B.sql`) using joins, CTEs (`WITH`), date-window filters (`STR_TO_DATE`, `DATE_ADD`), `CASE` aggregations, `NULLIF` safe ratios, and Top-10 rankings.
- **Python:** `Pandas`, `NumPy`, and `Matplotlib` for schema checks, 30-day and ±90-day windows, lift segmentation, and trend/share visuals.
- **Microsoft Excel:** `PrimeRx Datasets.xlsx`, `funnel chart.xlsx`, and `graph.xlsx` for source data and chart staging.
- **Power BI:** `funnel powerbi.pbix` (Positive-Alert Conversion Funnel: `214 → 198 → 68`) and `graph powerBI.pbix` (Account Size vs. Rx per Active Doctor scatter plot).
- **Reports & Decks:** `Problem Statement.pptx`, `PrimeRx_Case_St.pptx`, and `uploaded solution.pdf`.

## End-to-End Solution & Key Findings (Q1–Q7)

| Question | Focus | Key Verified Findings |
| :--- | :--- | :--- |
| **Q1** (`Q1A.sql`, `Q1B.sql`) | Most active HCPs (Alerts universe) | Top by alerts: `HCP041` (200), `HCP011` (198), `HCP019` (190). Top by Rx volume: `HCP185` (2,900), `HCP062` (2,380), `HCP019` (2,277). |
| **Q2** (`Q2A.sql`, `Q2B.sql`) | Positive alerts with no Rx in 30 days | Funnel: `214` HCPs (≥1 positive alert) → `198` (multiple positive) → `68` (multiple positive, zero Rx in 30 days = 31.8%). Top gap HCPs: `HCP041` (127), `HCP011` (123), `HCP021` (116). |
| **Q3** (`Q3A.sql`, `Q3B.sql`) | Competitor leakage among Top 10 alert HCPs | `HCP020` has 74.56% competitor share (25.44% `DRG001`); `HCP041`, `HCP011`, `HCP021`, `HCP007` have 0 Rx. Top competitor: **Rivalex (`DRG002`)** with 1,470 volume (vs. Celudrin 1,130, Omniphar 1,063). |
| **Q4** (`Q4.sql`, `Q4B.sql`) | Hospital conversion ratio (`DRG001 Rx / Alerts`) | Lowest conversion among high-alert accounts: `ACC001` Northside (3,296 alerts, 385 Rx, `0.12`), `ACC003` Riverside (1,195 alerts, 159 Rx, `0.13`), `ACC002` Eastview (2,350 alerts, 373 Rx, `0.16`). |
| **Q5** (`Q5A.sql` + Power BI) | Account Rx efficiency (Rx per active doctor) | Large under-indexed accounts: `ACC003` (24 doctors, 15 active, `329.80` Rx/active) and `ACC004` (17 doctors, 13 active, `415.54` Rx/active). Small low-output: `ACC022` (`0`), `ACC017` (`59.00`). |
| **Q6** (`Q6A.sql`, `Q6B.sql`) | ±90-day pre/post first positive alert lift | Top lift: `HCP040` (`+1,687.50%`, 8 → 143), `HCP050` (`+970.00%`, 10 → 107), `HCP006` (`+678.13%`, 32 → 249). Segments (214 HCPs): **New Starters** = 64 (0 to avg 147 units = 9,414 incremental units), **Growers** = 25 (avg lift `+322.75%`), **Non-Responders** = 125 (avg lift `−25.1%`). |
| **Q7** (Field Force Plan) | Quarterly call allocation (40 reps) | Total capacity: `40 reps × 8 calls/day × 20 days/month × 3 months = 19,200 calls`. Split across the three segments as `15%` (2,880 calls / 6 reps), `35%` (6,720 calls / 14 reps), and `50%` (9,600 calls / 20 reps). |


## Sample SQL Query (`Q3A.sql`)

```sql
SELECT
    t.HCP_ID,
    SUM(COALESCE(s.Prescription_Volume, 0)) AS Total_Prescription_Volume,
    SUM(CASE WHEN s.Drug_ID = 'DRG001' THEN s.Prescription_Volume ELSE 0 END) AS Our_Drug_Volume,
    SUM(CASE WHEN s.Drug_ID <> 'DRG001' THEN s.Prescription_Volume ELSE 0 END) AS Competitor_Volume,
    ROUND(
        100 * SUM(CASE WHEN s.Drug_ID = 'DRG001' THEN s.Prescription_Volume ELSE 0 END)
        / NULLIF(SUM(s.Prescription_Volume), 0),
        2
    ) AS Our_Drug_Share,
    ROUND(
        100 * SUM(CASE WHEN s.Drug_ID <> 'DRG001' THEN s.Prescription_Volume ELSE 0 END)
        / NULLIF(SUM(s.Prescription_Volume), 0),
        2
    ) AS Competitor_Share
FROM (
    SELECT HCP_ID, COUNT(*) AS Total_Alerts
    FROM alerts
    GROUP BY HCP_ID
    ORDER BY Total_Alerts DESC
    LIMIT 10
) t
LEFT JOIN sales s
    ON t.HCP_ID = s.HCP_ID
GROUP BY t.HCP_ID
ORDER BY t.Total_Alerts DESC;
