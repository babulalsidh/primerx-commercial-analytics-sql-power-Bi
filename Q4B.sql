SELECT
    t.Account_ID,
    t.Total_Alerts,
    COALESCE(p.Our_Drug_Prescription_Count,0) AS Our_Drug_Prescription_Count,
    ROUND(
        COALESCE(p.Our_Drug_Prescription_Count,0) / t.Total_Alerts,
        2
    ) AS Conversion_Ratio
FROM
(
    SELECT
        af.Account_ID,
        COUNT(a.Alert_ID) AS Total_Alerts
    FROM affiliation af
    JOIN alerts a
        ON af.HCP_ID = a.HCP_ID
    GROUP BY af.Account_ID
    ORDER BY Total_Alerts DESC
    LIMIT 10
) t

LEFT JOIN
(
    SELECT
        af.Account_ID,
        COUNT(s.Prescription_ID) AS Our_Drug_Prescription_Count
    FROM affiliation af
    JOIN sales s
        ON af.HCP_ID = s.HCP_ID
    WHERE s.Drug_ID = 'DRG001'
    GROUP BY af.Account_ID
) p

ON t.Account_ID = p.Account_ID

ORDER BY Conversion_Ratio ASC;