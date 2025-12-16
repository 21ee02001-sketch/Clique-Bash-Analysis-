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