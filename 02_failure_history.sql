-- RST-02（焙煎機2号機）の故障・保全の記録
-- 2025-11-21 にも同じ熱電対の不具合があり、端子の締め直しだけで済ませていた
SELECT occurred_at, recovered_at, event_type, detected_by, failure_mode,
       symptom, root_cause, action_taken, production_impact,
       downtime_minutes, repair_cost_jpy
FROM dbo.failure_history
WHERE equipment_id = 'RST-02'
ORDER BY occurred_at;
