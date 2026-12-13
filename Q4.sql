WITH alert_counts AS (
    SELECT
        af.Account_ID,
        COUNT(a.Alert_ID) AS Total_Alerts
    FROM affiliation af
    JOIN alerts a ON a.HCP_ID = af.HCP_ID
    GROUP BY af.Account_ID
),

top10_accounts AS (
    SELECT Account_ID, Total_Alerts
    FROM alert_counts
    ORDER BY Total_Alerts DESC
    LIMIT 10
),

prescription_Volume AS (
    SELECT
        af.Account_ID,
        SUM(s.Prescription_Volume) AS Our_Drug_Prescription_Count
    FROM affiliation af
    JOIN sales s ON s.HCP_ID = af.HCP_ID
    WHERE s.Drug_ID = 'DRG001'
    GROUP BY af.Account_ID
)

SELECT
    RANK() OVER (ORDER BY
        ROUND(
            COALESCE(p.Our_Drug_Prescription_Count, 0) / t.Total_Alerts
        , 2) ASC
    ) AS Rank_No,
    t.Account_ID,
    t.Total_Alerts,
    COALESCE(p.Our_Drug_Prescription_Count, 0) AS Our_Drug_Prescription_Count,
    ROUND(
        COALESCE(p.Our_Drug_Prescription_Count, 0) / t.Total_Alerts
    , 2) AS Conversion_Ratio
FROM top10_accounts t
LEFT JOIN prescription_counts p ON p.Account_ID = t.Account_ID
ORDER BY Conversion_Ratio ASC;
