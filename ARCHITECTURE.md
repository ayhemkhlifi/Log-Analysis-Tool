# Real-Time Log Analysis System - Architecture

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          LOG SOURCES                                     │
├──────────────┬──────────────┬──────────────┬──────────────┬─────────────┤
│ Application  │    Nginx     │   System     │  Error Logs  │   Custom    │
│    Logs      │    Logs      │   Logs       │              │    Apps     │
└──────┬───────┴──────┬───────┴──────┬───────┴──────┬───────┴──────┬──────┘
       │              │              │              │              │
       │              │              │              │              │
       └──────────────┴──────────────┴──────────────┴──────────────┘
                                    │
                                    ▼
                    ┌───────────────────────────────┐
                    │         FILEBEAT              │
                    │  (Log Shipper/Forwarder)      │
                    │  - Monitors log files         │
                    │  - Ships to Logstash          │
                    │  - Handles backpressure       │
                    └───────────┬───────────────────┘
                                │
                                │ (TCP/Beats Protocol)
                                ▼
                    ┌───────────────────────────────┐
                    │         LOGSTASH              │
                    │   (ETL Processing Engine)     │
                    ├───────────────────────────────┤
                    │  INPUT:                       │
                    │  - Beats input (port 5044)    │
                    │  - TCP input (port 5000)      │
                    │                               │
                    │  FILTERS:                     │
                    │  - Grok patterns              │
                    │  - Date parsing               │
                    │  - Mutate fields              │
                    │  - GeoIP enrichment           │
                    │  - Drop malformed logs        │
                    │                               │
                    │  OUTPUT:                      │
                    │  - Elasticsearch              │
                    └───────────┬───────────────────┘
                                │
                                │ (HTTP/REST - Port 9200)
                                ▼
                    ┌───────────────────────────────┐
                    │      ELASTICSEARCH            │
                    │   (Search & Analytics)        │
                    ├───────────────────────────────┤
                    │  - Index Management           │
                    │  - ILM Policies               │
                    │  - Data Storage               │
                    │  - Aggregations               │
                    │  - ML Anomaly Detection       │
                    │  - Alerting Engine            │
                    └───────────┬───────────────────┘
                                │
                                │ (HTTP/REST - Port 9200)
                                ▼
                    ┌───────────────────────────────┐
                    │          KIBANA               │
                    │  (Visualization & UI)         │
                    ├───────────────────────────────┤
                    │  - Dashboards                 │
                    │  - Visualizations             │
                    │  - ML Job Management          │
                    │  - Alert Management           │
                    │  - Log Explorer               │
                    └───────────┬───────────────────┘
                                │
                                │ (HTTP - Port 5601)
                                ▼
                    ┌───────────────────────────────┐
                    │      END USERS / OPS          │
                    │  - View Dashboards            │
                    │  - Investigate Logs           │
                    │  - Configure Alerts           │
                    └───────────────────────────────┘
