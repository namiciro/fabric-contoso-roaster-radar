-- 温度・規格外ロット・検査結果・苦情を日付でそろえた時系列（2026年7月）
WITH t AS (
    SELECT date, value AS avg_temp
    FROM dbo.gold_daily_kpi
    WHERE metric = N'稼働中の平均温度' AND dim = 'RST-02'
), q AS (
    SELECT production_date AS date,
           COUNT(*) AS lots,
           SUM(CASE WHEN roast_color_agtron < roast_spec_min THEN 1 ELSE 0 END) AS out_of_spec,
           SUM(CASE WHEN qc_result = N'合格' THEN 1 ELSE 0 END) AS qc_pass,
           MIN(roast_color_agtron - roast_spec_min) AS min_gap_from_spec_min
    FROM dbo.production_lots
    WHERE equipment_id = 'RST-02'
    GROUP BY production_date
), i AS (
    SELECT CAST(k.received_at AS date) AS date,
           COUNT(DISTINCT k.inquiry_id) AS complaints
    FROM dbo.inquiry_lot_links k
    JOIN dbo.production_lots l ON k.linked_lot = l.lot_id
    WHERE l.hold_status = N'回収・交換対象'
    GROUP BY CAST(k.received_at AS date)
)
SELECT c.date, c.weekday_ja,
       ROUND(t.avg_temp, 1) AS avg_temp,
       q.lots, q.out_of_spec, q.qc_pass, q.min_gap_from_spec_min,
       i.complaints
FROM dbo.calendar c
LEFT JOIN t ON c.date = t.date
LEFT JOIN q ON c.date = q.date
LEFT JOIN i ON c.date = i.date
WHERE c.date BETWEEN '2026-07-01' AND '2026-07-31'
ORDER BY c.date;
