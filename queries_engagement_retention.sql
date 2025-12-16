-- Engagement Trends and User Retention Analysis

-- 1. Most engaging product categories
SELECT 
    c.category_name,
    COUNT(DISTINCT pv.view_id) as total_views,
    COUNT(DISTINCT pv.session_id) as unique_sessions,
    ROUND(AVG(pv.time_spent_seconds), 1) as avg_time_spent_seconds,
    COUNT(DISTINCT pi.purchase_item_id) as items_purchased,
    ROUND(
        COUNT(DISTINCT pi.purchase_item_id) * 100.0 / COUNT(DISTINCT pv.view_id),
        2
    ) as view_to_purchase_rate_percentage
FROM categories c
JOIN products p ON c.category_id = p.category_id
LEFT JOIN page_views pv ON p.product_id = pv.product_id
LEFT JOIN purchase_items pi ON p.product_id = pi.product_id
WHERE pv.page_type = 'product'
GROUP BY c.category_name
ORDER BY total_views DESC;

-- 2. Most viewed products
SELECT 
    p.product_name,
    c.category_name,
    COUNT(pv.view_id) as total_views,
    ROUND(AVG(pv.time_spent_seconds), 1) as avg_time_spent_seconds,
    COUNT(DISTINCT pi.purchase_item_id) as times_purchased,
    p.price
FROM products p
JOIN categories c ON p.category_id = c.category_id
LEFT JOIN page_views pv ON p.product_id = pv.product_id
LEFT JOIN purchase_items pi ON p.product_id = pi.product_id
WHERE pv.page_type = 'product'
GROUP BY p.product_name, c.category_name, p.price
ORDER BY total_views DESC
LIMIT 10;

-- 3. User retention by cohort (monthly registration)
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

-- 4. Repeat purchase rate
SELECT 
    COUNT(DISTINCT user_id) as total_purchasing_users,
    COUNT(DISTINCT CASE WHEN purchase_count > 1 THEN user_id END) as repeat_purchasers,
    ROUND(
        COUNT(DISTINCT CASE WHEN purchase_count > 1 THEN user_id END) * 100.0 / 
        COUNT(DISTINCT user_id),
        2
    ) as repeat_purchase_rate_percentage
FROM (
    SELECT 
        user_id,
        COUNT(purchase_id) as purchase_count
    FROM purchases
    GROUP BY user_id
);

-- 5. User engagement score by activity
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

-- 6. Page type engagement metrics
SELECT 
    page_type,
    COUNT(view_id) as total_views,
    ROUND(AVG(time_spent_seconds), 1) as avg_time_spent_seconds,
    COUNT(DISTINCT session_id) as unique_sessions,
    ROUND(
        COUNT(view_id) * 100.0 / (SELECT COUNT(*) FROM page_views),
        2
    ) as percentage_of_total_views
FROM page_views
GROUP BY page_type
ORDER BY total_views DESC;

-- 7. Daily active users trend
SELECT 
    DATE(session_start) as activity_date,
    COUNT(DISTINCT user_id) as daily_active_users,
    COUNT(DISTINCT session_id) as total_sessions,
    ROUND(
        COUNT(DISTINCT session_id) / COUNT(DISTINCT user_id),
        2
    ) as avg_sessions_per_user
FROM sessions
GROUP BY activity_date
ORDER BY activity_date;

-- 8. User loyalty segmentation
SELECT 
    loyalty_segment,
    COUNT(*) as user_count,
    ROUND(AVG(total_sessions), 1) as avg_sessions,
    ROUND(AVG(total_purchases), 1) as avg_purchases,
    ROUND(AVG(total_revenue), 2) as avg_revenue
FROM (
    SELECT 
        u.user_id,
        COUNT(DISTINCT s.session_id) as total_sessions,
        COUNT(DISTINCT p.purchase_id) as total_purchases,
        COALESCE(SUM(p.total_amount), 0) as total_revenue,
        CASE 
            WHEN COUNT(DISTINCT p.purchase_id) >= 2 THEN 'Loyal'
            WHEN COUNT(DISTINCT p.purchase_id) = 1 THEN 'Potential'
            WHEN COUNT(DISTINCT s.session_id) >= 3 THEN 'Engaged Browser'
            ELSE 'Casual Visitor'
        END as loyalty_segment
    FROM users u
    LEFT JOIN sessions s ON u.user_id = s.user_id
    LEFT JOIN purchases p ON u.user_id = p.user_id
    GROUP BY u.user_id
)
GROUP BY loyalty_segment
ORDER BY avg_revenue DESC;

