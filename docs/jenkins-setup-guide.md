# Jenkins Setup Guide (GCP VM)

## Step 1 - Create GCE VM

```bash
gcloud compute instances create jenkins-vm \
  --project=YOUR_PROJECT_ID \
  --zone=us-central1-a \
  --machine-type=e2-medium \
  --image-family=debian-11 \
  --image-project=debian-cloud \
  --boot-disk-size=30GB \
  --tags=jenkins-server \
  --scopes=cloud-platform
```

## Step 2 - Open firewall

```bash
gcloud compute firewall-rules create allow-jenkins \
  --project=YOUR_PROJECT_ID \
  --allow=tcp:8080 \
  --target-tags=jenkins-server \
  --description="Allow Jenkins web UI"
```

## Step 3 - SSH and run install script

```bash
gcloud compute scp jenkins/setup/install-jenkins.sh jenkins-vm:~/ --project=YOUR_PROJECT_ID --zone=us-central1-a
gcloud compute ssh jenkins-vm --project=YOUR_PROJECT_ID --zone=us-central1-a -- 'chmod +x install-jenkins.sh && sudo ./install-jenkins.sh'
```

## Step 4 - Install plugins

```bash
gcloud compute scp jenkins/setup/install-plugins.sh jenkins-vm:~/ --project=YOUR_PROJECT_ID --zone=us-central1-a
gcloud compute ssh jenkins-vm --project=YOUR_PROJECT_ID --zone=us-central1-a -- 'chmod +x install-plugins.sh && sudo ./install-plugins.sh'
```

## Step 5 - Configure credentials in Jenkins UI

Create these credentials under **Manage Jenkins -> Credentials -> (global)**:

1. `gcp-sa-key` - **Secret file** - Upload Jenkins CI service-account JSON key.
2. `mongo-uri-qa` - **Secret text** - QA MongoDB URI.
3. `mongo-uri-staging` - **Secret text** - Staging MongoDB URI.
4. `mongo-uri-prod` - **Secret text** - Production MongoDB URI.
5. `slack-token` - **Secret text** - Slack bot token for `slackSend`.
6. `sonar-token` - **Secret text** - SonarQube token.

## Step 6 - Create pipeline job

- **New Item** -> **Pipeline** -> name: `devopslab-sync-service-pipeline`
- Pipeline definition: **Pipeline script from SCM**
- SCM: **Git**, repo URL, branch: `*/develop`
- Script path: `jenkins/Jenkinsfile`

## Step 7 - Configure GCP auth

Activate service account on VM:

```bash
gcloud compute ssh jenkins-vm --project=YOUR_PROJECT_ID --zone=us-central1-a -- \
  'gcloud auth activate-service-account --key-file=/path/to/sa-key.json'
```

Or attach a service account during VM creation (preferred):

```bash
# Add --service-account=jenkins-sa@PROJECT.iam.gserviceaccount.com to create command
```
