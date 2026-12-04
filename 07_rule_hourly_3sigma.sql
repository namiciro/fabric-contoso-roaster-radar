-- ルール：フルに稼働した時間（稼働50分以上）の1時間平均が、6/8〜7/7 の1時間平均の「平均 + 3σ」を超えたら通知
-- 結果：しきい値 220.03℃、最初に超えたのは 7/8 の7時台（8:00 に通知できる）。6/8〜7/7 の誤報なし
-- DATETRUNC が使えない場合は DATEADD(hour, DATEDIFF(hour, '2000-01-01', timestamp), '2000-01-01') に置き換える
WITH h AS (
    SELECT DATETRUNC(hour, timestamp) AS hr,
           AVG(temperature_c) AS t,
           COUNT(*) AS n
    FROM dbo.sensor_readings
    WHERE equipment_id = 'RST-02' AND status = 'RUN'
      AND timestamp >= '2026-06-08' AND timestamp < '2026-07-22'
    GROUP BY DATETRUNC(hour, timestamp)
), full_h AS (
    SELECT * FROM h WHERE n >= 50
), base AS (
    SELECT AVG(t) AS m, STDEV(t) AS s
    FROM full_h
    WHERE hr < '2026-07-08'
)
SELECT CAST(f.hr AS date)        AS day,
       MIN(f.hr)                 AS first_hit,
       COUNT(*)                  AS hours_over,
       ROUND(MAX(f.t), 1)        AS max_hourly_avg,
       ROUND(MAX(b.m + 3 * b.s), 2) AS threshold
FROM full_h f CROSS JOIN base b
WHERE f.t > b.m + 3 * b.s
GROUP BY CAST(f.hr AS date)
ORDER BY day;

-- 7/7〜7/9 の1時間ごとの温度（目で確かめる用）
SELECT DATETRUNC(hour, timestamp) AS hr,
       ROUND(AVG(temperature_c), 1) AS avg_temp,
       ROUND(MAX(temperature_c), 1) AS max_temp,
       COUNT(*) AS run_minutes
FROM dbo.sensor_readings
WHERE equipment_id = 'RST-02' AND status = 'RUN'
  AND timestamp >= '2026-07-07' AND timestamp < '2026-07-10'
GROUP BY DATETRUNC(hour, timestamp)
ORDER BY hr;
