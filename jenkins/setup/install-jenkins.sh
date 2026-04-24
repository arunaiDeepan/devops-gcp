#!/bin/bash
set -euo pipefail

echo "✅ Starting Jenkins installation"
export DEBIAN_FRONTEND=noninteractive

sudo apt-get update -y
sudo apt-get install -y openjdk-17-jdk docker.io maven git curl gnupg ca-certificates

if [ ! -f /usr/share/keyrings/jenkins-keyring.asc ]; then
  curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee /usr/share/keyrings/jenkins-keyring.asc >/dev/null
fi

if [ ! -f /etc/apt/sources.list.d/jenkins.list ]; then
  echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | sudo tee /etc/apt/sources.list.d/jenkins.list >/dev/null
fi

sudo apt-get update -y
sudo apt-get install -y jenkins

sudo systemctl enable docker
sudo systemctl start docker

if ! id -nG jenkins | tr ' ' '\n' | grep -q '^docker$'; then
  sudo usermod -aG docker jenkins
fi

sudo systemctl enable jenkins
sudo systemctl restart jenkins

sleep 5
if [ -f /var/lib/jenkins/secrets/initialAdminPassword ]; then
  echo "✅ Initial admin password:"
  sudo cat /var/lib/jenkins/secrets/initialAdminPassword
else
  echo "❌ Jenkins initial password file not found"
fi

echo "✅ Access Jenkins at http://EXTERNAL_IP:8080"
