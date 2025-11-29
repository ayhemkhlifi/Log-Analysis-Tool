#!/bin/bash

#==============================================================================
# ELK Stack Setup Script
# Sets up Elasticsearch indices, templates, and ILM policies
#==============================================================================

set -e

ELASTICSEARCH_HOST="${ELASTICSEARCH_HOST:-localhost:9200}"
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}ELK Stack Setup Script${NC}"
echo -e "${GREEN}================================${NC}"
echo ""

# Wait for Elasticsearch to be ready
echo -e "${YELLOW}⏳ Waiting for Elasticsearch to be ready...${NC}"
until curl -s "http://${ELASTICSEARCH_HOST}/_cluster/health" | grep -q '"status":"yellow"\|"status":"green"'; do
    echo "   Waiting for Elasticsearch..."
    sleep 5
done
echo -e "${GREEN}✅ Elasticsearch is ready!${NC}"
echo ""

# Create ILM Policy
echo -e "${YELLOW}📋 Creating Index Lifecycle Management (ILM) policy...${NC}"
curl -X PUT "http://${ELASTICSEARCH_HOST}/_ilm/policy/logs-lifecycle-policy" \
  -H 'Content-Type: application/json' \
  -d '{
    "policy": {
      "phases": {
        "hot": {
          "min_age": "0ms",
          "actions": {
            "rollover": {
              "max_size": "50gb",
              "max_age": "1d",
              "max_docs": 10000000
            },
            "set_priority": {
              "priority": 100
            }
          }
        },
        "warm": {
          "min_age": "7d",
          "actions": {
            "shrink": {
              "number_of_shards": 1
            },
            "forcemerge": {
              "max_num_segments": 1
            },
            "set_priority": {
              "priority": 50
            }
          }
        },
        "cold": {
          "min_age": "30d",
          "actions": {
            "set_priority": {
              "priority": 0
            },
            "freeze": {}
          }
        },
        "delete": {
          "min_age": "90d",
          "actions": {
            "delete": {}
          }
        }
      }
    }
  }'
echo -e "\n${GREEN}✅ ILM policy created${NC}\n"

# Create Index Template
echo -e "${YELLOW}📝 Creating index template for logs...${NC}"
curl -X PUT "http://${ELASTICSEARCH_HOST}/_index_template/logs-template" \
  -H 'Content-Type: application/json' \
  -d '{
    "index_patterns": ["logs-*"],
    "priority": 100,
    "template": {
      "settings": {
        "number_of_shards": 2,
        "number_of_replicas": 1,
        "index.lifecycle.name": "logs-lifecycle-policy",
        "index.lifecycle.rollover_alias": "logs",
        "refresh_interval": "5s"
      },
      "mappings": {
        "properties": {
          "@timestamp": {
            "type": "date"
          },
          "log_level": {
            "type": "keyword"
          },
          "severity": {
            "type": "keyword"
          },
          "message": {
            "type": "text"
          },
          "component": {
            "type": "keyword"
          },
          "client_ip": {
            "type": "ip"
          },
          "response_code": {
            "type": "short"
          },
          "response_time": {
            "type": "float"
          },
          "geoip": {
            "properties": {
              "location": {
                "type": "geo_point"
              }
            }
          }
        }
      }
    }
  }'
echo -e "\n${GREEN}✅ Index template created${NC}\n"

# Create initial indices with aliases
echo -e "${YELLOW}📂 Creating initial indices...${NC}"

indices=("logs-application" "logs-nginx-access" "logs-nginx-error" "logs-system" "logs-errors")

for index in "${indices[@]}"; do
    echo "   Creating ${index}-000001..."
    curl -X PUT "http://${ELASTICSEARCH_HOST}/${index}-000001" \
      -H 'Content-Type: application/json' \
      -d "{
        \"aliases\": {
          \"${index}\": {
            \"is_write_index\": true
          }
        }
      }"
    echo ""
done

echo -e "${GREEN}✅ Initial indices created${NC}\n"

# Verify setup
echo -e "${YELLOW}🔍 Verifying setup...${NC}"
echo "ILM Policies:"
curl -s "http://${ELASTICSEARCH_HOST}/_ilm/policy" | grep -o '"logs-lifecycle-policy"'
echo ""
echo "Index Templates:"
curl -s "http://${ELASTICSEARCH_HOST}/_index_template/logs-template" | grep -o '"name":"logs-template"'
echo ""
echo "Indices:"
curl -s "http://${ELASTICSEARCH_HOST}/_cat/indices/logs-*?v"
echo ""

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}✅ Setup completed successfully!${NC}"
echo -e "${GREEN}================================${NC}"
echo ""
echo -e "Next steps:"
echo -e "1. Start generating logs: ${YELLOW}python scripts/generate-logs.py${NC}"
echo -e "2. View dashboards: ${YELLOW}http://localhost:5601${NC}"
echo -e "3. Check indices: ${YELLOW}curl http://localhost:9200/_cat/indices?v${NC}"
