# Troubleshooting Guide for ELK Log Analysis System

## 🔍 Common Issues and Solutions

### 1. Docker Services

#### Issue: Elasticsearch won't start
**Symptoms:**
- Container keeps restarting
- Error: "max virtual memory areas vm.max_map_count [65530] is too low"

**Solutions:**
```bash
# Linux
sudo sysctl -w vm.max_map_count=262144

# macOS/Windows (WSL2)
wsl -d docker-desktop
sysctl -w vm.max_map_count=262144

# Make permanent (Linux)
echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p
```

#### Issue: Out of memory errors
**Symptoms:**
- Elasticsearch crashes
- "OutOfMemoryError: Java heap space"

**Solutions:**
```bash
# Increase Docker memory limit to 8GB+
# Docker Desktop → Settings → Resources → Memory

# Reduce JVM heap in docker-compose.yml
ES_JAVA_OPTS=-Xms1g -Xmx1g  # Instead of 2g
```

#### Issue: Port conflicts
**Symptoms:**
- "Bind for 0.0.0.0:9200 failed: port is already allocated"

**Solutions:**
```bash
# Find process using port
netstat -ano | findstr :9200  # Windows
lsof -i :9200                  # Linux/macOS

# Stop conflicting service or change port in docker-compose.yml
```

### 2. Log Ingestion

#### Issue: No logs appearing in Elasticsearch
**Diagnosis steps:**
```bash
# 1. Check Filebeat is running
docker-compose ps filebeat

# 2. View Filebeat logs
docker-compose logs filebeat | grep ERROR

# 3. Check if files exist
docker-compose exec filebeat ls -la /logs/application/

# 4. Test Logstash connection
docker-compose exec filebeat filebeat test output

# 5. Check Elasticsearch indices
curl http://localhost:9200/_cat/indices?v
```

**Common causes:**
- Log files don't exist or are empty
- File paths wrong in filebeat.yml
- Logstash not accepting connections
- Grok parsing failures

**Solutions:**
```bash
# Generate test logs
python scripts/generate-logs.py --duration 30

# Check Logstash is receiving
docker-compose logs logstash | grep "Beats inputs"

# Check for grok failures
curl "http://localhost:9200/logs-*/_search?q=tags:_grokparsefailure&size=10&pretty"
```

#### Issue: Logs ingested but can't see in Kibana
**Solutions:**
```bash
# 1. Verify data exists
curl http://localhost:9200/logs-*/_count

# 2. Check time range in Kibana (top right)
# Set to "Last 1 hour" or appropriate range

# 3. Refresh field list
# Kibana → Management → Index Patterns → logs-* → Refresh

# 4. Check index pattern
# Ensure logs-* pattern exists and includes @timestamp
```

### 3. Performance Issues

#### Issue: Slow search queries
**Diagnosis:**
```bash
# Check cluster health
curl http://localhost:9200/_cluster/health?pretty

# Check slow queries
curl http://localhost:9200/_nodes/stats/indices/search?pretty
```

**Solutions:**
- Reduce time range in queries
- Add more specific filters
- Increase shard count for large indices
- Optimize Logstash filters
- Add more Elasticsearch nodes

#### Issue: High CPU/Memory usage
**Monitoring:**
```bash
# Docker stats
docker stats

# Elasticsearch node stats
curl http://localhost:9200/_nodes/stats?pretty
```

**Solutions:**
```bash
# Reduce JVM heap
ES_JAVA_OPTS=-Xms1g -Xmx1g

# Reduce Logstash workers
# In logstash.yml:
pipeline.workers: 2

# Implement aggressive ILM
# Delete logs after 30 days instead of 90
```

### 4. Machine Learning Issues

#### Issue: ML jobs not running
**Diagnosis:**
```bash
# Check ML job status
curl "http://localhost:9200/_ml/anomaly_detectors/_stats?pretty"

# Check datafeed status
curl "http://localhost:9200/_ml/datafeeds/_stats?pretty"
```

**Solutions:**
```bash
# Ensure ML is enabled
# In elasticsearch.yml:
xpack.ml.enabled: true

# Open job
curl -X POST "http://localhost:9200/_ml/anomaly_detectors/error-rate-anomaly/_open"

# Start datafeed
curl -X POST "http://localhost:9200/_ml/datafeeds/datafeed-error-rate-anomaly/_start"

# Check for errors
curl "http://localhost:9200/_ml/anomaly_detectors/error-rate-anomaly/_stats?pretty" | grep error
```

#### Issue: No anomalies detected
**Causes:**
- Not enough data (need 24h+ for baseline)
- Anomaly score threshold too high
- Data pattern is actually normal

**Solutions:**
- Generate test spike: `python scripts/generate-logs.py --spike`
- Lower anomaly score threshold (try 50 instead of 75)
- Wait longer for baseline establishment
- Review ML job configuration

### 5. Alerting Issues

#### Issue: Alerts not firing
**Diagnosis:**
```bash
# Check alert rule status
# Kibana → Stack Management → Rules

# Test connector
# Stack Management → Connectors → Test
```

**Common causes:**
- Threshold not exceeded
- Alert disabled
- Connector misconfigured
- Throttle period active

**Solutions:**
```bash
# Generate test data exceeding threshold
python scripts/generate-logs.py --error-rate 0.8

# Check alert execution history
# Kibana → Stack Management → Rules → [Your Rule] → Execution history

# Test email/Slack configuration
# Send test notification from connector settings
```

