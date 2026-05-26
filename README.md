# Automated Jenkins Job Triggered by Access Log Size

## Project Overview

This project demonstrates an automated log management system using:

- Jenkins
- Shell Scripting
- AWS EC2
- AWS S3
- Cron Jobs
- Linux Administration

The system continuously monitors an Apache access log file.  
Whenever the log file size exceeds a defined threshold, a Jenkins pipeline is automatically triggered.

The Jenkins pipeline then:

1. Uploads the log file to Amazon S3
2. Verifies successful upload
3. Creates a local backup
4. Clears the original log file
5. Maintains automation logs

This project simulates a real-world DevOps log archival and storage management solution.

---

# Problem Statement

Large application logs can consume server storage and reduce system performance.

Manual log maintenance is:
- Time-consuming
- Error-prone
- Not scalable

This project automates the entire process using Jenkins and AWS.

---

# Project Architecture

![](./img/Architecture%20Dig.png)

---

# Technologies Used

| Technology | Purpose |
|---|---|
| Ubuntu Linux | Operating System |
| Apache2 | Generates access logs |
| Shell Script | Monitoring automation |
| Jenkins | CI/CD automation |
| AWS EC2 | Cloud servers |
| AWS S3 | Cloud storage |
| AWS CLI | AWS service interaction |
| IAM | Secure AWS access |
| Cron Jobs | Scheduling |
| SSH | Secure communication |

---

# AWS Infrastructure Setup

## EC2 Instances Used

### 1. Jenkins Server

Purpose:
- Runs Jenkins
- Executes Jenkins pipeline
- Automates log archival workflow

![](./img/Screenshot%202026-05-25%20211856.png)

---

### 2. App Server

Purpose:
- Hosts Apache server
- Generates access logs
- Runs monitoring script

![](./img/Screenshot%202026-05-25%20211846.png)

---

# Step 1 - Launch Jenkins Server

## Create EC2 Instance

- AMI: Ubuntu 24.04
- Instance Type: t2.micro or t2.small
- Storage: 20GB
- Security Group:
  - SSH (22)
  - Custom TCP (8080)

---

# Step 2 - Install Jenkins

## Update Packages

```bash
sudo apt update
```

## Install Java

```bash
sudo apt install openjdk-17-jdk -y
```

## Verify Java

```bash
java -version
```

---

## Install Jenkins

```bash
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee \
  /usr/share/keyrings/jenkins-keyring.asc > /dev/null

echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
  https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null

sudo apt update

sudo apt install jenkins -y
```

---

## Start Jenkins

```bash
sudo systemctl start jenkins
sudo systemctl enable jenkins
```

---

## Check Jenkins Status

```bash
sudo systemctl status jenkins
```

![](./img/Screenshot%202026-05-25%20211828.png)

---

## Install AWS CLI on Jenkins Server

AWS CLI was installed on the Jenkins Server to verify AWS connectivity and support AWS administrative operations.

```bash
sudo apt install awscli -y
```

## Verify AWS CLI

```bash
aws --version
```

![](./img/Screenshot%202026-05-25%20212557.png)

---

# Step 3 - Access Jenkins

Open browser:

```text
http://<JENKINS_PUBLIC_IP>:8080
```

Get admin password:

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Complete Jenkins setup.

Install suggested plugins.

---

# Step 4 - Install Required Jenkins Plugins

Go to:

```text
Manage Jenkins → Plugins
```

Install:

- SSH Agent Plugin
- Email Extension Plugin
- Pipeline Stage View

---

# Step 5 - Launch App Server

## Create Second EC2 Instance

- Ubuntu 24.04
- t2.micro
- 20GB Storage

Security Group:
- SSH (22)
- HTTP (80)

---

# Step 6 - Install Apache on App Server

```bash
sudo apt update
sudo apt install apache2 -y
```

Start Apache:

```bash
sudo systemctl start apache2
sudo systemctl enable apache2
```

![](./img/Screenshot%202026-05-25%20213307.png)

---

# Step 7 - Verify Apache Access Logs

Check log file:

```bash
ls -lh /var/log/apache2/access.log
```

![](./img/Screenshot%202026-05-25%20213416.png)

---

# Step 8 - Install AWS CLI on App Server

```bash
sudo apt install awscli -y
```

Verify:

```bash
aws --version
```

![](./img/Screenshot%202026-05-25%20221531.png)

This confirms that AWS CLI is successfully installed on the App Server and ready for AWS S3 operations.

Additional verification screenshot:

![](./img/Screenshot%202026-05-26%20084640.png)

---

# Step 9 - Configure AWS CLI

```bash
aws configure
```

