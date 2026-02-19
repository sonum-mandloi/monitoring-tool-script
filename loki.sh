# Loki

# 🔹 What is it? Log aggregation system
# 🔹 Main Work: Collects and stores logs

# Promtail

# 🔹 What is it? Log shipping agent for Loki
# 🔹 Main Work: Collects logs from servers and sends them to Loki
# Step 1 — Create Directories
sudo mkdir -p /opt/loki
cd /opt/loki

# Step 2 — Download Loki
wget https://github.com/grafana/loki/releases/latest/download/loki-linux-amd64.zip

# unzip install
sudo apt install unzip -y
unzip loki-linux-amd64.zip

# Rename and make executable:
mv loki-linux-amd64 loki
chmod +x loki

# test
./loki --version

 

# ✅ Step 3 — Download Promtail
wget https://github.com/grafana/loki/releases/latest/download/promtail-linux-amd64.zip
unzip promtail-linux-amd64.zip


# Rename and make executable:
mv promtail-linux-amd64 promtail
chmod +x promtail

# test
./promtail --version


# Step 4 — Create Loki Config File

sudo tee /opt/loki/loki-config.yml > /dev/null <<EOF
auth_enabled: false

server:
  http_listen_port: 3100

common:
  path_prefix: /opt/loki/data
  storage:
    filesystem:
      chunks_directory: /opt/loki/data/chunks
      rules_directory: /opt/loki/data/rules
  replication_factor: 1
  ring:
    instance_addr: 127.0.0.1
    kvstore:
      store: inmemory

schema_config:
  configs:
    - from: 2024-01-01
      store: tsdb
      object_store: filesystem
      schema: v13
      index:
        prefix: index_
        period: 24h

limits_config:
  allow_structured_metadata: true

EOF

# Step 5 — Start Loki (Test Run)
# cd /opt/loki
# ./loki -config.file=loki-config.yml
# Check in browser:
# http://SERVER-IP:3100/ready

# ✅ Step 6 — Create Promtail Config

sudo tee /opt/loki/promtail-config.yml > /dev/null <<EOF

server:
  http_listen_port: 9080

positions:
  filename: /opt/loki/positions.yaml

clients:
  - url: http://localhost:3100/loki/api/v1/push

scrape_configs:
  - job_name: system
    static_configs:
      - targets:
          - localhost
        labels:
          job: varlogs
          __path__: /var/log/*.log

EOF

# Step 7 — Start Promtail (Test Run)
# cd /opt/loki
# ./promtail -config.file=promtail-config.yml

# ✅ Step 8 — Create Systemd Service for Loki (Auto Start)

sudo tee /etc/systemd/system/loki.service > /dev/null <<EOF

[Unit]
Description=Loki Log Aggregation
After=network.target

[Service]
ExecStart=/opt/loki/loki -config.file=/opt/loki/loki-config.yml
Restart=always

[Install]
WantedBy=multi-user.target

EOF

# Enable & start:
sudo systemctl daemon-reload
sudo systemctl enable loki
sudo systemctl start loki
sudo systemctl status loki


# ✅ Step 9 — Create Systemd Service for Promtail

sudo tee /etc/systemd/system/promtail.service > /dev/null <<EOF

[Unit]
Description=Promtail Log Collector
After=network.target

[Service]
ExecStart=/opt/loki/promtail -config.file=/opt/loki/promtail-config.yml
Restart=always

[Install]
WantedBy=multi-user.target

EOF

# Enable & start:
sudo systemctl daemon-reload
sudo systemctl enable promtail
sudo systemctl start promtail
sudo systemctl status promtail


# ✅ Step 10 — Verify Logs
systemctl status loki
systemctl status promtail
