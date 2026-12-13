
SELECT
    s.Drug_Name,
    s.Drug_ID,
    SUM(s.Prescription_Volume) AS Total_Prescription_Volume
FROM sales s
WHERE s.Drug_ID <> 'DRG001'
AND s.HCP_ID IN (
    SELECT HCP_ID
    FROM (
        SELECT HCP_ID
        FROM alerts
        GROUP BY HCP_ID
        ORDER BY COUNT(*) DESC
        LIMIT 10
    ) t
)
GROUP BY s.Drug_Name, s.Drug_ID
ORDER BY Total_Prescription_Volume DESC
LIMIT 1;