-- Management Dashboard Queries

-- 1. Executive Summary KPIs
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

-- 2. Revenue by category
SELECT 
    c.category_name,
    COUNT(DISTINCT p.purchase_id) as total_orders,
    SUM(pi.quantity) as total_items_sold,
    ROUND(SUM(pi.quantity * pi.item_price), 2) as category_revenue,
    ROUND(
        SUM(pi.quantity * pi.item_price) * 100.0 / 
        (SELECT SUM(total_amount) FROM purchases),
        2
    ) as revenue_percentage
FROM categories c
JOIN products prod ON c.category_id = prod.category_id
JOIN purchase_items pi ON prod.product_id = pi.product_id
JOIN purchases p ON pi.purchase_id = p.purchase_id
GROUP BY c.category_name
ORDER BY category_revenue DESC;

-- 3. Top performing products by revenue
SELECT 
    p.product_name,
    c.category_name,
    COUNT(pi.purchase_item_id) as times_sold,
    SUM(pi.quantity) as total_quantity_sold,
    ROUND(SUM(pi.quantity * pi.item_price), 2) as total_revenue,
    p.price as current_price
FROM products p
JOIN categories c ON p.category_id = c.category_id
LEFT JOIN purchase_items pi ON p.product_id = pi.product_id
WHERE pi.purchase_item_id IS NOT NULL
GROUP BY p.product_name, c.category_name, p.price
ORDER BY total_revenue DESC
LIMIT 10;

-- 4. User acquisition and activity by month
SELECT 
    DATE_FORMAT(registration_date, '%Y-%m') as month,
    COUNT(*) as new_users,
    SUM(COUNT(*)) OVER (ORDER BY DATE_FORMAT(registration_date, '%Y-%m')) as cumulative_users
FROM users
GROUP BY month
ORDER BY month;

-- 5. Device performance comparison
SELECT 
    s.device_type,
    COUNT(DISTINCT s.session_id) as sessions,
    COUNT(DISTINCT p.purchase_id) as purchases,
    ROUND(SUM(p.total_amount), 2) as revenue,
    ROUND(
        COUNT(DISTINCT p.purchase_id) * 100.0 / COUNT(DISTINCT s.session_id),
        2
    ) as conversion_rate_percentage,
    ROUND(
        SUM(p.total_amount) / COUNT(DISTINCT p.purchase_id),
        2
    ) as avg_order_value
FROM sessions s
LEFT JOIN purchases p ON s.session_id = p.session_id
GROUP BY s.device_type
ORDER BY revenue DESC;

-- 6. Customer lifetime value by segment
SELECT 
    u.age_group,
    u.country,
    COUNT(DISTINCT u.user_id) as customers,
    COUNT(DISTINCT p.purchase_id) as total_purchases,
    ROUND(SUM(p.total_amount), 2) as total_revenue,
    ROUND(AVG(purchases_per_user), 2) as avg_purchases_per_customer,
    ROUND(AVG(revenue_per_user), 2) as avg_customer_lifetime_value
FROM users u
LEFT JOIN (
    SELECT 
        user_id,
        COUNT(purchase_id) as purchases_per_user,
        SUM(total_amount) as revenue_per_user
    FROM purchases
    GROUP BY user_id
) p ON u.user_id = p.user_id
GROUP BY u.age_group, u.country
HAVING total_purchases > 0
ORDER BY total_revenue DESC;

-- 7. Funnel drop-off analysis for management
WITH funnel_stages AS (
    SELECT 
        'Total Sessions' as stage,
        1 as stage_order,
        COUNT(DISTINCT session_id) as count
    FROM sessions
    
    UNION ALL
    
    SELECT 
        'Product Views' as stage,
        2 as stage_order,
        COUNT(DISTINCT session_id) as count
    FROM page_views
    WHERE page_type = 'product'
    
    UNION ALL
    
    SELECT 
        'Add to Cart' as stage,
        3 as stage_order,
        COUNT(DISTINCT session_id) as count
    FROM page_views
    WHERE page_type = 'cart'
    
    UNION ALL
    
    SELECT 
        'Checkout' as stage,
        4 as stage_order,
        COUNT(DISTINCT session_id) as count
    FROM page_views
    WHERE page_type = 'checkout'
    
    UNION ALL
    
    SELECT 
        'Purchase Complete' as stage,
        5 as stage_order,
        COUNT(DISTINCT session_id) as count
    FROM purchases
)
SELECT 
    stage,
    count as users,
    LAG(count) OVER (ORDER BY stage_order) as previous_stage_users,
    CASE 
        WHEN LAG(count) OVER (ORDER BY stage_order) IS NOT NULL 
        THEN ROUND(
            (LAG(count) OVER (ORDER BY stage_order) - count) * 100.0 / 
            LAG(count) OVER (ORDER BY stage_order),
            2
        )
        ELSE NULL
    END as drop_off_rate_percentage
