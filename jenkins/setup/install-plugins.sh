#!/bin/bash
set -euo pipefail

JENKINS_URL="http://localhost:8080"
CLI_JAR="/tmp/jenkins-cli.jar"

PLUGINS=(
  git
  workflow-aggregator
  pipeline-stage-view
  credentials-binding
  google-oauth-plugin
  docker-workflow
  slack
  sonar
  junit
  blueocean
  configuration-as-code
)

echo "✅ Downloading Jenkins CLI"
curl -fsSL "${JENKINS_URL}/jnlpJars/jenkins-cli.jar" -o "${CLI_JAR}"

echo "✅ Installing plugins"
java -jar "${CLI_JAR}" -s "${JENKINS_URL}" install-plugin "${PLUGINS[@]}" -restart

echo "✅ Waiting for Jenkins restart"
for i in {1..60}; do
  if curl -fsS "${JENKINS_URL}/login" >/dev/null 2>&1; then
    echo "✅ Jenkins is back online"
    exit 0
  fi
  sleep 5
done

echo "❌ Jenkins did not come back online in expected time"
exit 1
