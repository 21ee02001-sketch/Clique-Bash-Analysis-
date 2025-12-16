-- Session Interactivity and Visits Analysis

-- 1. Session duration and activity metrics
SELECT 
    user_id,
    COUNT(session_id) as total_sessions,
    AVG(TIMESTAMPDIFF(MINUTE, session_start, session_end)) as avg_session_duration_minutes,
    MIN(session_start) as first_session,
    MAX(session_end) as last_session
FROM sessions
WHERE session_end IS NOT NULL
GROUP BY user_id
ORDER BY total_sessions DESC;

-- 2. Session interactivity by device type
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

-- 3. Sessions by time of day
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

-- 4. User visit frequency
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
)
GROUP BY visit_frequency;

-- 5. Average pages viewed per session
SELECT 
    s.session_id,
    u.username,
    s.device_type,
    COUNT(pv.view_id) as pages_viewed,
    ROUND(SUM(pv.time_spent_seconds) / 60.0, 2) as total_time_minutes
FROM sessions s
JOIN users u ON s.user_id = u.user_id
LEFT JOIN page_views pv ON s.session_id = pv.session_id
GROUP BY s.session_id, u.username, s.device_type
ORDER BY pages_viewed DESC;

-- 6. Session bounce rate (sessions with only 1 page view)
SELECT 
    ROUND(
        SUM(CASE WHEN page_count <= 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 
        2
    ) as bounce_rate_percentage,
    COUNT(*) as total_sessions,
    SUM(CASE WHEN page_count <= 1 THEN 1 ELSE 0 END) as bounced_sessions
FROM (
    SELECT 
        s.session_id,
        COUNT(pv.view_id) as page_count
    FROM sessions s
    LEFT JOIN page_views pv ON s.session_id = pv.session_id
    GROUP BY s.session_id
);

