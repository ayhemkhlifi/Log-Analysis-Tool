# ML Jobs Setup Guide

## 📚 Machine Learning Jobs Configuration

This guide explains how to set up and configure Machine Learning jobs for automated anomaly detection in the ELK Log Analysis System.

## 🎯 Available ML Jobs

### 1. Error Rate Anomaly Detection
**Purpose**: Detect unusual spikes or drops in error rates
**File**: `ml-jobs/error-rate-anomaly.json`

**Detectors:**
- High count of ERROR logs (overall)
- High count of ERROR logs by component
- Rare ERROR messages

**Use Cases:**
- Service degradation detection
- Deployment issue identification
- Component-specific error spikes

### 2. Response Time Anomaly Detection
**Purpose**: Identify performance degradation and slow responses
**File**: `ml-jobs/response-time-anomaly.json`

**Detectors:**
- High mean response time
- High mean response time by endpoint
- High variance in response time
- Low request throughput

**Use Cases:**
- API performance monitoring
- Database slowdown detection
- Infrastructure capacity issues

### 3. Unusual Access Pattern Detection
**Purpose**: Find suspicious geographic access and potential security threats
**File**: `ml-jobs/unusual-access-pattern.json`

**Detectors:**
- Rare client IP addresses
- Unusual country access patterns
- High request rate from single IP
- Unusual number of unique endpoints per IP

**Use Cases:**
- DDoS attack detection
- Bot detection
- Geographic anomaly identification
- Scanning activity detection

### 4. Authentication Failure Anomaly
**Purpose**: Detect brute force attacks and authentication issues
**File**: `ml-jobs/auth-failure-anomaly.json`

**Detectors:**
- High count of auth failures
- Auth failures by IP address
- Rare user agents in auth failures

**Use Cases:**
- Brute force attack detection
- Credential stuffing identification
- Authentication service issues

## 🚀 Setting Up ML Jobs

### Method 1: Via Kibana UI

1. **Navigate to Machine Learning**
   - Open Kibana: http://localhost:5601
   - Click **Machine Learning** in left menu
   - Select **Anomaly Detection**

2. **Create New Job**
   - Click **Create job**
   - Choose **Single metric** or **Multi-metric**
   - Select index pattern: `logs-*`

3. **Configure Job**
   - **Job ID**: error-rate-anomaly
   - **Description**: Detect unusual error rate spikes
   - **Time field**: @timestamp
   - **Bucket span**: 15m (adjust based on data volume)

4. **Add Detectors**
   - Click **Add detector**
   - Function: Count
   - Field: (leave empty for overall count)
   - Add filter: `log_level: ERROR`

5. **Set Influencers**
   - Add: component, hostname, environment

6. **Create Job & Datafeed**
   - Review configuration
   - Click **Create job**
   - Start datafeed immediately

### Method 2: Via API (Recommended)

```bash
# 1. Create the ML job
curl -X PUT "http://localhost:9200/_ml/anomaly_detectors/error-rate-anomaly" \
  -H 'Content-Type: application/json' \
  -d @ml-jobs/error-rate-anomaly.json

# 2. Create datafeed for the job
# (Already included in JSON file)

# 3. Open the job
curl -X POST "http://localhost:9200/_ml/anomaly_detectors/error-rate-anomaly/_open"

# 4. Start the datafeed
curl -X POST "http://localhost:9200/_ml/datafeeds/datafeed-error-rate-anomaly/_start"

# Repeat for all jobs
```

### Method 3: Automated Setup Script

Create `scripts/setup-ml-jobs.sh`:

```bash
#!/bin/bash

ML_JOBS=(
  "error-rate-anomaly"
  "response-time-anomaly"
  "unusual-access-pattern"
  "auth-failure-anomaly"
)

for job in "${ML_JOBS[@]}"; do
  echo "Creating ML job: $job"
  
  # Create job
  curl -X PUT "http://localhost:9200/_ml/anomaly_detectors/$job" \
    -H 'Content-Type: application/json' \
    -d @ml-jobs/${job}.json
  
  # Open job
  curl -X POST "http://localhost:9200/_ml/anomaly_detectors/$job/_open"
  
  # Start datafeed
  curl -X POST "http://localhost:9200/_ml/datafeeds/datafeed-$job/_start"
  
  echo "ML job $job started successfully"
  echo ""
done
```

## ⚙️ Configuration Parameters

### Bucket Span
**Definition**: Time interval for anomaly detection analysis

**Recommendations:**
- High-volume logs (100+ logs/sec): 5m - 10m
- Medium-volume logs (10-100 logs/sec): 15m - 30m
- Low-volume logs (<10 logs/sec): 1h - 2h

**Trade-offs:**
- Shorter = More responsive, more noise
- Longer = Less noise, slower detection

### Model Memory Limit
**Definition**: RAM allocated for ML model

**Recommendations:**
- Simple jobs (1-2 detectors): 256MB
- Medium jobs (3-5 detectors): 512MB
- Complex jobs (5+ detectors, high cardinality): 1GB+

### Influencers
**Definition**: Fields that might explain anomalies

**Best Practices:**
- Keep count low (3-5 max)
- Choose high-value fields (component, hostname, user_id)
- Avoid high-cardinality fields if possible

### Query Delay
**Definition**: Wait time before processing data

**Recommendations:**
- Real-time data: 60s
- Delayed ingestion: 5m - 10m

## 📊 Monitoring ML Jobs

