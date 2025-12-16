SELECT 
    visit_frequency,
    COUNT(*) as user_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(DISTINCT user_id) FROM sessions), 1) as percentage
FROM (
    SELECT 
        user_id,
        CASE 
            WHEN COUNT(session_id) = 1 THEN 'One-time'
            WHEN COUNT(session_id) BETWEEN 2 AND 3 THEN 'Casual (2-3)'
            WHEN COUNT(session_id) BETWEEN 4 AND 6 THEN 'Regular (4-6)'
            ELSE 'Frequent (7+)'
        END as visit_frequency
    FROM sessions
    GROUP BY user_id
) as user_visit_freq
GROUP BY visit_frequency;
