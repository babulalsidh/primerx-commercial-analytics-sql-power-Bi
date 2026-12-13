SELECT * FROM primerx_case_study.alerts;
SELECT HCP_ID, COUNT(*) AS total_alerts
FROM alerts
GROUP BY HCP_ID
ORDER BY total_alerts DESC 
LIMIT 10;