SELECT 
    CASE 
        WHEN HOUR(session_start) BETWEEN 0 AND 5 THEN '00-06 Night'
        WHEN HOUR(session_start) BETWEEN 6 AND 11 THEN '06-12 Morning'
        WHEN HOUR(session_start) BETWEEN 12 AND 17 THEN '12-18 Afternoon'
        ELSE '18-24 Evening'
    END as time_period,
    COUNT(session_id) as session_count,
    ROUND(COUNT(session_id) * 100.0 / (SELECT COUNT(*) FROM sessions), 1) as percentage
FROM sessions
GROUP BY time_period
ORDER BY session_count DESC;