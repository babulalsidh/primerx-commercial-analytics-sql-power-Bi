SELECT
    a.HCP_ID,
    COUNT(*) AS Positive_Alerts
FROM alerts a
WHERE a.Lab_Result = 'Positive'
AND a.HCP_ID IN (

    SELECT f.HCP_ID
    FROM first_positive_alert f
    LEFT JOIN sales s
        ON f.HCP_ID = s.HCP_ID
        AND s.Prescription_Date BETWEEN
            f.first_alert_date
            AND DATE_ADD(f.first_alert_date, INTERVAL 30 DAY)
    WHERE s.HCP_ID IS NULL

)
GROUP BY a.HCP_ID
ORDER BY Positive_Alerts DESC
LIMIT 10;

