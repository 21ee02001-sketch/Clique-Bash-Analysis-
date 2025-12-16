# Clique Bash Analytics

SQL-based analytics system for analyzing e-commerce session interactivity, visits, purchase rates, page views, conversion funnels, and engagement trends.

📊 [Project Overview & Pitch](PROJECT_OVERVIEW.md) | 🎯 [Elevator Pitch](ELEVATOR_PITCH.md)

## Project Structure

```
├── schema.sql                          # Database schema with tables and indexes
├── sample_data.sql                     # Sample dataset for testing queries
├── queries_session_analysis.sql        # Session interactivity and visit analysis
├── queries_conversion_funnel.sql       # Purchase rates and conversion funnel
├── queries_engagement_retention.sql    # Engagement trends and retention patterns
├── queries_management_dashboard.sql    # Management insights dashboard queries
├── PROJECT_OVERVIEW.md                 # Detailed project pitch and technical overview
└── ELEVATOR_PITCH.md                   # Quick pitch and resume bullet points
```

## Database Schema

The database consists of 7 main tables:

- **users** - User registration and demographic data
- **categories** - Product category hierarchy
- **products** - Product catalog with pricing
- **sessions** - User session tracking with device info
- **page_views** - Detailed page view events with time spent
- **purchases** - Transaction records
- **purchase_items** - Line items for each purchase

## Setup Instructions

### MySQL (Recommended)

```bash
mysql -u username -p -e "CREATE DATABASE clique_bash;"
mysql -u username -p clique_bash < schema.sql
mysql -u username -p clique_bash < sample_data.sql
```

Or using MySQL Workbench:
1. Create new database: `CREATE DATABASE clique_bash;`
2. File → Run SQL Script → Select `schema.sql`
3. File → Run SQL Script → Select `sample_data.sql`
4. Run any query file

### SQLite (Alternative)

```bash
sqlite3 clique_bash.db < schema.sql
sqlite3 clique_bash.db < sample_data.sql
```

Or using DB Browser for SQLite:
1. Download from [sqlitebrowser.org](https://sqlitebrowser.org/dl/)
2. File → New Database → Save as `clique_bash.db`
3. Execute SQL → Open and run `schema.sql` and `sample_data.sql`

## Query Categories

### 1. Session Analysis

Analyze user session patterns, device preferences, and visit frequency.

**Key Metrics:**
- Session duration and activity per user
- Session interactivity by device type
- Time-of-day session distribution
- User visit frequency segmentation
- Bounce rate calculation

### 2. Conversion Funnel

Track user journey from browsing to purchase completion.

**Key Metrics:**
- Overall conversion funnel (Home → Product → Cart → Checkout → Purchase)
- Purchase conversion rate by device
- Cart abandonment rate
- Checkout abandonment rate
- Time to purchase analysis
- Average order value

### 3. Engagement & Retention

Identify most engaging categories and user retention patterns.

**Key Metrics:**
- Most engaging product categories
- Most viewed products
- User retention by cohort
- Repeat purchase rate
- User engagement scoring
- Page type engagement metrics
- Daily active users trend
- User loyalty segmentation

### 4. Management Dashboard

Executive-level insights for strategic decisions.

**Key Metrics:**
- Executive summary KPIs
- Revenue by category
- Top performing products
- User acquisition trends
- Device performance comparison
- Customer lifetime value by segment
- Funnel drop-off analysis
- Weekly performance trends
- Product catalog performance
- User engagement quality metrics

## Usage Examples

### Using MySQL

Run specific query file:
```bash
mysql -u username -p clique_bash < queries_session_analysis.sql
```

Interactive mode:
```bash
mysql -u username -p clique_bash
source queries_conversion_funnel.sql;
```

Export to CSV:
```bash
mysql -u username -p clique_bash < queries_management_dashboard.sql > results.csv
```

### Using MySQL Workbench

1. Open connection to `clique_bash` database
2. File → Open SQL Script → Select any query file
3. Execute (Ctrl+Shift+Enter)
4. View results in Result Grid

### Using SQLite

```bash
.\sqlite3.exe clique_bash.db < queries_session_analysis.sql
```

## Key Insights from Sample Data

The sample dataset includes:
- 10 users across 5 countries
- 20 user sessions
- 15 products across 5 main categories
- 57 page views
- 6 completed purchases

**Conversion Rate:** 30% (6 purchases / 20 sessions)

**Most Engaging Categories:**
- Electronics (smartphones, laptops)
- Fashion (clothing items)

**User Retention:** Users show varied engagement from one-time visitors to repeat purchasers.

## Customization

To adapt for production data:

1. Modify date ranges in retention queries
2. Adjust engagement score weights based on business priorities
3. Update funnel stages to match your specific user flow
4. Add custom KPIs relevant to your business model

## Technical Notes

- All queries are MySQL-compatible
- Indexes are created on frequently queried columns for performance
- Date/time functions: TIMESTAMPDIFF, DATE_FORMAT, DATEDIFF, HOUR
- Queries use CTEs and window functions for complex calculations
- Compatible with MySQL 8.0+ (window functions required)

