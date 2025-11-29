#!/bin/bash

#==============================================================================
# Import Kibana Dashboards Script
# Imports saved objects including dashboards, visualizations, and index patterns
#==============================================================================

set -e

KIBANA_HOST="${KIBANA_HOST:-localhost:5601}"
DASHBOARD_DIR="kibana/dashboards"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}Kibana Dashboard Import${NC}"
echo -e "${GREEN}================================${NC}"
echo ""

# Wait for Kibana to be ready
echo -e "${YELLOW}⏳ Waiting for Kibana to be ready...${NC}"
until curl -s "http://${KIBANA_HOST}/api/status" | grep -q '"level":"available"'; do
    echo "   Waiting for Kibana..."
    sleep 5
done
echo -e "${GREEN}✅ Kibana is ready!${NC}"
echo ""

# Create index pattern if it doesn't exist
echo -e "${YELLOW}📋 Creating index pattern...${NC}"
curl -X POST "http://${KIBANA_HOST}/api/saved_objects/index-pattern/logs-*" \
  -H 'kbn-xsrf: true' \
  -H 'Content-Type: application/json' \
  -d '{
    "attributes": {
      "title": "logs-*",
      "timeFieldName": "@timestamp"
    }
  }' 2>/dev/null || echo "Index pattern may already exist"
echo ""

# Import dashboards
if [ -d "$DASHBOARD_DIR" ]; then
    echo -e "${YELLOW}📊 Importing dashboards...${NC}"
    
    for file in "$DASHBOARD_DIR"/*.json; do
        if [ -f "$file" ]; then
            filename=$(basename "$file")
            echo "   Importing $filename..."
            
            curl -X POST "http://${KIBANA_HOST}/api/saved_objects/_import?overwrite=true" \
              -H 'kbn-xsrf: true' \
              --form file="@$file" \
              2>/dev/null && echo "   ✅ $filename imported" || echo "   ⚠️  $filename import failed"
        fi
    done
else
    echo -e "${RED}❌ Dashboard directory not found: $DASHBOARD_DIR${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}✅ Import completed!${NC}"
echo -e "${GREEN}================================${NC}"
echo ""
echo -e "View dashboards: ${YELLOW}http://${KIBANA_HOST}/app/dashboards${NC}"
