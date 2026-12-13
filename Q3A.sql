SELECT
    t.HCP_ID,
    
    SUM(COALESCE(s.Prescription_Volume,0)) AS Total_Prescription_Volume,

    SUM(
        CASE
            WHEN s.Drug_ID = 'DRG001'
            THEN s.Prescription_Volume
            ELSE 0
        END
    ) AS Our_Drug_Volume,

    SUM(
        CASE
            WHEN s.Drug_ID <> 'DRG001'
            THEN s.Prescription_Volume
            ELSE 0
        END
    ) AS Competitor_Volume,

    ROUND(
        100 * SUM(
            CASE
                WHEN s.Drug_ID = 'DRG001'
                THEN s.Prescription_Volume
                ELSE 0
            END
        ) / NULLIF(SUM(s.Prescription_Volume),0),
        2
    ) AS Our_Drug_Share,

    ROUND(
        100 * SUM(
            CASE
                WHEN s.Drug_ID <> 'DRG001'
                THEN s.Prescription_Volume
                ELSE 0
            END
        ) / NULLIF(SUM(s.Prescription_Volume),0),
        2
    ) AS Competitor_Share

FROM
(
    SELECT
        HCP_ID,
        COUNT(*) AS Total_Alerts
    FROM alerts
    GROUP BY HCP_ID
    ORDER BY Total_Alerts DESC
    LIMIT 10
) t

LEFT JOIN sales s
ON t.HCP_ID = s.HCP_ID

GROUP BY t.HCP_ID
ORDER BY t.Total_Alerts DESC;