# Gunicorn configuration file
# /opt/acessi/gunicorn_config.py

import multiprocessing

# Server socket
bind = "127.0.0.1:5000"
backlog = 2048

# Worker processes
workers = multiprocessing.cpu_count() * 2 + 1
worker_class = "sync"
worker_connections = 1000
timeout = 60
keepalive = 2

# Restart workers after this many requests, to prevent memory leaks
max_requests = 1000
max_requests_jitter = 100

# Preload application code before forking worker processes
preload_app = True

# Logging
errorlog = "/var/log/acessi/error.log"
accesslog = "/var/log/acessi/access.log"
loglevel = "info"

# Process naming
proc_name = "acessi_ml"

# Server mechanics
daemon = False
pidfile = "/opt/acessi/acessi.pid"
tmp_upload_dir = "/tmp"