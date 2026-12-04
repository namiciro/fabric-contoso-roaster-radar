-- ルール：直近10分の平均温度が、6/8〜7/7 の1分値の「平均 + 3σ」を超えたら通知
-- 結果：しきい値 231.2℃、最初に超えたのは 7/13 20:11（苦情と同じ日）。誤報なし
-- 1分値は細かく上下し、立ち上がり・休憩前後の低い値も含むため σ が大きくなる
WITH base AS (
    SELECT AVG(temperature_c) AS m, STDEV(temperature_c) AS s
    FROM dbo.sensor_readings
    WHERE equipment_id = 'RST-02' AND status = 'RUN'
      AND timestamp >= '2026-06-08' AND timestamp < '2026-07-08'
), x AS (
    SELECT timestamp, temperature_c,
           AVG(temperature_c) OVER (ORDER BY timestamp ROWS BETWEEN 9 PRECEDING AND CURRENT ROW) AS avg10
    FROM dbo.sensor_readings
    WHERE equipment_id = 'RST-02' AND status = 'RUN'
      AND timestamp >= '2026-06-08' AND timestamp < '2026-07-22'
)
SELECT CAST(x.timestamp AS date) AS day,
       MIN(x.timestamp)          AS first_hit,
       COUNT(*)                  AS minutes_over,
       ROUND(MAX(x.avg10), 1)    AS max_avg10,
       ROUND(MAX(b.m + 3 * b.s), 1) AS threshold
FROM x CROSS JOIN base b
WHERE x.avg10 > b.m + 3 * b.s
GROUP BY CAST(x.timestamp AS date)
ORDER BY day;
