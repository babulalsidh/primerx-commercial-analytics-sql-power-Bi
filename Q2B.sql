
SELECT COUNT(DISTINCT hcp_id) AS stage1_at_least_one_positive
FROM Alerts
WHERE Lab_Result = 'Positive';


SELECT COUNT(*) AS stage2_multiple_positive
FROM (
    SELECT hcp_id
    FROM Alerts
    WHERE Lab_Result = 'Positive'
    GROUP BY hcp_id
    HAVING COUNT(*) > 1
) t;


WITH first_positive AS (
    SELECT hcp_id,
           MIN(STR_TO_DATE(Alert_Date,'%d-%m-%Y')) AS first_positive_alert
    FROM Alerts
    WHERE Lab_Result = 'Positive'
    GROUP BY hcp_id
),
no_rx_hcp AS (
    SELECT fp.hcp_id
    FROM first_positive fp
    LEFT JOIN Sales s
        ON fp.hcp_id = s.hcp_id
       AND STR_TO_DATE(s.Prescription_Date,'%d-%m-%Y')
           BETWEEN fp.first_positive_alert
           AND DATE_ADD(fp.first_positive_alert, INTERVAL 30 DAY)
    GROUP BY fp.hcp_id
    HAVING COUNT(s.Prescription_ID) = 0
)
SELECT COUNT(*) AS stage3_multiple_positive_zero_rx
FROM (
    SELECT a.hcp_id
    FROM Alerts a
    JOIN no_rx_hcp n
        ON a.hcp_id = n.hcp_id
    WHERE a.Lab_Result = 'Positive'
    GROUP BY a.hcp_id
    HAVING COUNT(*) > 1
) x;