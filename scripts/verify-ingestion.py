#!/usr/bin/env python3
"""
Verify Log Ingestion Script
Checks if logs are being ingested into Elasticsearch
"""

import requests
import json
import time
from datetime import datetime
import sys

ELASTICSEARCH_URL = "http://localhost:9200"
KIBANA_URL = "http://localhost:5601"

def check_elasticsearch_health():
    """Check if Elasticsearch is running and healthy"""
    try:
        response = requests.get(f"{ELASTICSEARCH_URL}/_cluster/health")
        health = response.json()
        status = health['status']
        
        print(f"🏥 Elasticsearch Health: {status.upper()}")
        print(f"   Nodes: {health['number_of_nodes']}")
        print(f"   Active Shards: {health['active_shards']}")
        
        return status in ['yellow', 'green']
    except Exception as e:
        print(f"❌ Error checking Elasticsearch health: {e}")
        return False

def check_kibana_status():
    """Check if Kibana is running"""
    try:
        response = requests.get(f"{KIBANA_URL}/api/status")
        status = response.json()
        
        print(f"📊 Kibana Status: {status['status']['overall']['level'].upper()}")
        return status['status']['overall']['level'] == 'available'
    except Exception as e:
        print(f"❌ Error checking Kibana status: {e}")
        return False

def get_index_stats(index_pattern="logs-*"):
    """Get statistics for log indices"""
    try:
        response = requests.get(f"{ELASTICSEARCH_URL}/{index_pattern}/_count")
        count = response.json()['count']
        
        print(f"\n📈 Total documents in {index_pattern}: {count:,}")
        
        # Get detailed stats per index
        response = requests.get(f"{ELASTICSEARCH_URL}/_cat/indices/{index_pattern}?v&h=index,docs.count,store.size&s=index")
        print(f"\n{response.text}")
        
        return count
    except Exception as e:
        print(f"❌ Error getting index stats: {e}")
        return 0

def get_recent_logs(index_pattern="logs-*", size=10):
    """Get recent log entries"""
    try:
        query = {
            "size": size,
            "sort": [{"@timestamp": {"order": "desc"}}],
            "_source": ["@timestamp", "log_level", "severity", "message", "component"]
        }
        
        response = requests.post(
            f"{ELASTICSEARCH_URL}/{index_pattern}/_search",
            headers={"Content-Type": "application/json"},
            data=json.dumps(query)
        )
        
        hits = response.json()['hits']['hits']
        
        print(f"\n📝 Recent {size} log entries:")
        print("-" * 80)
        
        for hit in hits:
            source = hit['_source']
            timestamp = source.get('@timestamp', 'N/A')
            level = source.get('log_level', 'N/A')
            component = source.get('component', 'N/A')
            message = source.get('message', source.get('log_message', 'N/A'))
            
            # Truncate long messages
            if len(message) > 100:
                message = message[:97] + "..."
            
            print(f"{timestamp} | {level:8s} | {component:20s} | {message}")
        
        print("-" * 80)
        
        return len(hits)
    except Exception as e:
        print(f"❌ Error getting recent logs: {e}")
        return 0

def get_error_count(index_pattern="logs-*", time_range="1h"):
    """Get error count in specified time range"""
    try:
        query = {
            "query": {
                "bool": {
                    "must": [
                        {"term": {"log_level": "ERROR"}},
                        {"range": {"@timestamp": {"gte": f"now-{time_range}"}}}
                    ]
                }
            }
        }
        
        response = requests.post(
            f"{ELASTICSEARCH_URL}/{index_pattern}/_count",
            headers={"Content-Type": "application/json"},
            data=json.dumps(query)
        )
        
        count = response.json()['count']
        print(f"\n⚠️  Errors in last {time_range}: {count:,}")
        
        return count
    except Exception as e:
        print(f"❌ Error getting error count: {e}")
        return 0

def get_ingestion_rate(index_pattern="logs-*", duration=10):
    """Calculate log ingestion rate"""
    try:
        print(f"\n⏱️  Measuring ingestion rate over {duration} seconds...")
        
        # Get initial count
        response = requests.get(f"{ELASTICSEARCH_URL}/{index_pattern}/_count")
        initial_count = response.json()['count']
        
        # Wait
        time.sleep(duration)
        
        # Get final count
        response = requests.get(f"{ELASTICSEARCH_URL}/{index_pattern}/_count")
        final_count = response.json()['count']
        
        # Calculate rate
        new_logs = final_count - initial_count
        rate = new_logs / duration
        
        print(f"   New logs: {new_logs}")
        print(f"   Rate: {rate:.2f} logs/second")
        
        return rate
    except Exception as e:
        print(f"❌ Error measuring ingestion rate: {e}")
        return 0

def check_logstash_pipeline():
    """Check Logstash pipeline stats"""
    try:
        response = requests.get("http://localhost:9600/_node/stats/pipelines")
        stats = response.json()
        
        pipelines = stats.get('pipelines', {})
        
        print(f"\n🔄 Logstash Pipeline Stats:")
        for pipeline_name, pipeline_stats in pipelines.items():
            events = pipeline_stats.get('events', {})
            print(f"   Pipeline: {pipeline_name}")
            print(f"      In: {events.get('in', 0):,}")
            print(f"      Out: {events.get('out', 0):,}")
            print(f"      Filtered: {events.get('filtered', 0):,}")
            print(f"      Duration (ms): {events.get('duration_in_millis', 0):,}")
        
        return True
    except Exception as e:
        print(f"⚠️  Could not check Logstash stats: {e}")
        return False

def main():
    """Main verification function"""
    print("=" * 80)
    print("🔍 ELK Stack Log Ingestion Verification")
    print("=" * 80)
    print()
    
    # Check services
    print("🔍 Checking services...")
    es_ok = check_elasticsearch_health()
    kb_ok = check_kibana_status()
    
    if not es_ok:
        print("\n❌ Elasticsearch is not healthy. Please check the service.")
        sys.exit(1)
    
    print()
    
    # Check Logstash
    check_logstash_pipeline()
    
    # Get index stats
    total_logs = get_index_stats()
    
    if total_logs == 0:
        print("\n⚠️  No logs found in Elasticsearch.")
        print("   Have you started log generation? Run: python scripts/generate-logs.py")
        sys.exit(0)
    
    # Get error count
    get_error_count(time_range="1h")
    
    # Get recent logs
    get_recent_logs(size=10)
    
    # Measure ingestion rate
    print("\n" + "=" * 80)
    response = input("\nMeasure current ingestion rate? (y/n): ")
    if response.lower() == 'y':
        get_ingestion_rate(duration=10)
    
    print("\n" + "=" * 80)
    print("✅ Verification completed!")
    print("=" * 80)
    print()
    print("📊 View dashboards: http://localhost:5601")
    print("🔍 Explore logs: http://localhost:5601/app/discover")
    print("🤖 ML Jobs: http://localhost:5601/app/ml")
    print()

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\n\n⚠️  Verification interrupted by user")
        sys.exit(0)
