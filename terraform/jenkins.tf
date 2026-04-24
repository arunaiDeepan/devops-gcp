resource "google_compute_firewall" "allow_jenkins_http" {
  count   = var.environment == "qa" ? 1 : 0
  name    = "allow-jenkins-http"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["8080"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["jenkins-server"]
}

resource "google_compute_firewall" "allow_jenkins_ssh" {
  count   = var.environment == "qa" ? 1 : 0
  name    = "allow-jenkins-ssh"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.ssh_source_ranges
  target_tags   = ["jenkins-server"]
}

resource "google_compute_instance" "jenkins_vm" {
  count        = var.environment == "qa" ? 1 : 0
  name         = "jenkins-vm"
  machine_type = var.jenkins_machine_type
  zone         = var.zone
  tags         = ["jenkins-server"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
      size  = var.jenkins_boot_disk_size_gb
    }
  }

  network_interface {
    network = "default"
    access_config {}
  }

  metadata_startup_script = replace(<<-EOT
    #!/bin/bash
    set -euo pipefail
    export DEBIAN_FRONTEND=noninteractive

    apt-get update -y
    apt-get install -y fontconfig openjdk-21-jre docker.io maven git curl gnupg ca-certificates wget

    mkdir -p /etc/apt/keyrings
    wget -O /etc/apt/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
    echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | tee /etc/apt/sources.list.d/jenkins.list > /dev/null

    apt-get update -y
    apt-get install -y jenkins

    systemctl enable docker
    systemctl start docker
    usermod -aG docker jenkins || true

    systemctl enable jenkins
    systemctl restart jenkins
  EOT
  , "\r", "")

  service_account {
    email  = google_service_account.jenkins_sa.email
    scopes = ["cloud-platform"]
  }
}
