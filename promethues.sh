# Prometheus

# 🔹 What is it? Monitoring & Alerting system
# 🔹 Main Work: Collects and stores metrics

# Node Exporter

# 🔹 What is it? A Prometheus exporter (agent)
# 🔹 Main Work: Collects server hardware/system metrics


# download and install prometeus, node_exporter and grafana 
# Step 1 — Create Prometheus User

sudo useradd --no-create-home --shell /bin/false prometheus


#  Step 2 — Create Required Directories

sudo mkdir -p /etc/prometheus
sudo mkdir -p /var/lib/prometheus

# Step 3 — Download Prometheus

wget https://github.com/prometheus/prometheus/releases/download/v3.9.1/prometheus-3.9.1.linux-amd64.tar.gz

# Extract

tar -xvf prometheus-3.9.1.linux-amd64.tar.gz
cd prometheus-3.9.1.linux-amd64

# Step 4 — Copy Binaries

sudo cp -Rf prometheus /usr/local/bin/
sudo cp -Rf promtool /usr/local/bin/
sudo cp -Rf prometheus.yml /etc/prometheus

# Step 6 — Set Permissions

sudo chown -R prometheus:prometheus /etc/prometheus
sudo chown -R prometheus:prometheus /var/lib/prometheus

# Step 7 — Create Systemd Service

sudo tee /etc/systemd/system/prometheus.service > /dev/null <<EOF
[Unit]
Description=Prometheus
After=network.target

[Service]
User=prometheus
Group=prometheus
Type=simple
ExecStart=/usr/local/bin/prometheus \
  --config.file /etc/prometheus/prometheus.yml \
  --storage.tsdb.path /var/lib/prometheus

[Install]
WantedBy=multi-user.target
EOF


# Step 8 — Start Prometheus

sudo systemctl daemon-reload
sudo systemctl enable prometheus
sudo systemctl start prometheus



# Open browser:
# http://SERVER-IP:9090

cd ..


# 🔹 Install Node Exporter (Server Metrics)


wget https://github.com/prometheus/node_exporter/releases/download/v1.10.2/node_exporter-1.10.2.linux-amd64.tar.gz

tar -xvf node_exporter-1.10.2.linux-amd64.tar.gz
cd node_exporter-1.10.2.linux-amd64

# Copy Binary
sudo cp node_exporter /usr/local/bin/

# Create Service

sudo tee /etc/systemd/system/node_exporter.service > /dev/null <<EOF
[Unit]
Description=Node Exporter
After=network.target

[Service]
User=node_exporter
Group=node_exporter
Type=simple
ExecStart=/usr/local/bin/node_exporter

[Install]
WantedBy=multi-user.target

EOF

# Start

sudo systemctl daemon-reload
sudo systemctl enable node_exporter
sudo systemctl start node_exporter

# test

# http://SERVER-IP:9100/metrics

cd ..

sudo tee /etc/prometheus/prometheus.yml > /dev/null <<EOF
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: "prometheus"
    static_configs:
      - targets: ["localhost:9090"]

  - job_name: "node"
    static_configs:
      - targets: ["localhost:9100"]
EOF
      # Restart
 sudo systemctl restart prometheus

sudo systemctl status prometheus
sudo systemctl status node_exporter