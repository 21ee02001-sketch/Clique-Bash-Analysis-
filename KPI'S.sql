SELECT 
    (SELECT COUNT(DISTINCT user_id) FROM users) as total_users,
    (SELECT COUNT(DISTINCT session_id) FROM sessions) as total_sessions,
    (SELECT COUNT(*) FROM purchases) as total_purchases,
    (SELECT ROUND(SUM(total_amount), 2) FROM purchases) as total_revenue,
    (SELECT ROUND(AVG(total_amount), 2) FROM purchases) as avg_order_value,
    ROUND(
        (SELECT COUNT(*) FROM purchases) * 100.0 / 
        (SELECT COUNT(DISTINCT session_id) FROM sessions),
        2
    ) as overall_conversion_rate_percentage,
    (SELECT COUNT(DISTINCT user_id) FROM sessions 
     WHERE DATE(session_start) >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)) as active_users_last_7_days;