Provide:
- AWS Access Key
- AWS Secret Key
- Region
- Output format

The AWS credentials used here belong to an IAM User with S3 access permissions.

This IAM User enables secure communication between:
- App Server
- Jenkins Pipeline
- AWS S3

IAM User creation screenshot:

![](./img/Screenshot%202026-05-25%20212915.png)

---

# Step 10 - Create S3 Bucket

Open AWS S3 Console.

Create bucket:

```text
aftab-log-archive-2026
```

![](./img/Screenshot%202026-05-25%20212652.png)

---

## Verify S3 Access from Jenkins Server

After configuring AWS CLI, S3 access was verified from the Jenkins Server.

```bash
aws s3 ls
```

This confirms:
- AWS CLI configuration is successful
- IAM permissions are working correctly
- Jenkins Server can communicate with AWS S3

![](./img/Screenshot%202026-05-25%20213037.png)

---

# Step 11 - Configure Passwordless SSH

## Generate SSH Key on Jenkins Server

```bash
ssh-keygen
```

---

## Copy Public Key

Display public key:

```bash
cat ~/.ssh/id_ed25519.pub
```

Copy output.

---

## Add Key to App Server

On App Server:

```bash
mkdir -p ~/.ssh
nano ~/.ssh/authorized_keys
```

Paste public key.

Set permissions:

```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

---

# Step 12 - Verify SSH Connectivity

From Jenkins Server:

```bash
ssh ubuntu@<APP_SERVER_PUBLIC_IP>
```

SSH should work without password.

![](./img/Screenshot%202026-05-25%20221127.png)

---

# Step 13 - Configure Jenkins User SSH Access

Copy SSH keys:

```bash
sudo mkdir -p /var/lib/jenkins/.ssh

sudo cp ~/.ssh/id_ed25519 /var/lib/jenkins/.ssh/
sudo cp ~/.ssh/id_ed25519.pub /var/lib/jenkins/.ssh/
```

Set ownership:

```bash
sudo chown -R jenkins:jenkins /var/lib/jenkins/.ssh
```

Set permissions:

```bash
sudo chmod 700 /var/lib/jenkins/.ssh
sudo chmod 600 /var/lib/jenkins/.ssh/id_ed25519
```

---

# Step 14 - Create Jenkins Pipeline Job

## Create New Item

- New Item
- Pipeline
- Name: `log-upload-job`

---

## Create Jenkins API Token

An API Token was generated for secure remote triggering of Jenkins jobs from the monitoring script.

Steps:
- Open Jenkins Dashboard
- Click User Profile
- Security
- API Token
- Generate New Token

This token is later used inside the `monitor.sh` script.

![](./img/Screenshot%202026-05-25%20213705.png)

---

# Step 15 - Add Jenkins Pipeline Script

## Jenkinsfile

```groovy
pipeline {
    agent any

    environment {
        APP_SERVER = "ubuntu@APP_SERVER_PUBLIC_IP"
        S3_BUCKET = "aftab-log-archive-2026"
        AWS_REGION = "ap-south-1"
        LOG_FILE = "/var/log/apache2/access.log"
    }

    stages {

        stage('Validate Log File') {
            steps {

                sh '''
                ssh -o StrictHostKeyChecking=no $APP_SERVER "

                if [ ! -f $LOG_FILE ]; then
                    echo 'Log file does not exist'
                    exit 1
                fi

                ls -lh $LOG_FILE

                "
                '''
            }
        }

        stage('Generate Timestamp') {
            steps {

                script {

                    env.TIMESTAMP = sh(
                        script: "date +%Y%m%d_%H%M%S",
                        returnStdout: true
                    ).trim()

                    env.S3_FILE = "access_${TIMESTAMP}.log"
                }
            }
        }

        stage('Upload Log To S3') {
            steps {

                sh '''
                ssh -o StrictHostKeyChecking=no $APP_SERVER "

                aws s3 cp $LOG_FILE \
                s3://$S3_BUCKET/$S3_FILE \
                --region $AWS_REGION

                "
                '''
            }
        }

        stage('Verify Upload') {
            steps {

                sh '''
                ssh -o StrictHostKeyChecking=no $APP_SERVER "

                aws s3 ls s3://$S3_BUCKET/$S3_FILE

                "
                '''
            }
        }

        stage('Backup Log') {
            steps {

                sh '''
                ssh -o StrictHostKeyChecking=no $APP_SERVER "

                sudo cp $LOG_FILE /tmp/$S3_FILE

                "
                '''
            }
        }

        stage('Clear Original Log') {
            steps {

                sh '''
                ssh -o StrictHostKeyChecking=no $APP_SERVER "

                sudo truncate -s 0 $LOG_FILE

                "
                '''
            }
        }
    }

    post {

        success {
            echo 'Pipeline completed successfully'
        }

        failure {
            echo 'Pipeline failed'
        }

        always {
            cleanWs()
        }
    }
}
```

![](./img/Screenshot%202026-05-25%20214039.png)

---

# Step 16 - Create Monitoring Directory

On App Server:

```bash
mkdir ~/monitoring
cd ~/monitoring
```

---

# Step 17 - Create monitor.sh Script

```bash
nano monitor.sh
```

Add:

```bash
#!/bin/bash