### Check Job Status

```bash
# List all jobs
curl "http://localhost:9200/_ml/anomaly_detectors/_all?pretty"

# Get job stats
curl "http://localhost:9200/_ml/anomaly_detectors/error-rate-anomaly/_stats?pretty"

# Check datafeed status
curl "http://localhost:9200/_ml/datafeeds/_stats?pretty"
```

### Via Kibana

1. **Machine Learning → Anomaly Detection**
2. View job list with status indicators
3. Click job name for detailed stats

### Key Metrics to Monitor

- **Processed records**: Should increase steadily
- **Missing buckets**: Should be 0 or very low
- **Datafeed state**: Should be "started"
- **Job state**: Should be "opened"

## 🔍 Viewing Anomalies

### Anomaly Explorer

1. **Kibana → Machine Learning → Anomaly Explorer**
2. Select job and time range
3. Review timeline chart
4. Click anomalies for details

**What to Look For:**
- Red tiles = High severity anomalies (score 75+)
- Orange tiles = Medium severity (score 50-74)
- Yellow tiles = Low severity (score 25-49)

### Single Metric Viewer

1. **Machine Learning → Single Metric Viewer**
2. Select job
3. View detailed time series with anomalies highlighted

### Anomaly Table

Shows all anomalies in tabular format:
- Timestamp
- Actual value
- Typical value
- Anomaly score
- Influencers

## 🎯 Tuning ML Jobs

### Reducing False Positives

1. **Increase bucket span**: Less granular, fewer anomalies
2. **Adjust detector sensitivity**: Use `custom_rules`
3. **Exclude known patterns**: Add filters to datafeed query
4. **Increase anomaly score threshold**: Focus on critical issues

### Improving Detection

1. **Decrease bucket span**: More responsive to changes
2. **Add more detectors**: Multiple perspectives
3. **Review influencers**: Ensure meaningful fields included
4. **Extend lookback period**: Better baseline

### Custom Rules Example

```json
{
  "detector_index": 0,
  "custom_rules": [
    {
      "actions": ["skip_result"],
      "conditions": [
        {
          "applies_to": "time",
          "operator": "gt",
          "value": 2.0
        }
      ]
    }
  ]
}
```

## 🚨 Alerting on Anomalies

### Create ML Anomaly Alert

1. **Stack Management → Rules**
2. **Create rule → ML Anomaly Detection Alert**
3. Configure:
   - Select ML jobs
   - Anomaly score threshold: 75
   - Lookback interval: 15m
4. Add actions (Email, Slack)
5. Save and enable

### API Creation

```bash
curl -X POST "http://localhost:5601/api/alerting/rule" \
  -H 'kbn-xsrf: true' \
  -H 'Content-Type: application/json' \
  -d @alerts/rules/ml-anomaly-alert.json
```

## 🧪 Testing ML Jobs

### Generate Test Data

```bash
# Normal baseline (run for 1 hour)
python scripts/generate-logs.py --duration 3600 --rate 10 --error-rate 0.05

# Wait for ML to establish baseline (24 hours recommended)

# Generate anomaly (error spike)
python scripts/generate-logs.py --spike

# Wait 15-20 minutes for processing

# Check for anomalies
# Kibana → ML → Anomaly Explorer
```

### Validate Detection

1. Generate known anomaly pattern
2. Wait for bucket span + query delay
3. Check Anomaly Explorer
4. Verify anomaly score and details

## 📈 Best Practices

### Data Requirements
- **Minimum**: 1 week of data for training
- **Recommended**: 2-4 weeks for accurate baseline
- **Optimal**: 1-3 months for seasonal patterns

### Job Management
- Start with conservative settings
- Monitor for 1 week before trusting results
- Adjust based on false positive/negative rate
- Document tuning decisions

### Performance Optimization
- Use focused datafeed queries
- Avoid very high cardinality fields
- Set appropriate model memory limits
- Consider job scheduling for off-peak hours

### Operational Guidelines
- Review anomalies daily
- Provide feedback (annotate false positives)
- Update custom rules as patterns emerge
- Archive or delete unused jobs

## 🔧 Troubleshooting

### Job Won't Start

```bash
# Check ML enabled
curl "http://localhost:9200/_xpack?pretty" | grep machine_learning

# Check job errors
curl "http://localhost:9200/_ml/anomaly_detectors/error-rate-anomaly/_stats?pretty" | grep error

# Common fixes:
# 1. Increase model memory limit
# 2. Fix datafeed query
# 3. Ensure data exists in indices
```

### No Anomalies Detected

**Causes:**
- Insufficient data (need baseline)
- Anomaly score threshold too high
- Actual data is normal
- Job misconfigured

**Solutions:**
- Wait for baseline establishment
- Lower threshold temporarily
- Generate test spike
- Review detector configuration

### High Memory Usage

```bash
# Check memory per job
curl "http://localhost:9200/_ml/anomaly_detectors/_stats?human&pretty"

# Reduce memory:
# 1. Decrease bucket span
# 2. Remove detectors
# 3. Limit partition field cardinality
# 4. Set model_memory_limit lower
```

## 📚 Additional Resources

- [Elasticsearch ML Documentation](https://www.elastic.co/guide/en/machine-learning/current/)
- [ML Function Reference](https://www.elastic.co/guide/en/machine-learning/current/ml-functions.html)
- [ML Tuning Guide](https://www.elastic.co/guide/en/machine-learning/current/ml-configuring.html)
