SELECT 
    u.user_id,
    u.username,
    COUNT(DISTINCT s.session_id) as total_sessions,
    COUNT(DISTINCT pv.view_id) as total_page_views,
    COUNT(DISTINCT p.purchase_id) as total_purchases,
    ROUND(
        (COUNT(DISTINCT s.session_id) * 1.0 + 
         COUNT(DISTINCT pv.view_id) * 0.5 + 
         COUNT(DISTINCT p.purchase_id) * 3.0),
        2
    ) as engagement_score
FROM users u
LEFT JOIN sessions s ON u.user_id = s.user_id
LEFT JOIN page_views pv ON s.session_id = pv.session_id
LEFT JOIN purchases p ON u.user_id = p.user_id
GROUP BY u.user_id, u.username
ORDER BY engagement_score DESC;
