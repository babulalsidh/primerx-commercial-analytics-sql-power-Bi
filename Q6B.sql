WITH first_positive_alert AS (
    SELECT
        HCP_ID,
        MIN(STR_TO_DATE(Alert_Date,'%d-%m-%Y')) AS first_alert_date
    FROM alerts
    WHERE Lab_Result = 'Positive'
    GROUP BY HCP_ID
),

hcp_lift AS (
    SELECT
        f.HCP_ID,

        COALESCE(
            SUM(
                CASE
                    WHEN s.Drug_ID = 'DRG001'
                    AND STR_TO_DATE(s.Prescription_Date,'%d-%m-%Y') >= DATE_SUB(f.first_alert_date, INTERVAL 90 DAY)
                    AND STR_TO_DATE(s.Prescription_Date,'%d-%m-%Y') < f.first_alert_date
                    THEN s.Prescription_Volume
                END
            ),
        0) AS pre_volume,

        COALESCE(
            SUM(
                CASE
                    WHEN s.Drug_ID = 'DRG001'
                    AND STR_TO_DATE(s.Prescription_Date,'%d-%m-%Y') > f.first_alert_date
                    AND STR_TO_DATE(s.Prescription_Date,'%d-%m-%Y') <= DATE_ADD(f.first_alert_date, INTERVAL 90 DAY)
                    THEN s.Prescription_Volume
                END
            ),
        0) AS post_volume

    FROM first_positive_alert f
    LEFT JOIN sales s
        ON f.HCP_ID = s.HCP_ID
    GROUP BY f.HCP_ID
),

classified AS (
    SELECT
        HCP_ID,
        pre_volume,
        post_volume,

        CASE
            WHEN pre_volume = 0 AND post_volume > 0
                THEN 'New Starters'

            WHEN pre_volume > 0
                 AND ((post_volume - pre_volume) * 100.0 / pre_volume) >= 20
                THEN 'Growers'

            ELSE 'Non-Responders'
        END AS segment,

        CASE
            WHEN pre_volume > 0
                THEN ((post_volume - pre_volume) * 100.0 / pre_volume)

            WHEN pre_volume = 0 AND post_volume > 0
                THEN NULL

            ELSE 0
        END AS lift_pct

    FROM hcp_lift
)

SELECT
    segment,
    COUNT(*) AS hcps,
    ROUND(AVG(lift_pct),2) AS avg_lift
FROM classified
GROUP BY segment
ORDER BY hcps DESC;