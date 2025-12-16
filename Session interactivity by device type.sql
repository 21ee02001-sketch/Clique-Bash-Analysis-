##  Session interactivity by device type
SELECT 
    s.device_type,
    COUNT(DISTINCT s.session_id) as total_sessions,
    COUNT(pv.view_id) as total_page_views,
    ROUND(CAST(COUNT(pv.view_id) AS FLOAT) / COUNT(DISTINCT s.session_id), 2) as avg_pages_per_session,
    ROUND(AVG(pv.time_spent_seconds), 1) as avg_time_per_page_seconds
FROM sessions s
LEFT JOIN page_views pv ON s.session_id = pv.session_id
GROUP BY s.device_type
ORDER BY total_sessions DESC;	