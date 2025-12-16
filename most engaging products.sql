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