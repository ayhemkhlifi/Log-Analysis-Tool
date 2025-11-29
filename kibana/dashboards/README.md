# Kibana Dashboard Import Instructions

This directory contains pre-configured dashboards for the ELK Log Analysis System.

## Available Dashboards

### 1. System Overview Dashboard (`system-overview-dashboard.json`)
Comprehensive dashboard showing:
- Log volume over time (line chart)
- Error rate timeline (area chart)
- Logs by severity (pie chart)
- Top error-prone components (bar chart)
- HTTP status code distribution (donut chart)
- API response time percentiles (metric)
- Geographic request distribution (map)
- Recent critical events (data table)

**Visualizations:**
- **Log Volume Over Time**: Area chart showing total log ingestion rate per minute
- **Error Rate Timeline**: Line chart showing errors, warnings, and critical logs
- **Logs by Severity**: Pie chart breakdown (critical/high/medium/low)
- **Top Error Components**: Horizontal bar chart of components with most errors
- **HTTP Status Distribution**: Donut chart showing 2xx, 3xx, 4xx, 5xx responses
- **API Response Time**: Single metric showing P95 response time
- **Geographic Map**: World map with request heat map by country
- **Critical Events Table**: Recent logs with severity=critical or high error count

### 2. Security Monitoring Dashboard (To be created)
- Failed login attempts
- Suspicious IP addresses
- Unusual access patterns
- Authentication failures
- Rate limiting events

### 3. Performance Monitoring Dashboard (To be created)
- API endpoint performance
- Slow query detection
- Response time trends
- Database connection pool metrics
- Cache hit rates

### 4. Error Analysis Dashboard (To be created)
- Exception type distribution
- Stack trace analysis
- Error trends by component
- Most common error messages

## How to Import Dashboards

### Method 1: Via Kibana UI (Recommended)

1. Open Kibana in your browser: `http://localhost:5601`

2. Navigate to **Stack Management** → **Saved Objects**

3. Click **Import** button in the top right

4. Select the dashboard JSON file from this directory

5. Choose import options:
   - ✅ Check "Automatically overwrite conflicts"
   - ✅ Check "Create new copies of saved objects"

6. Click **Import**

7. Navigate to **Dashboard** section to view imported dashboards

### Method 2: Via API (Automated)

Use curl or the provided script:

```bash
# Import System Overview Dashboard
curl -X POST "http://localhost:5601/api/saved_objects/_import?overwrite=true" \
  -H "kbn-xsrf: true" \
  --form file=@system-overview-dashboard.json
```

Or use the import script:

```bash
cd scripts
./import-dashboards.sh
```

### Method 3: Via ndjson Export/Import

If you're working with multiple dashboards:

1. Combine all dashboard JSON files into an ndjson file:
```bash
cat *.json | jq -c '.' > all-dashboards.ndjson
```

2. Import via Kibana UI or API

## Creating Visualizations Manually

If you prefer to create dashboards manually:

### 1. Create Index Patterns
```
Index pattern: logs-*
Time field: @timestamp
```

### 2. Common Visualization Settings

**Log Volume Over Time (Area Chart)**
- Metrics: Count
- Buckets: Date Histogram on @timestamp (auto interval)
- Split series: log_level

**Error Rate Timeline (Line Chart)**
- Metrics: Count
- Buckets: Date Histogram on @timestamp (1h interval)
- Filter: log_level:ERROR

**Logs by Severity (Pie Chart)**
- Metrics: Count
- Buckets: Terms on severity field (size: 10)

**Top Error Components (Bar Chart)**
- Metrics: Count
- Buckets: Terms on component (size: 20)
- Filter: log_level:(ERROR OR CRITICAL)

**HTTP Status Distribution (Donut)**
- Metrics: Count
- Buckets: Terms on response_code (size: 50)
- Use ranges: 200-299, 300-399, 400-499, 500-599

**API Response Time (Metric)**
- Metrics: 95th Percentile of response_time
- Time range: Last 15 minutes

**Geographic Map**
- Layer: Documents
- Index pattern: logs-nginx-access-*
- Geo field: geoip.location
- Metrics: Count

**Critical Events Table (Data Table)**
- Columns: @timestamp, severity, log_level, component, message
- Sort: @timestamp descending
- Filter: severity:critical OR severity:high
- Rows: 100

## Customization

### Adjust Time Ranges
- Click time picker in top right
- Select: Last 15 minutes, 1 hour, 24 hours, 7 days, 30 days, etc.
- Enable auto-refresh (15s, 30s, 1m, 5m intervals)

### Add Filters
Click **Add filter** and create filters like:
- `environment: production`
- `hostname: webserver-01`
- `log_level: ERROR`
- `response_code >= 500`

### Clone and Customize
1. Open dashboard
2. Click **Edit**
3. Modify visualizations
4. **Save As** with new name

## Best Practices

1. **Use Time-based Indices**: Already configured in our setup (logs-*-YYYY.MM.DD)
2. **Set Refresh Intervals**: 30s for real-time monitoring, 5m for analysis
3. **Use Filters**: Create reusable filters for environments, hosts, severity levels
4. **Create Multiple Views**: Separate dashboards for different teams/purposes
5. **Export Regularly**: Backup your customized dashboards
6. **Use Spaces**: Organize dashboards by team or purpose (Dev, Ops, Security)

## Troubleshooting

### No Data Showing
- Check if logs are being ingested: `GET /logs-*/_count` in Dev Tools
- Verify time range matches your log timestamps
- Check index pattern matches: `logs-*`
- Refresh field list in Index Pattern settings

### Visualizations Not Loading
- Check Elasticsearch connection in Kibana config
- Verify field types in Index Pattern
- Check browser console for errors
- Clear Kibana cache: `DELETE /.kibana*`

### Performance Issues
- Reduce time range
- Decrease auto-refresh interval
- Use filters to limit data
- Optimize visualizations (fewer buckets, simpler aggregations)
- Check Elasticsearch cluster health

## Next Steps

1. Import provided dashboards
2. Create index pattern: `logs-*`
3. Explore data in **Discover** section
4. Customize dashboards to your needs
5. Set up alerts (see alerts directory)
6. Create additional visualizations
