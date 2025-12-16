-- Conversion Funnel and Purchase Rate Analysis

-- 1. Overall conversion funnel
SELECT 
    'Home Page' as funnel_stage,
    COUNT(DISTINCT CASE WHEN page_type = 'home' THEN session_id END) as sessions,
    100.0 as conversion_rate
FROM page_views
UNION ALL
SELECT 
    'Product View' as funnel_stage,
    COUNT(DISTINCT CASE WHEN page_type = 'product' THEN session_id END) as sessions,
    ROUND(
        COUNT(DISTINCT CASE WHEN page_type = 'product' THEN session_id END) * 100.0 / 
        (SELECT COUNT(DISTINCT session_id) FROM page_views WHERE page_type = 'home'),
        2
    ) as conversion_rate
FROM page_views
UNION ALL
SELECT 
    'Cart' as funnel_stage,
    COUNT(DISTINCT CASE WHEN page_type = 'cart' THEN session_id END) as sessions,
    ROUND(
        COUNT(DISTINCT CASE WHEN page_type = 'cart' THEN session_id END) * 100.0 / 
        (SELECT COUNT(DISTINCT session_id) FROM page_views WHERE page_type = 'home'),
        2
    ) as conversion_rate
FROM page_views
UNION ALL
SELECT 
    'Checkout' as funnel_stage,
    COUNT(DISTINCT CASE WHEN page_type = 'checkout' THEN session_id END) as sessions,
    ROUND(
        COUNT(DISTINCT CASE WHEN page_type = 'checkout' THEN session_id END) * 100.0 / 
        (SELECT COUNT(DISTINCT session_id) FROM page_views WHERE page_type = 'home'),
        2
    ) as conversion_rate
FROM page_views
UNION ALL
SELECT 
    'Purchase' as funnel_stage,
    COUNT(DISTINCT session_id) as sessions,
    ROUND(
        COUNT(DISTINCT session_id) * 100.0 / 
        (SELECT COUNT(DISTINCT session_id) FROM page_views WHERE page_type = 'home'),
        2
    ) as conversion_rate
FROM purchases;

-- 2. Purchase conversion rate by device
SELECT 
    s.device_type,
    COUNT(DISTINCT s.session_id) as total_sessions,
    COUNT(DISTINCT p.purchase_id) as total_purchases,
    ROUND(
        COUNT(DISTINCT p.purchase_id) * 100.0 / COUNT(DISTINCT s.session_id),
        2
    ) as purchase_rate_percentage
FROM sessions s
LEFT JOIN purchases p ON s.session_id = p.session_id
GROUP BY s.device_type
ORDER BY purchase_rate_percentage DESC;

-- 3. Cart abandonment analysis
SELECT 
    COUNT(DISTINCT cart_sessions.session_id) as sessions_with_cart,
    COUNT(DISTINCT p.session_id) as sessions_with_purchase,
    COUNT(DISTINCT cart_sessions.session_id) - COUNT(DISTINCT p.session_id) as abandoned_carts,
    ROUND(
        (COUNT(DISTINCT cart_sessions.session_id) - COUNT(DISTINCT p.session_id)) * 100.0 / 
        COUNT(DISTINCT cart_sessions.session_id),
        2
    ) as cart_abandonment_rate_percentage
FROM (
    SELECT DISTINCT session_id 
    FROM page_views 
    WHERE page_type = 'cart'
) cart_sessions
LEFT JOIN purchases p ON cart_sessions.session_id = p.session_id;

-- 4. Checkout abandonment analysis
SELECT 
    COUNT(DISTINCT checkout_sessions.session_id) as sessions_with_checkout,
    COUNT(DISTINCT p.session_id) as sessions_with_purchase,
    COUNT(DISTINCT checkout_sessions.session_id) - COUNT(DISTINCT p.session_id) as abandoned_checkouts,
    ROUND(
        (COUNT(DISTINCT checkout_sessions.session_id) - COUNT(DISTINCT p.session_id)) * 100.0 / 
        COUNT(DISTINCT checkout_sessions.session_id),
        2
    ) as checkout_abandonment_rate_percentage
FROM (
    SELECT DISTINCT session_id 
    FROM page_views 
    WHERE page_type = 'checkout'
) checkout_sessions
LEFT JOIN purchases p ON checkout_sessions.session_id = p.session_id;

-- 5. Time to purchase (from first page view to purchase)
SELECT 
    p.purchase_id,
    u.username,
    ROUND(
        TIMESTAMPDIFF(MINUTE, MIN(pv.view_timestamp), p.purchase_timestamp),
        2
    ) as time_to_purchase_minutes,
    COUNT(pv.view_id) as pages_viewed_before_purchase
FROM purchases p
JOIN users u ON p.user_id = u.user_id
JOIN page_views pv ON p.session_id = pv.session_id
WHERE pv.view_timestamp <= p.purchase_timestamp
GROUP BY p.purchase_id, u.username, p.purchase_timestamp
ORDER BY time_to_purchase_minutes;

-- 6. Average order value analysis
SELECT 
    COUNT(purchase_id) as total_purchases,
    ROUND(AVG(total_amount), 2) as avg_order_value,
    ROUND(MIN(total_amount), 2) as min_order_value,
    ROUND(MAX(total_amount), 2) as max_order_value,
    ROUND(SUM(total_amount), 2) as total_revenue
FROM purchases;

-- 7. Purchase rate by user age group
SELECT 
    u.age_group,
    COUNT(DISTINCT s.session_id) as total_sessions,
    COUNT(DISTINCT p.purchase_id) as total_purchases,
    ROUND(
        COUNT(DISTINCT p.purchase_id) * 100.0 / COUNT(DISTINCT s.session_id),
        2
    ) as purchase_rate_percentage,
    ROUND(AVG(p.total_amount), 2) as avg_order_value
FROM users u
JOIN sessions s ON u.user_id = s.user_id
LEFT JOIN purchases p ON s.session_id = p.session_id
GROUP BY u.age_group
ORDER BY purchase_rate_percentage DESC;

