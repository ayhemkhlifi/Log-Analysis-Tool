#!/usr/bin/env python3
"""
Log Generator Script for ELK Stack Testing
Generates realistic log entries for application, nginx, and system logs
"""

import random
import time
from datetime import datetime, timedelta
import json
import os
import sys

# Configuration
LOG_DIR = "logs"
APP_LOG = os.path.join(LOG_DIR, "application", "app.log")
NGINX_ACCESS_LOG = os.path.join(LOG_DIR, "nginx", "access.log")
NGINX_ERROR_LOG = os.path.join(LOG_DIR, "nginx", "error.log")
SYSTEM_LOG = os.path.join(LOG_DIR, "system", "syslog")
ERROR_LOG = os.path.join(LOG_DIR, "errors", "error.log")

# Sample data
USERS = ["john.doe", "jane.smith", "bob.martin", "alice.johnson", "charlie.brown", "david.wilson"]
USER_IDS = [1001, 1002, 1003, 1004, 1005, 1006]
COMPONENTS = ["UserService", "OrderService", "PaymentService", "AuthService", "DatabaseService", 
              "CacheService", "NotificationService", "SearchService", "ReportService"]
LOG_LEVELS = ["INFO", "WARN", "ERROR", "CRITICAL"]
IPS = ["192.168.1.45", "10.0.2.15", "172.16.0.10", "203.0.113.45", "198.51.100.23", "192.0.2.100"]
API_ENDPOINTS = ["/api/auth/login", "/api/orders", "/api/products", "/api/user/profile", 
                 "/api/payments", "/api/search", "/api/reports"]
HTTP_METHODS = ["GET", "POST", "PUT", "DELETE"]
USER_AGENTS = [
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)",
    "Mozilla/5.0 (X11; Linux x86_64)",
    "Mozilla/5.0 (iPhone; CPU iPhone OS 14_0 like Mac OS X)",
    "curl/7.68.0",
    "python-requests/2.25.1"
]

ERRORS = [
    "Connection timeout",
    "Database deadlock detected",
    "Insufficient storage space",
    "Payment gateway timeout",
    "Invalid credentials",
    "JWT token expired",
    "Rate limit exceeded"
]

def timestamp():
    """Generate ISO timestamp"""
    return datetime.utcnow().strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"

def generate_application_log(error_rate=0.1):
    """Generate application log entry"""
    level = random.choice(LOG_LEVELS) if random.random() > (1 - error_rate) else "INFO"
    component = random.choice(COMPONENTS)
    user_id = random.choice(USER_IDS)
    username = random.choice(USERS)
    ip = random.choice(IPS)
    response_time = random.randint(50, 500) if level == "INFO" else random.randint(500, 5000)
    
    if level == "ERROR" or level == "CRITICAL":
        error = random.choice(ERRORS)
        return f"{timestamp()} {level} [{component}] {error} - userId={user_id}, ip={ip}"
    else:
        action = random.choice(["login successful", "order created", "payment processed", "profile updated"])
        return f"{timestamp()} {level} [{component}] User {action} - userId={user_id}, username={username}, ip={ip}, responseTime={response_time}ms"

def generate_nginx_access_log():
    """Generate Nginx access log entry"""
    ip = random.choice(IPS)
    user = random.choice(USERS) if random.random() > 0.5 else "-"
    method = random.choice(HTTP_METHODS)
    endpoint = random.choice(API_ENDPOINTS)
    status = random.choices([200, 201, 204, 400, 401, 404, 500, 503], 
                           weights=[70, 10, 5, 5, 3, 3, 2, 2])[0]
    bytes_sent = random.randint(100, 50000)
    response_time = random.uniform(0.01, 3.0)
    user_agent = random.choice(USER_AGENTS)
    
    dt = datetime.utcnow().strftime("%d/%b/%Y:%H:%M:%S +0000")
    return f'{ip} - {user} [{dt}] "{method} {endpoint} HTTP/1.1" {status} {bytes_sent} "-" "{user_agent}" {response_time:.3f}'

def generate_nginx_error_log():
    """Generate Nginx error log entry"""
    errors = [
        "upstream timed out",
        "connection refused while connecting to upstream",
        "no live upstreams",
        "limiting requests, excess",
        "client intended to send too large body"
    ]
    error = random.choice(errors)
    ip = random.choice(IPS)
    pid = random.randint(10000, 99999)
    tid = random.randint(10000, 99999)
    conn_id = random.randint(100, 9999)
    
    dt = datetime.utcnow().strftime("%Y/%m/%d %H:%M:%S")
    return f'{dt} [error] {pid}#{tid}: *{conn_id} {error}, client: {ip}, server: api.example.com'

def generate_system_log():
    """Generate system log entry"""
    programs = ["kernel", "sshd", "systemd", "docker", "cron"]
    program = random.choice(programs)
    pid = random.randint(1000, 99999)
    
    messages = {
        "kernel": ["Out of memory: Kill process", "TCP: request_sock_TCP: Possible SYN flooding"],
        "sshd": ["Accepted publickey for admin", "Failed password for invalid user"],
        "systemd": ["Started service", "Service failed", "Stopped service"],
        "docker": ["Container started", "Container stopped", "Error getting container stats"],
        "cron": ["CMD (/usr/local/bin/backup.sh)", "CMD (/opt/app/cleanup.sh)"]
    }
    
    message = random.choice(messages[program])
    dt = datetime.utcnow().strftime("%b %d %H:%M:%S")
    return f'{dt} webserver {program}[{pid}]: {message}'

