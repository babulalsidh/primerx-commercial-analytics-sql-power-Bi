SELECT * FROM primerx_case_study.sales;
SELECT HCP_ID, SUM(Prescription_Volume) AS Total_Prescription_Volume
FROM sales
WHERE HCP_ID IN ( SELECT DISTINCT HCP_ID FROM alerts 
)
GROUP BY HCP_ID
ORDER BY Total_Prescription_Volume DESC
LIMIT 10;