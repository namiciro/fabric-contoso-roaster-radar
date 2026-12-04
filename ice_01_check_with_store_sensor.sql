-- 気象庁のデータを取りに行く前に、店舗の外気温センサー（電力データの outdoor_temp_c）で
-- 「気温とアイスの比率に関係があるか」を確かめる
-- 実行する場所：SQL 分析エンドポイント
-- 結果：日平均の外気温 20〜22℃ の帯でアイスの比率が 53% になり、ホットを逆転
WITH d AS (
    SELECT o.store_id, CAST(o.order_datetime AS date) AS dt,
           SUM(CASE WHEN p.serving_temp = N'アイス' THEN ol.quantity ELSE 0 END) AS ice,
           SUM(CASE WHEN p.serving_temp = N'ホット' THEN ol.quantity ELSE 0 END) AS hot
    FROM dbo.order_lines ol
    JOIN dbo.orders o   ON ol.order_id = o.order_id
    JOIN dbo.products p ON ol.product_id = p.product_id
    WHERE o.channel = N'店舗' AND o.order_status <> N'キャンセル'
      AND p.serving_temp IN (N'アイス', N'ホット')
    GROUP BY o.store_id, CAST(o.order_datetime AS date)
), w AS (
    -- センサーの値には飛び値が混じるため、最高ではなく日平均を使う
    SELECT site_id, CAST(timestamp AS date) AS dt, AVG(outdoor_temp_c) AS tavg
    FROM dbo.energy_usage_30min
    GROUP BY site_id, CAST(timestamp AS date)
)
SELECT FLOOR(w.tavg / 2) * 2 AS temp_band,
       COUNT(*) AS store_days,
       SUM(d.ice) AS ice, SUM(d.hot) AS hot,
       ROUND(SUM(d.ice) * 1.0 / NULLIF(SUM(d.ice + d.hot), 0), 3) AS ice_ratio
FROM d JOIN w ON d.store_id = w.site_id AND d.dt = w.dt
GROUP BY FLOOR(w.tavg / 2) * 2
ORDER BY temp_band;

-- 店舗と気象庁の観測所の対応（12地点。東京の4店舗・大阪の2店舗は同じ観測所）
SELECT store_id, store_name, prefecture, area_type,
       jma_station_name, jma_prec_no, jma_block_no, open_date, close_date
FROM dbo.stores
WHERE store_type = N'直営店'
ORDER BY store_id;
