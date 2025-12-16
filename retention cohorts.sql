SELECT 
    DATE_FORMAT(u.registration_date, '%Y-%m') as registration_month,
    COUNT(DISTINCT u.user_id) as registered_users,
    COUNT(DISTINCT CASE 
        WHEN DATEDIFF(s.session_start, u.registration_date) > 7 
        THEN u.user_id 
    END) as returned_after_week,
    ROUND(
        COUNT(DISTINCT CASE 
            WHEN DATEDIFF(s.session_start, u.registration_date) > 7 
            THEN u.user_id 
        END) * 100.0 / COUNT(DISTINCT u.user_id),
        2
    ) as week_retention_rate_percentage,
    COUNT(DISTINCT CASE 
        WHEN DATEDIFF(s.session_start, u.registration_date) > 30 
        THEN u.user_id 
    END) as returned_after_month,
    ROUND(
        COUNT(DISTINCT CASE 
            WHEN DATEDIFF(s.session_start, u.registration_date) > 30 
            THEN u.user_id 
        END) * 100.0 / COUNT(DISTINCT u.user_id),
        2
    ) as month_retention_rate_percentage
FROM users u
LEFT JOIN sessions s ON u.user_id = s.user_id
GROUP BY registration_month
ORDER BY registration_month;
