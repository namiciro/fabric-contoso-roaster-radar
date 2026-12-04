-- 地域差の正体：最高気温24℃以上の日の割合（ice_weather.ipynb の実行後）
-- 実行する場所：SQL 分析エンドポイント
-- 結果：札幌 27.8% 〜 那覇 66.8%。どの地点も「アイスの比率 ≒ この割合 ＋5〜7ポイント」
SELECT station,
       COUNT(*) AS days,
       SUM(CASE WHEN tmax >= 24 THEN 1 ELSE 0 END) AS days_over_24,
       ROUND(100.0 * SUM(CASE WHEN tmax >= 24 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_over_24
FROM dbo.jma_daily
WHERE date BETWEEN '2024-11-01' AND '2026-10-31'
GROUP BY station
ORDER BY pct_over_24;

-- 店舗ごとの「アイスがホットに勝つ気温」（ノートブックで作ったテーブル）
-- 結果：最高気温で 23.2℃（札幌）〜 24.2℃（丸の内）
SELECT store_id, store_name, area_type, station, days, ice_ratio, cross_tmax, cross_tavg
FROM dbo.ice_crossover_by_store
ORDER BY cross_tmax;
