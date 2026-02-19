
# Grafana

# 🔹 What is it? Visualization & Dashboard tool
# 🔹 Main Work: Displays data in graphs and dashboards

# Install Grafana Labs Grafana

# Step 1 — Add Repo

sudo apt-get install -y software-properties-common

# Step 2 — Add Grafana GPG key (new secure method)

wget -qO- https://packages.grafana.com/gpg.key \
 | gpg --dearmor \
 | sudo tee /usr/share/keyrings/grafana.gpg > /dev/null

# Step 3 — Add repo with signed-by option
echo "deb [signed-by=/usr/share/keyrings/grafana.gpg] https://packages.grafana.com/oss/deb stable main" \
 | sudo tee /etc/apt/sources.list.d/grafana.list

# Step 4 — Update packages

sudo apt update

# Step 5 — Install Grafana

sudo apt install grafana -y

# Step 6 — Start & Enable Service

sudo systemctl daemon-reload
sudo systemctl enable grafana-server
sudo systemctl start grafana-server



# Step 7 — Access Grafana UI open in browser

# http://<EC2-PUBLIC-IP>:3000

cd ..

sudo systemctl status grafana-server


# Default login:
# username: admin
# password: admin

# know your grafana ui is open 
