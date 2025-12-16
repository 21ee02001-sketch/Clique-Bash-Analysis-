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