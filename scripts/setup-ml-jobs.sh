#!/bin/bash

#==============================================================================
# Setup ML Jobs Script
# Automates creation and startup of Machine Learning jobs
#==============================================================================

set -e

ELASTICSEARCH_HOST="${ELASTICSEARCH_HOST:-localhost:9200}"
ML_JOBS_DIR="ml-jobs"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}ML Jobs Setup${NC}"
echo -e "${GREEN}================================${NC}"
echo ""

# Wait for Elasticsearch
echo -e "${YELLOW}⏳ Waiting for Elasticsearch...${NC}"
until curl -s "http://${ELASTICSEARCH_HOST}/_cluster/health" | grep -q '"status":"yellow"\|"status":"green"'; do
    echo "   Waiting..."
    sleep 5
done
echo -e "${GREEN}✅ Elasticsearch ready!${NC}"
echo ""

# Check if ML is enabled
echo -e "${YELLOW}🔍 Checking ML capability...${NC}"
if curl -s "http://${ELASTICSEARCH_HOST}/_xpack" | grep -q '"available":true'; then
    echo -e "${GREEN}✅ ML is available${NC}"
else
    echo -e "${RED}❌ ML is not available. Check xpack.ml.enabled in elasticsearch.yml${NC}"
    exit 1
fi
echo ""

# List of ML jobs to create
ML_JOBS=(
    "error-rate-anomaly"
    "response-time-anomaly"
    "unusual-access-pattern"
    "auth-failure-anomaly"
)

# Create and start each job
for job in "${ML_JOBS[@]}"; do
    echo -e "${YELLOW}📊 Setting up ML job: $job${NC}"
    
    # Check if job exists
    if curl -s "http://${ELASTICSEARCH_HOST}/_ml/anomaly_detectors/$job" | grep -q "resource_not_found"; then
        echo "   Creating job..."
        
        # Create job
        response=$(curl -s -X PUT "http://${ELASTICSEARCH_HOST}/_ml/anomaly_detectors/$job" \
          -H 'Content-Type: application/json' \
          -d @${ML_JOBS_DIR}/${job}.json)
        
        if echo "$response" | grep -q "\"acknowledged\":true\|\"job_id\":\"$job\""; then
            echo "   ✅ Job created"
        else
            echo "   ⚠️  Job creation failed: $response"
            continue
        fi
    else
        echo "   ℹ️  Job already exists"
    fi
    
    # Open job
    echo "   Opening job..."
    curl -s -X POST "http://${ELASTICSEARCH_HOST}/_ml/anomaly_detectors/$job/_open" > /dev/null
    
    # Start datafeed
    echo "   Starting datafeed..."
    datafeed_response=$(curl -s -X POST "http://${ELASTICSEARCH_HOST}/_ml/datafeeds/datafeed-$job/_start")
    
    if echo "$datafeed_response" | grep -q "\"started\":true"; then
        echo -e "   ${GREEN}✅ ML job $job is running${NC}"
    else
        echo -e "   ${YELLOW}⚠️  Datafeed start: $datafeed_response${NC}"
    fi
    
    echo ""
done

# Summary
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}✅ ML Jobs Setup Complete!${NC}"
echo -e "${GREEN}================================${NC}"
echo ""
echo -e "View jobs: ${YELLOW}http://localhost:5601/app/ml${NC}"
echo ""
echo -e "${YELLOW}Note: Jobs need 24-48 hours to establish baseline${NC}"
echo -e "${YELLOW}Generate test data: python scripts/generate-logs.py${NC}"
