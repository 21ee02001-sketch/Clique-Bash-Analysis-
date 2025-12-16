;SELECT 
    u.age_group,
    u.country,
    COUNT(DISTINCT u.user_id) AS customers,
    COUNT(DISTINCT p.purchase_id) AS total_purchases,
    ROUND(SUM(p.total_amount), 2) AS total_revenue,
    ROUND(AVG(p.purchases_per_user), 2) AS avg_purchases_per_customer,
    ROUND(AVG(p.revenue_per_user), 2) AS avg_customer_lifetime_value
FROM users u
LEFT JOIN (
    SELECT 
        user_id,
        COUNT(purchase_id) AS purchases_per_user,
        SUM(total_amount) AS revenue_per_user,
        MAX(purchase_id) AS purchase_id,       
        SUM(total_amount) AS total_amount        
    FROM purchases
    GROUP BY user_id
) AS p ON u.user_id = p.user_id
GROUP BY u.age_group, u.country
HAVING total_purchases > 0
ORDER BY total_revenue DESC;


