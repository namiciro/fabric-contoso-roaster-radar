-- 回収対象ロットの概要（期間・ロット数・製造数・焙煎度のずれ・未測定の数）
SELECT MIN(production_date) AS first_date,
       MAX(production_date) AS last_date,
       COUNT(*)             AS lots,
       SUM(produced_qty)    AS produced_qty,
       AVG(roast_color_agtron - roast_spec_min) AS avg_gap_from_spec_min,
       SUM(CASE WHEN roast_color_agtron IS NULL THEN 1 ELSE 0 END) AS not_measured
FROM dbo.production_lots
WHERE hold_status = N'回収・交換対象';

-- 7月前後の RST-02 のロット（規格外なのに検査が合格になっていないか）
SELECT production_date, lot_id, product_id, shift,
       roast_color_agtron, roast_spec_min, roast_spec_max,
       CASE WHEN roast_color_agtron < roast_spec_min THEN N'規格外' END AS judge,
       qc_result, hold_status, produced_qty
FROM dbo.production_lots
WHERE equipment_id = 'RST-02'
  AND production_date BETWEEN '2026-07-01' AND '2026-07-25'
ORDER BY production_date, lot_id;
