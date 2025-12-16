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