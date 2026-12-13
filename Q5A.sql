SELECT
    af.Account_ID,

    COUNT(DISTINCT af.HCP_ID) AS affiliated_doctors,

    COUNT(
        DISTINCT CASE
            WHEN s.Drug_ID = 'DRG001'
            THEN s.HCP_ID
        END
    ) AS active_doctors,

    SUM(
        CASE
            WHEN s.Drug_ID = 'DRG001'
            THEN s.Prescription_Volume
        END
    ) AS our_drug_volume,

    ROUND(
        SUM(
            CASE
                WHEN s.Drug_ID = 'DRG001'
                THEN s.Prescription_Volume
            END
        ) 
        /
        NULLIF(
            COUNT(
                DISTINCT CASE
                    WHEN s.Drug_ID = 'DRG001'
                    THEN s.HCP_ID
                END
            ),
            0),
            2) AS rx_per_active_doctor

FROM affiliation af

LEFT JOIN sales s
    ON af.HCP_ID = s.HCP_ID

GROUP BY af.Account_ID

ORDER BY rx_per_active_doctor ASC

LIMIT 10;