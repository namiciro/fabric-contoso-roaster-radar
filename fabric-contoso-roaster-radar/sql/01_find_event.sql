-- ロットにつないだ問い合わせを「製造月 × 設備 × ロットの状態」で集計する
-- 1行だけ桁の違う行（2026-07 / RST-02 / 回収・交換対象）が、調べる出来事の候補になる
SELECT FORMAT(l.production_date, 'yyyy-MM') AS production_month,
       l.equipment_id,
       l.hold_status,
       COUNT(DISTINCT k.inquiry_id) AS inquiries,
       COUNT(DISTINCT l.lot_id)     AS lots
FROM dbo.inquiry_lot_links k
JOIN dbo.production_lots l ON k.linked_lot = l.lot_id
GROUP BY FORMAT(l.production_date, 'yyyy-MM'), l.equipment_id, l.hold_status
ORDER BY inquiries DESC;

-- 異変レーダーが 7月の RST-02 で拾った外れ値
SELECT date, metric, value, base_mean, z
FROM dbo.radar_anomalies
WHERE dim = 'RST-02' AND date BETWEEN '2026-07-01' AND '2026-07-31'
ORDER BY date;
