-- 損失の試算（回収分の豆の原価と、RST-02 の故障の修理費）
-- 結果：回収分の原価 9,001,030円、修理費 232,000円（2025-11 と 2026-07 の合計）
SELECT SUM(l.produced_qty * p.unit_cost) AS recalled_cost,
       (SELECT SUM(repair_cost_jpy)
        FROM dbo.failure_history
        WHERE equipment_id = 'RST-02' AND event_type = N'故障') AS repair_cost
FROM dbo.production_lots l
JOIN dbo.products p ON l.product_id = p.product_id
WHERE l.hold_status = N'回収・交換対象';

-- 日ごとの原価と累計（何日目に止めていれば、いくらで済んだか）
-- 7/8 に止めていれば 873,670円、7/13 なら 3,430,240円、実際（7/21）は 9,001,030円
SELECT l.production_date,
       SUM(l.produced_qty * p.unit_cost) AS daily_cost,
       SUM(SUM(l.produced_qty * p.unit_cost)) OVER (ORDER BY l.production_date) AS cumulative_cost
FROM dbo.production_lots l
JOIN dbo.products p ON l.product_id = p.product_id
WHERE l.hold_status = N'回収・交換対象'
GROUP BY l.production_date
ORDER BY l.production_date;