#### Issue: Email alerts not sending
**Solutions:**
```bash
# Verify SMTP settings in .env
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password  # NOT regular password!

# For Gmail, enable "Less secure app access" or use App Password
# https://myaccount.google.com/apppasswords

# Test SMTP connection
telnet smtp.gmail.com 587
```

### 6. Data Quality Issues

#### Issue: Grok parsing failures
**Diagnosis:**
```bash
# Find failed parses
curl "http://localhost:9200/logs-*/_search?q=tags:_grokparsefailure&pretty&size=5"
```

**Solutions:**
```bash
# View raw messages
# Kibana → Discover → Filter: tags:_grokparsefailure

# Test Grok patterns
# Kibana → Dev Tools → Grok Debugger

# Update logstash.conf with correct pattern
# Restart Logstash
docker-compose restart logstash
```

#### Issue: Wrong field types
**Symptoms:**
- Can't create visualizations
- Aggregations fail
- "Fielddata is disabled on text fields"

**Solutions:**
```bash
# Check field mapping
curl "http://localhost:9200/logs-*/_mapping?pretty"

# Delete and recreate indices (DEV ONLY!)
curl -X DELETE "http://localhost:9200/logs-*"
bash scripts/setup-indices.sh

# Update index template
curl -X PUT "http://localhost:9200/_index_template/logs-template" \
  -H 'Content-Type: application/json' \
  -d @elasticsearch/templates/logs-template.json
```

### 7. Kibana Issues

#### Issue: Kibana won't load
**Solutions:**
```bash
# Check Kibana logs
docker-compose logs kibana

# Common issue: Waiting for Elasticsearch
# Wait 2-3 minutes after starting Elasticsearch

# Clear Kibana cache
docker-compose stop kibana
docker volume rm log-analysis-tool_kibana_data
docker-compose up -d kibana
```

#### Issue: Dashboards empty
**Solutions:**
- Check time range (last 24 hours)
- Verify data exists: `curl http://localhost:9200/logs-*/_count`
- Refresh index pattern
- Re-import dashboard
- Generate test logs

### 8. Networking Issues

#### Issue: Services can't communicate
**Diagnosis:**
```bash
# Check network
docker network ls
docker network inspect log-analysis-tool_elk

# Test connectivity
docker-compose exec logstash curl http://elasticsearch:9200
docker-compose exec filebeat curl http://logstash:5044
```

**Solutions:**
```bash
# Recreate network
docker-compose down
docker-compose up -d

# Check firewall rules
# Ensure Docker networks are allowed
```

### 9. Disk Space Issues

#### Issue: Disk full errors
**Diagnosis:**
```bash
# Check disk usage
df -h

# Check Docker volumes
docker system df -v
```

**Solutions:**
```bash
# Clean up Docker
docker system prune -a --volumes

# Implement aggressive ILM
# Edit elasticsearch/ilm/logs-ilm-policy.json
# Reduce retention from 90d to 30d

# Delete old indices manually
curl -X DELETE "http://localhost:9200/logs-*-2023.*"
```

## 🆘 Emergency Procedures

### Complete Reset (Nuclear Option)
```bash
# WARNING: Deletes ALL data
docker-compose down -v
rm -rf logs/*/*.log
rm -rf elasticsearch/data/*
docker-compose up -d
bash scripts/setup-indices.sh
python scripts/generate-logs.py --duration 60
```

### Backup Before Reset
```bash
# Backup Elasticsearch data
docker cp elasticsearch:/usr/share/elasticsearch/data ./backup/

# Export Kibana saved objects
# Kibana → Management → Saved Objects → Export All

# Backup configurations
tar -czf configs-backup.tar.gz logstash/ elasticsearch/ kibana/ filebeat/
```

## 📞 Getting Help

### Diagnostic Information to Collect

```bash
# System info
docker --version
docker-compose --version
python --version

# Service status
docker-compose ps

# Service logs
docker-compose logs > all-logs.txt

# Elasticsearch health
curl http://localhost:9200/_cluster/health?pretty > es-health.txt

# Indices info
curl http://localhost:9200/_cat/indices?v > indices.txt

# Create diagnostic bundle
tar -czf diagnostics.tar.gz all-logs.txt es-health.txt indices.txt
```

### Where to Get Help

1. **Project Issues**: GitHub Issues
2. **Elastic Community**: https://discuss.elastic.co/
3. **Stack Overflow**: Tag `elasticsearch`, `logstash`, `kibana`
4. **Documentation**: See README.md and ARCHITECTURE.md

## 🔧 Useful Commands Reference

### Docker
```bash
# View all logs
docker-compose logs -f

# Restart specific service
docker-compose restart elasticsearch

# Check resource usage
docker stats

# Enter container
docker-compose exec elasticsearch bash
```

### Elasticsearch
```bash
# Cluster health
curl http://localhost:9200/_cluster/health?pretty

# List indices
curl http://localhost:9200/_cat/indices?v

# Count documents
curl http://localhost:9200/logs-*/_count

# Delete index
curl -X DELETE http://localhost:9200/logs-test-*
```

### Debugging
```bash
# Enable debug logging in Logstash
# Add to logstash.yml:
log.level: debug

# View Elasticsearch slow logs
docker-compose exec elasticsearch tail -f /usr/share/elasticsearch/logs/elk-log-analysis_index_search_slowlog.json

# Monitor in real-time
watch -n 1 'curl -s http://localhost:9200/_cat/indices?v | head -20'
```
