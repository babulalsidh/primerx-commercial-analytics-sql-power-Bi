with first_positive as (
    select hcp_id,
           min(str_to_date(Alert_Date,'%d-%m-%Y')) as first_positive_alert
    from Alerts
    where Lab_Result = 'Positive'
    group by hcp_id
),
hcp_lift as (
    select
        fp.hcp_id,
        sum(case when s.Drug_ID = 'DRG001'
                  and str_to_date(s.Prescription_Date,'%d-%m-%Y')
                      between date_sub(fp.first_positive_alert, interval 90 day)
                      and date_sub(fp.first_positive_alert, interval 1 day)
                 then s.Prescription_Volume else 0 end) as Pre_Volume,
        sum(case when s.Drug_ID = 'DRG001'
                  and str_to_date(s.Prescription_Date,'%d-%m-%Y')
                      between fp.first_positive_alert
                      and date_add(fp.first_positive_alert, interval 90 day)
                 then s.Prescription_Volume else 0 end) as Post_Volume
    from first_positive fp
    left join Sales s on fp.hcp_id = s.hcp_id
    group by fp.hcp_id
)
select
    hcp_id, Pre_Volume, Post_Volume,
    round(((Post_Volume - Pre_Volume) * 100.0) / nullif(Pre_Volume, 0), 2) as Lift_Percent
from hcp_lift
where Pre_Volume > 0          
order by Lift_Percent desc
limit 10;