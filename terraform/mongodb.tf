# -----------------------------------------------------------------------------
# MongoDB: Dedicated GCE VM running MongoDB 7 in Docker
# - Internal-only (no external IP) on the custom VPC
# - Cloud Ops Agent for CPU/memory/disk monitoring
# - Auth enabled; password supplied via random_password or var.mongo_password
# -----------------------------------------------------------------------------

# ---------- random password (used when var.mongo_password is empty) ----------

resource "random_password" "mongo" {
  length  = 24
  special = false
}

locals {
  mongo_password = var.mongo_password != "" ? var.mongo_password : random_password.mongo.result
  mongo_user     = "syncuser"
  mongo_dbs      = { qa = "syncdb_qa", staging = "syncdb_staging", prod = "syncdb_prod" }
}

# ---------- service account (minimal: logs + monitoring only) ----------------

resource "google_service_account" "mongo_sa" {
  account_id   = "${local.name_prefix}-mongo-sa"
  display_name = "${local.name_prefix} MongoDB VM service account"
}

resource "google_project_iam_member" "mongo_log_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.mongo_sa.email}"
}

resource "google_project_iam_member" "mongo_metric_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.mongo_sa.email}"
}

# ---------- firewall: allow 27017 from VPC connector + subnet only -----------

resource "google_compute_firewall" "allow_mongo" {
  name    = "${local.name_prefix}-allow-mongo"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["27017"]
  }

  # VPC connector CIDR (10.8.0.0/28) + subnet CIDR (10.0.0.0/24)
  source_ranges = ["10.8.0.0/28", "10.0.0.0/24"]
  target_tags   = ["mongo-server"]
}

# ---------- the VM itself ----------------------------------------------------

resource "google_compute_instance" "mongo_vm" {
  name         = "${local.name_prefix}-mongo-vm"
  machine_type = var.mongo_vm_machine_type
  zone         = var.zone
  tags         = ["mongo-server"]

  labels = local.common_labels

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 20
      type  = "pd-standard"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet.self_link
    # No access_config → no external IP (internal only)
  }

  metadata_startup_script = replace(<<-EOT
    #!/bin/bash
    set -euo pipefail
    export DEBIAN_FRONTEND=noninteractive

    # ---- install Docker ----
    apt-get update -y
    apt-get install -y ca-certificates curl gnupg
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    chmod a+r /etc/apt/keyrings/docker.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian $(. /etc/os-release && echo $VERSION_CODENAME) stable" > /etc/apt/sources.list.d/docker.list
    apt-get update -y
    apt-get install -y docker-ce docker-ce-cli containerd.io

    systemctl enable docker
    systemctl start docker

    # ---- persistent data directory ----
    mkdir -p /data/mongodb

    # ---- run MongoDB 7 with auth ----
    docker rm -f mongodb 2>/dev/null || true
    docker run -d \
      --name mongodb \
      --restart=always \
      -p 27017:27017 \
      -v /data/mongodb:/data/db \
      -e MONGO_INITDB_ROOT_USERNAME=admin \
      -e MONGO_INITDB_ROOT_PASSWORD='${local.mongo_password}' \
      mongo:7 --auth

    # ---- wait for MongoDB to start ----
    for i in $(seq 1 30); do
      docker exec mongodb mongosh --quiet --eval "db.adminCommand('ping')" 2>/dev/null && break
      sleep 2
    done

    # ---- create application user + databases ----
    docker exec mongodb mongosh -u admin -p '${local.mongo_password}' --authenticationDatabase admin --eval '
      ["syncdb_qa", "syncdb_staging", "syncdb_prod"].forEach(function(dbName) {
        db = db.getSiblingDB(dbName);
        if (db.getUser("${local.mongo_user}") === null) {
          db.createUser({
            user: "${local.mongo_user}",
            pwd: "${local.mongo_password}",
            roles: [{ role: "readWrite", db: dbName }]
          });
        }
      });
    '

    # ---- install Cloud Ops Agent (monitoring + logging) ----
    curl -sSO https://dl.google.com/cloudagents/add-google-cloud-ops-agent-repo.sh
    bash add-google-cloud-ops-agent-repo.sh --also-install
    systemctl enable google-cloud-ops-agent
    systemctl start google-cloud-ops-agent

    echo "✅ MongoDB VM setup complete"
  EOT
  , "\r", "")

  service_account {
    email  = google_service_account.mongo_sa.email
    scopes = ["cloud-platform"]
  }

  # Ensure the subnet exists before we place the VM
  depends_on = [google_compute_subnetwork.subnet]
}