```

## 🔧 Component Responsibilities

### 1. **Filebeat** (Log Shipper)
- **Purpose**: Lightweight agent for forwarding and centralizing log data
- **Responsibilities**:
  - Monitor log file directories
  - Read new log entries in real-time
  - Ship logs to Logstash via Beats protocol
  - Handle backpressure when Logstash is busy
  - Maintain state to resume after restarts
- **Port**: Outputs to Logstash on port 5044

### 2. **Logstash** (ETL Processing Engine)
- **Purpose**: Server-side data processing pipeline
- **Responsibilities**:
  - **INPUT**: Receive logs from Filebeat, TCP, UDP sources
  - **FILTER**: Parse, transform, enrich log data
    - Apply Grok patterns for structured extraction
    - Parse timestamps and normalize dates
    - Enrich with GeoIP data
    - Add metadata (hostname, environment)
    - Drop malformed or unwanted logs
  - **OUTPUT**: Send processed logs to Elasticsearch
- **Ports**: 
  - 5044 (Beats input)
  - 5000 (TCP input)
  - 9600 (Monitoring API)

### 3. **Elasticsearch** (Search & Storage)
- **Purpose**: Distributed search and analytics engine
- **Responsibilities**:
  - Store indexed log documents
  - Provide real-time search capabilities
  - Execute aggregation queries
  - Run Machine Learning jobs for anomaly detection
  - Manage Index Lifecycle (ILM)
  - Execute alerting rules
- **Ports**: 
  - 9200 (HTTP REST API)
  - 9300 (Node communication)

### 4. **Kibana** (Visualization & Management)
- **Purpose**: Analytics and visualization platform
- **Responsibilities**:
  - Provide web UI for Elasticsearch
  - Create and display dashboards
  - Visualize log data (charts, maps, tables)
  - Manage ML jobs
  - Configure and view alerts
  - Explore logs with Discover
  - Dev Tools for queries
- **Port**: 5601 (HTTP)

## 📊 Data Flow

1. **Log Generation**: Applications, servers, and services generate logs
2. **Collection**: Filebeat monitors log files and collects new entries
3. **Shipping**: Filebeat forwards logs to Logstash
4. **Processing**: Logstash parses, filters, and enriches logs
5. **Indexing**: Elasticsearch stores processed logs in indices
6. **Analysis**: ML jobs detect anomalies in real-time
7. **Alerting**: Alert rules trigger notifications for critical events
8. **Visualization**: Kibana dashboards display metrics and insights
9. **Investigation**: Operators use Kibana to investigate issues

## 🗂️ Project Folder Structure

```
Log-Analysis-Tool/
│
├── docker-compose.yml                 # Main orchestration file
├── .env                               # Environment variables
├── README.md                          # Project documentation
├── ARCHITECTURE.md                    # This file
│
├── logstash/
│   ├── pipeline/
│   │   ├── logstash.conf             # Main pipeline configuration
│   │   ├── nginx-pipeline.conf       # Nginx-specific pipeline
│   │   ├── app-pipeline.conf         # Application log pipeline
│   │   └── system-pipeline.conf      # System log pipeline
│   ├── patterns/
│   │   └── custom-patterns           # Custom Grok patterns
│   └── config/
│       ├── logstash.yml              # Logstash settings
│       └── pipelines.yml             # Multiple pipeline definitions
│
├── elasticsearch/
│   ├── config/
│   │   └── elasticsearch.yml         # ES configuration
│   ├── templates/
│   │   ├── logs-template.json        # Index template for logs
│   │   └── metrics-template.json     # Index template for metrics
│   ├── ilm/
│   │   └── logs-ilm-policy.json      # Index lifecycle policy
│   └── queries/
│       ├── search-queries.json       # Example search queries
│       └── aggregations.json         # Aggregation examples
│
├── kibana/
│   ├── config/
│   │   └── kibana.yml                # Kibana configuration
│   ├── dashboards/
│   │   └── export.ndjson             # Exported dashboards
│   └── saved-objects/
│       └── visualizations.ndjson     # Saved visualizations
│
├── filebeat/
│   ├── config/
│   │   └── filebeat.yml              # Filebeat configuration
│   └── modules/
│       └── nginx.yml                 # Nginx module config
│
├── logs/
│   ├── application/
│   │   └── app.log                   # Sample application logs
│   ├── nginx/
│   │   ├── access.log                # Nginx access logs
│   │   └── error.log                 # Nginx error logs
│   ├── system/
│   │   └── syslog                    # System logs
│   └── errors/
│       └── error.log                 # Application error logs
│
├── ml-jobs/
│   ├── anomaly-detection.json        # ML job definition
│   ├── error-spike-detection.json    # Error rate anomaly
│   └── unusual-ip-detection.json     # Geographic anomaly
│
├── alerts/
│   ├── rules/
│   │   ├── error-rate-alert.json     # High error rate alert
│   │   ├── disk-space-alert.json     # Disk space alert
│   │   └── anomaly-alert.json        # ML anomaly alert
│   └── actions/
│       ├── email-action.json         # Email notification config
│       └── slack-action.json         # Slack notification config
│
├── scripts/
│   ├── generate-logs.py              # Generate test logs
│   ├── test-pipeline.sh              # Test the pipeline
│   ├── setup-indices.sh              # Create indices and templates
│   ├── import-dashboards.sh          # Import Kibana dashboards
│   └── verify-ingestion.py           # Verify log ingestion
│
└── docs/
    ├── setup-guide.md                # Setup instructions
    ├── troubleshooting.md            # Common issues
    └── queries-reference.md          # Useful queries
```

## 🔄 Communication Patterns

### Filebeat → Logstash
- **Protocol**: Beats Protocol (over TCP)
- **Port**: 5044
- **Features**: 
  - Compressed transmission
  - Acknowledgment of delivery
  - Automatic retry on failure
  - Backpressure handling

### Logstash → Elasticsearch
- **Protocol**: HTTP/REST
- **Port**: 9200
- **Method**: Bulk API for batch indexing
- **Features**:
  - Retry on failure
  - Document routing
  - Index template application

### Kibana → Elasticsearch
- **Protocol**: HTTP/REST
- **Port**: 9200
- **Features**:
  - Query DSL
  - Aggregations
  - ML API access
  - Alerting API

## 🚀 Scalability Considerations

### Horizontal Scaling
- **Elasticsearch**: Multi-node cluster with sharding
- **Logstash**: Multiple Logstash instances behind load balancer
- **Filebeat**: One per log source (automatically distributed)

### Vertical Scaling
- Increase JVM heap for Elasticsearch (50% of RAM, max 32GB)
- Increase Logstash worker threads
- Optimize filter pipelines

### High Availability
- Elasticsearch cluster with replica shards
- Load balancing for Logstash instances
- Filebeat registry for state persistence

## 🔒 Security Features

- X-Pack security (authentication, authorization)
- TLS/SSL encryption for all communications
- Role-based access control (RBAC)
- API key authentication
- Audit logging

## 📈 Performance Optimization

- Index lifecycle management (hot-warm-cold architecture)
- Shard optimization (primary + replicas)
- Bulk indexing in Logstash
- Filter optimization (use tags, conditionals)
- Query caching in Elasticsearch
