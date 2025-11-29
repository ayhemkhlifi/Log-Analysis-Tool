# Quick Start Guide

## 🚀 Get Up and Running in 5 Minutes

This guide will help you get the ELK Log Analysis System running quickly.

## Prerequisites Check

Before starting, ensure you have:
- ✅ Docker Desktop installed and running
- ✅ At least 8GB RAM allocated to Docker
- ✅ 10GB free disk space
- ✅ Ports 5601, 9200, 5044 available

## Step-by-Step Setup

### 1. Clone and Navigate (30 seconds)

```bash
cd "Log Analysis Tool"
```

### 2. Configure Environment (1 minute)

```bash
# Copy environment template
copy .env.example .env

# (Optional) Edit .env with your preferred settings
# For quick start, defaults are fine
```

### 3. Start the Stack (2 minutes)

```bash
# Start all services
docker-compose up -d

# This will pull images and start:
# - Elasticsearch
# - Logstash  
# - Kibana
# - Filebeat
```

**Expected output:**
```
Creating network "log-analysis-tool_elk" ... done
Creating volume "log-analysis-tool_elasticsearch_data" ... done
Creating elasticsearch ... done
Creating logstash ... done
Creating kibana ... done
Creating filebeat ... done
```

### 4. Wait for Services (1-2 minutes)

```bash
# Check status (wait until all are "healthy")
docker-compose ps

# Expected:
# elasticsearch ... Up (healthy)
# logstash ... Up (healthy)
# kibana ... Up (healthy)
# filebeat ... Up
```

**Quick health check:**
```powershell
# Check Elasticsearch
curl http://localhost:9200/_cluster/health

# Check Kibana (wait for "available")
curl http://localhost:5601/api/status
```

### 5. Generate Test Logs (30 seconds)

```bash
# Generate 60 seconds of test logs
python scripts/generate-logs.py --duration 60 --rate 10
```

You should see:
```
🚀 Starting log generation...
⏱️  Duration: 60 seconds
📊 Rate: 10 logs/second
⏳ Generated 100 logs... (10s elapsed)
⏳ Generated 200 logs... (20s elapsed)
...
✅ Log generation completed!
```

### 6. Access Kibana (30 seconds)

1. Open browser: **http://localhost:5601**
2. Click **Explore on my own** (skip tutorial)

### 7. Create Index Pattern (1 minute)

1. Click menu → **Stack Management**
2. Under "Kibana", click **Index Patterns**
3. Click **Create index pattern**
4. Index pattern: `logs-*`
5. Click **Next step**
6. Time field: `@timestamp`
7. Click **Create index pattern**

### 8. View Your Logs! (30 seconds)

1. Click menu → **Discover**
2. You should see your logs!
3. Use time picker (top right) to adjust time range
4. Try searching: `ERROR` or `PaymentService`

## 🎉 You're Done!

Your ELK stack is now running and ingesting logs!

## What's Next?

### Explore the Data

**Try these searches in Discover:**
```
log_level:ERROR
component:PaymentService
response_code:>=500
client_ip:198.51.100.23
```

### View Dashboards

1. Menu → **Dashboard**
2. Import provided dashboards:
   - Stack Management → Saved Objects → Import
   - Select files from `kibana/dashboards/`

### Set Up Anomaly Detection

```bash
# Run ML jobs setup script
bash scripts/setup-ml-jobs.sh

# Or manually in Kibana:
# Machine Learning → Anomaly Detection → Create job
```

### Configure Alerts

1. Stack Management → **Rules and Connectors**
2. Create connector (Email/Slack)
3. Create alert rule
4. Test with error spike: `python scripts/generate-logs.py --spike`

## Quick Commands Reference

```bash
# View logs
docker-compose logs -f

# Stop everything
docker-compose down

# Start everything
docker-compose up -d

# Restart specific service
docker-compose restart logstash

# Check health
curl http://localhost:9200/_cluster/health

# Count logs
curl http://localhost:9200/logs-*/_count

# Generate more logs
python scripts/generate-logs.py --duration 300
```

## Troubleshooting Quick Fixes

### Services won't start
```bash
# Increase Docker memory to 8GB+
# Docker Desktop → Settings → Resources → Memory

# Try clean start
docker-compose down -v
docker-compose up -d
```

### No logs showing
```bash
# Check if logs exist
docker-compose exec filebeat ls -la /logs/application/

# Regenerate logs
python scripts/generate-logs.py --duration 60

# Check Logstash
docker-compose logs logstash | grep ERROR
```

### Kibana loading forever
```bash
# Wait 2-3 minutes for first startup
# Check logs
docker-compose logs kibana

# Elasticsearch must be ready first
curl http://localhost:9200/_cluster/health
```

## Getting Help

- **Full documentation**: See [README.md](README.md)
- **Troubleshooting**: See [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)
- **Architecture**: See [ARCHITECTURE.md](ARCHITECTURE.md)

## Next Steps

1. ✅ **Read the full [README.md](README.md)**
2. ✅ **Import dashboards** from `kibana/dashboards/`
3. ✅ **Set up ML jobs** for anomaly detection
4. ✅ **Configure alerts** for your team
5. ✅ **Customize** Logstash filters for your logs

---

**🎓 Learning Resources:**
- Elasticsearch: https://www.elastic.co/guide/en/elasticsearch/reference/current/
- Kibana: https://www.elastic.co/guide/en/kibana/current/
- Logstash: https://www.elastic.co/guide/en/logstash/current/
