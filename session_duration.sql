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