FROM funnel_stages
ORDER BY stage_order;

-- 8. Weekly performance trends
SELECT 
    CONCAT(YEAR(s.session_start), '-W', LPAD(WEEK(s.session_start), 2, '0')) as week,
    COUNT(DISTINCT s.user_id) as active_users,
    COUNT(DISTINCT s.session_id) as sessions,
    COUNT(DISTINCT p.purchase_id) as purchases,
    ROUND(COALESCE(SUM(p.total_amount), 0), 2) as revenue
FROM sessions s
LEFT JOIN purchases p ON s.session_id = p.session_id
GROUP BY week
ORDER BY week;

-- 9. Product catalog performance overview
SELECT 
    COUNT(DISTINCT p.product_id) as total_products,
    COUNT(DISTINCT CASE WHEN pv.product_id IS NOT NULL THEN p.product_id END) as products_viewed,
    COUNT(DISTINCT CASE WHEN pi.product_id IS NOT NULL THEN p.product_id END) as products_sold,
    ROUND(
        COUNT(DISTINCT CASE WHEN pi.product_id IS NOT NULL THEN p.product_id END) * 100.0 / 
        COUNT(DISTINCT p.product_id),
        2
    ) as sell_through_rate_percentage
FROM products p
LEFT JOIN page_views pv ON p.product_id = pv.product_id AND pv.page_type = 'product'
LEFT JOIN purchase_items pi ON p.product_id = pi.product_id;

-- 10. User engagement quality metrics
SELECT 
    'High Engagement (5+ sessions)' as user_segment,
    COUNT(DISTINCT user_id) as users,
    ROUND(AVG(session_count), 1) as avg_sessions,
    ROUND(AVG(purchase_count), 1) as avg_purchases,
    ROUND(AVG(revenue), 2) as avg_revenue
FROM (
    SELECT 
        u.user_id,
        COUNT(DISTINCT s.session_id) as session_count,
        COUNT(DISTINCT p.purchase_id) as purchase_count,
        COALESCE(SUM(p.total_amount), 0) as revenue
    FROM users u
    LEFT JOIN sessions s ON u.user_id = s.user_id
    LEFT JOIN purchases p ON u.user_id = p.user_id
    GROUP BY u.user_id
    HAVING session_count >= 5
)

UNION ALL

SELECT 
    'Medium Engagement (2-4 sessions)' as user_segment,
    COUNT(DISTINCT user_id) as users,
    ROUND(AVG(session_count), 1) as avg_sessions,
    ROUND(AVG(purchase_count), 1) as avg_purchases,
    ROUND(AVG(revenue), 2) as avg_revenue
FROM (
    SELECT 
        u.user_id,
        COUNT(DISTINCT s.session_id) as session_count,
        COUNT(DISTINCT p.purchase_id) as purchase_count,
        COALESCE(SUM(p.total_amount), 0) as revenue
    FROM users u
    LEFT JOIN sessions s ON u.user_id = s.user_id
    LEFT JOIN purchases p ON u.user_id = p.user_id
    GROUP BY u.user_id
    HAVING session_count BETWEEN 2 AND 4
)

UNION ALL

SELECT 
    'Low Engagement (1 session)' as user_segment,
    COUNT(DISTINCT user_id) as users,
    ROUND(AVG(session_count), 1) as avg_sessions,
    ROUND(AVG(purchase_count), 1) as avg_purchases,
    ROUND(AVG(revenue), 2) as avg_revenue
FROM (
    SELECT 
        u.user_id,
        COUNT(DISTINCT s.session_id) as session_count,
        COUNT(DISTINCT p.purchase_id) as purchase_count,
        COALESCE(SUM(p.total_amount), 0) as revenue
    FROM users u
    LEFT JOIN sessions s ON u.user_id = s.user_id
    LEFT JOIN purchases p ON u.user_id = p.user_id
    GROUP BY u.user_id
    HAVING session_count = 1
);