LOG_FILE="/var/log/apache2/access.log"

THRESHOLD=40000000

CURRENT_SIZE=$(stat -c%s "$LOG_FILE")

JENKINS_URL="http://<JENKINS_PUBLIC_IP>:8080/job/log-upload-job/build"

USER="admin"

TOKEN="YOUR_API_TOKEN"

LOGFILE="/home/ubuntu/monitoring/monitor.log"

echo "Checking log size at $(date)" >> $LOGFILE

echo "Current Size: $CURRENT_SIZE" >> $LOGFILE

if [ "$CURRENT_SIZE" -gt "$THRESHOLD" ]; then

    echo "Threshold exceeded" >> $LOGFILE

    curl -X POST "$JENKINS_URL" \
    --user "$USER:$TOKEN" \
    --data-urlencode json='{"parameter": []}'

    echo "Jenkins job triggered" >> $LOGFILE

else

    echo "Size normal" >> $LOGFILE

fi
```

![](./img/Screenshot%202026-05-25%20222042.png)

---

# Step 18 - Make Script Executable

```bash
chmod +x monitor.sh
```

![](./img/Screenshot%202026-05-25%20222145.png)

---

# Step 19 - Configure Cron Job

Open crontab:

```bash
crontab -e
```

Add:

```bash
*/5 * * * * /home/ubuntu/monitoring/monitor.sh
```

This runs script every 5 minutes.

![](./img/Screenshot%202026-05-25%20222249.png)

---

# Step 20 - Create Test Log File

```bash
sudo fallocate -l 1.1G /var/log/apache2/access.log
```

This command creates a large dummy log file to simulate real-world production log growth.

![](./img/Screenshot%202026-05-25%20222334.png)

---

# Step 21 - Trigger Monitoring Script

```bash
./monitor.sh
```

The monitoring script checks log size and triggers the Jenkins pipeline automatically when threshold exceeds.

---

# Step 22 - Verify Jenkins Build

Check:
- Jenkins build triggered
- Pipeline stages successful
- Log uploaded to S3
- Log cleared successfully

![](./img/Screenshot%202026-05-26%20084019.png)

![](./img/Screenshot%202026-05-26%20084045.png)

---

# Step 23 - Verify S3 Upload

Open S3 bucket.

Verify uploaded log file exists.

Example:

```text
access_20260526_102030.log
```

![](./img/Screenshot%202026-05-26%20084124.png)

![](./img/Screenshot%202026-05-26%20084148.png)

---

# Step 24 - Verify Log File Cleared

```bash
ls -lh /var/log/apache2/access.log
```

Expected:
- 0 bytes

This confirms successful cleanup after S3 upload.

![](./img/Screenshot%202026-05-26%20084327.png)

---

# Step 25 - Verify Monitoring Logs

```bash
cat /home/ubuntu/monitoring/monitor.log
```

This log file stores monitoring activity and Jenkins trigger history.

![](./img/Screenshot%202026-05-26%20084405.png)

![](./img/Screenshot%202026-05-26%20084455.png)

---

# Final Workflow

```text
Apache generates logs
↓
monitor.sh checks log size
↓
Threshold exceeded
↓
Jenkins pipeline triggered
↓
Log uploaded to AWS S3
↓
Upload verified
↓
Backup created
↓
Original log cleared
↓
Cron automates process
```

---

# Project Features

- Automated log monitoring
- Jenkins pipeline automation
- AWS S3 integration
- IAM-based AWS authentication
- Shell scripting automation
- Cron scheduling
- SSH-based remote execution
- Backup creation
- Error handling
- Automatic log cleanup
- Cloud-based archival system

---

# Conclusion

This project successfully automates log monitoring and archival using Jenkins and AWS S3.

The system reduces manual effort, prevents disk space issues, and demonstrates real-world DevOps automation practices.

Key DevOps concepts implemented:
- CI/CD Automation
- Infrastructure Monitoring
- Cloud Storage Integration
- Linux Administration
- Jenkins Pipelines
- AWS IAM Security
- SSH Automation
- Cron Job Scheduling
- Shell Scripting
- Log Lifecycle Management