def generate_error_log():
    """Generate detailed error log with stack trace"""
    exceptions = [
        "java.net.SocketTimeoutException: Connect timed out",
        "com.mysql.cj.jdbc.exceptions.CommunicationsException: Communications link failure",
        "java.io.IOException: No space left on device",
        "javax.mail.MessagingException: Could not connect to SMTP host"
    ]
    
    component = random.choice(COMPONENTS)
    exception = random.choice(exceptions)
    
    dt = datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S")
    log = f"[{dt}] ERROR [com.example.{component.lower()}.{component}] {exception}\n"
    log += f"    at com.example.{component.lower()}.{component}.process({component}.java:{random.randint(50, 500)})\n"
    log += f"Transaction ID: TXN-{random.randint(10000, 99999)}\n\n"
    return log

def write_logs(duration_seconds=60, logs_per_second=10, error_rate=0.1):
    """Generate and write logs for specified duration"""
    print(f"🚀 Starting log generation...")
    print(f"⏱️  Duration: {duration_seconds} seconds")
    print(f"📊 Rate: {logs_per_second} logs/second")
    print(f"⚠️  Error rate: {error_rate * 100}%")
    print(f"📁 Output directory: {LOG_DIR}")
    print()
    
    # Ensure directories exist
    os.makedirs(os.path.dirname(APP_LOG), exist_ok=True)
    os.makedirs(os.path.dirname(NGINX_ACCESS_LOG), exist_ok=True)
    os.makedirs(os.path.dirname(SYSTEM_LOG), exist_ok=True)
    os.makedirs(os.path.dirname(ERROR_LOG), exist_ok=True)
    
    total_logs = 0
    start_time = time.time()
    
    try:
        while time.time() - start_time < duration_seconds:
            iteration_start = time.time()
            
            # Generate logs
            for _ in range(logs_per_second):
                # Application logs (40%)
                if random.random() < 0.4:
                    with open(APP_LOG, 'a') as f:
                        f.write(generate_application_log(error_rate) + '\n')
                    total_logs += 1
                
                # Nginx access logs (35%)
                if random.random() < 0.35:
                    with open(NGINX_ACCESS_LOG, 'a') as f:
                        f.write(generate_nginx_access_log() + '\n')
                    total_logs += 1
                
                # System logs (15%)
                if random.random() < 0.15:
                    with open(SYSTEM_LOG, 'a') as f:
                        f.write(generate_system_log() + '\n')
                    total_logs += 1
                
                # Error logs (5%)
                if random.random() < error_rate * 0.5:
                    with open(NGINX_ERROR_LOG, 'a') as f:
                        f.write(generate_nginx_error_log() + '\n')
                    total_logs += 1
                
                # Detailed error logs (5%)
                if random.random() < error_rate * 0.5:
                    with open(ERROR_LOG, 'a') as f:
                        f.write(generate_error_log())
                    total_logs += 1
            
            # Calculate sleep time to maintain rate
            elapsed = time.time() - iteration_start
            sleep_time = max(0, 1.0 - elapsed)
            time.sleep(sleep_time)
            
            # Progress update
            if int(time.time() - start_time) % 10 == 0:
                print(f"⏳ Generated {total_logs} logs... ({int(time.time() - start_time)}s elapsed)")
    
    except KeyboardInterrupt:
        print("\n⚠️  Log generation interrupted by user")
    
    print(f"\n✅ Log generation completed!")
    print(f"📈 Total logs generated: {total_logs}")
    print(f"⏱️  Total time: {time.time() - start_time:.2f} seconds")
    print(f"📊 Average rate: {total_logs / (time.time() - start_time):.2f} logs/second")

def generate_spike(duration_seconds=30, spike_multiplier=10):
    """Generate a spike in errors for testing anomaly detection"""
    print(f"🔥 Generating ERROR SPIKE for {duration_seconds} seconds...")
    write_logs(duration_seconds=duration_seconds, logs_per_second=50, error_rate=0.5)

if __name__ == "__main__":
    import argparse
    
    parser = argparse.ArgumentParser(description="Generate logs for ELK Stack testing")
    parser.add_argument("--duration", type=int, default=60, help="Duration in seconds (default: 60)")
    parser.add_argument("--rate", type=int, default=10, help="Logs per second (default: 10)")
    parser.add_argument("--error-rate", type=float, default=0.1, help="Error rate 0.0-1.0 (default: 0.1)")
    parser.add_argument("--spike", action="store_true", help="Generate error spike for anomaly testing")
    
    args = parser.parse_args()
    
    if args.spike:
        generate_spike()
    else:
        write_logs(duration_seconds=args.duration, logs_per_second=args.rate, error_rate=args.error_rate)
