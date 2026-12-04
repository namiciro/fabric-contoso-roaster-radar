-- 週の開始日（月曜）は DATEADD(day, -(DATEPART(weekday, x) + 5) % 7, x) で求めている

-- 焙煎度（Agtron）の規格の中心からのずれ：RST-01 と RST-02 の比較
-- 小さいほど深煎り。RST-02 は 7/6 の週に -5.94、7/13 の週に -8.95
SELECT DATEADD(day, -(DATEPART(weekday, production_date) + 5) % 7, production_date) AS week_start,
       equipment_id,
       ROUND(AVG(roast_color_agtron - (roast_spec_min + roast_spec_max) / 2.0), 2) AS gap_from_center,
       COUNT(roast_color_agtron) AS measured
FROM dbo.production_lots
WHERE equipment_id IN ('RST-01', 'RST-02')
  AND production_date BETWEEN '2026-06-01' AND '2026-08-31'
GROUP BY DATEADD(day, -(DATEPART(weekday, production_date) + 5) % 7, production_date), equipment_id
ORDER BY week_start, equipment_id;

-- 稼働中の平均温度：RST-01 と RST-02 の比較
SELECT DATEADD(day, -(DATEPART(weekday, date) + 5) % 7, date) AS week_start,
       dim AS equipment_id,
       ROUND(AVG(value), 2) AS avg_temp
FROM dbo.gold_daily_kpi
WHERE metric = N'稼働中の平均温度' AND dim IN ('RST-01', 'RST-02')
  AND date >= '2026-06-01'
GROUP BY DATEADD(day, -(DATEPART(weekday, date) + 5) % 7, date), dim
ORDER BY week_start, equipment_id;

-- 温度以外のセンサー値（電流・圧力・回転数・振動）に変化はあったか
SELECT DATEADD(day, -(DATEPART(weekday, timestamp) + 5) % 7, CAST(timestamp AS date)) AS week_start,
       ROUND(AVG(temperature_c), 1)  AS temp,
       ROUND(AVG(current_a), 2)      AS current_a,
       ROUND(AVG(pressure_kpa), 1)   AS pressure_kpa,
       ROUND(AVG(speed_rpm), 1)      AS speed_rpm,
       ROUND(AVG(vibration_mm_s), 3) AS vibration
FROM dbo.sensor_readings
WHERE equipment_id = 'RST-02' AND status = 'RUN'
  AND timestamp BETWEEN '2026-06-01' AND '2026-08-31'
GROUP BY DATEADD(day, -(DATEPART(weekday, timestamp) + 5) % 7, CAST(timestamp AS date))
ORDER BY week_start;

-- 熊谷工場（F01）のガス使用量
SELECT DATEADD(day, -(DATEPART(weekday, date) + 5) % 7, date) AS week_start,
       ROUND(SUM(value), 1) AS gas_m3
FROM dbo.gold_daily_kpi
WHERE metric = N'ガス（m3）' AND dim = 'F01'
  AND date BETWEEN '2026-05-01' AND '2026-08-31'
GROUP BY DATEADD(day, -(DATEPART(weekday, date) + 5) % 7, date)
ORDER BY week_start;
