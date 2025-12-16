# Clique Bash Analytics | Quick Reference

## Project at a Glance

**Type:** SQL Analytics Case Study  
**Database:** MySQL 8.0  
**Domain:** E-commerce Analytics  
**Queries:** 31 production-ready SQL queries  
**Focus:** Session analysis, conversion funnels, user retention, management dashboards

## What This Project Demonstrates

✅ Advanced SQL (window functions, CTEs, subqueries, aggregations)  
✅ Database design and normalization  
✅ Business intelligence and KPI tracking  
✅ Conversion funnel analysis  
✅ Cohort analysis for retention  
✅ Performance optimization with indexing  
✅ Real-world analytics problem-solving

## Key Metrics Analyzed

| Metric | Value | Insight |
|--------|-------|---------|
| Conversion Rate | 30% | 6 purchases from 20 sessions |
| Cart Abandonment | 20% | Optimization opportunity |
| Avg Order Value | $329.82 | High-value transactions |
| Mobile Sessions | 50% | Major traffic source |
| Repeat Purchasers | 30% | Good retention potential |
| Avg Pages/Session | 2.85 | Moderate engagement |

## Database Schema

```
users (user_id, username, email, registration_date, country, age_group)
  ↓
sessions (session_id, user_id, session_start, session_end, device_type)
  ↓
page_views (view_id, session_id, product_id, page_type, view_timestamp, time_spent)
  ↓
purchases (purchase_id, session_id, user_id, purchase_timestamp, total_amount)
  ↓
purchase_items (purchase_item_id, purchase_id, product_id, quantity, item_price)

products (product_id, product_name, category_id, price)
  ↓
categories (category_id, category_name, parent_category_id)
```

## Query Categories

### 1. Session Analysis (6 queries)
- Session duration by user
- Device type performance
- Time-of-day patterns
- Visit frequency distribution
- Bounce rate calculation

### 2. Conversion Funnel (7 queries)
- Complete funnel with drop-off rates
- Device-specific conversion rates
- Cart abandonment analysis
- Time to purchase metrics
- Average order value by segment

### 3. Engagement & Retention (8 queries)
- Most engaging categories
- Most viewed products
- Cohort-based retention
- Repeat purchase rate
- User engagement scoring
- Daily active users

### 4. Management Dashboard (10 queries)
- Executive KPI summary
- Revenue by category
- Top products by revenue
- Customer lifetime value
- Weekly performance trends
- User segmentation

## Sample SQL Techniques

**Window Functions:**
```sql
SUM(COUNT(*)) OVER (ORDER BY month) as cumulative_users
```

**CTEs for Funnel Analysis:**
```sql
WITH funnel_stages AS (
    SELECT 'Total Sessions' as stage, COUNT(*) as count FROM sessions
    UNION ALL
    SELECT 'Product Views', COUNT(*) FROM page_views WHERE page_type = 'product'
)
```

**Date Functions:**
```sql
TIMESTAMPDIFF(MINUTE, session_start, session_end) as duration
DATE_FORMAT(registration_date, '%Y-%m') as cohort_month
DATEDIFF(session_start, registration_date) as days_since_registration
```

**Complex Aggregations:**
```sql
ROUND(
    COUNT(DISTINCT CASE WHEN purchase_count > 1 THEN user_id END) * 100.0 / 
    COUNT(DISTINCT user_id),
    2
) as repeat_purchase_rate
```

## Files Overview

| File | Lines | Purpose |
|------|-------|---------|
| schema.sql | 83 | Database structure |
| sample_data.sql | 150 | Sample dataset |
| queries_session_analysis.sql | 90 | Session metrics |
| queries_conversion_funnel.sql | 139 | Funnel analysis |
| queries_engagement_retention.sql | 161 | Engagement tracking |
| queries_management_dashboard.sql | 249 | Executive insights |

## Setup Time

**Database Setup:** < 1 minute  
**Sample Data Load:** < 1 minute  
**Run All Queries:** < 30 seconds

## Business Questions Answered

✓ What's our conversion rate and where do users drop off?  
✓ Which device types drive the most purchases?  
✓ What are our most engaging product categories?  
✓ How well are we retaining users over time?  
✓ What's the customer lifetime value by segment?  
✓ When is peak activity time for our platform?  
✓ What's our cart abandonment rate?  
✓ Which products drive the most revenue?  
✓ How quickly do users make purchase decisions?  
✓ What's our repeat purchase rate?

## Tools & Technologies

- MySQL 8.0
- SQL (DDL, DML, DQL)
- Window Functions
- Common Table Expressions
- Date/Time Functions
- Aggregate Functions
- JOINs (INNER, LEFT, multiple)
- Subqueries
- Performance Indexing

## Next Steps for Expansion

- Add geographic analysis by country
- Implement real-time alerting
- Build predictive churn models
- Add A/B testing framework
- Create automated reporting
- Integrate with BI tools (Tableau/Power BI)


