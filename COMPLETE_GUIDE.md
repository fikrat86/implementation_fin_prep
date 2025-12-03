# Complete DevOps Assignment Guide - All TIO Goals

This comprehensive guide covers all three TIO goals using Terraform Infrastructure as Code (IaC).

---

## 📋 **Complete Coverage Checklist**

### ✅ Goal TIO1: EC2, S3, and Docker Application
- [x] Launch EC2 instance (Amazon Linux 2, t2.micro)
- [x] Create S3 bucket to host installation and build scripts
- [x] IAM role (LabInstanceProfile equivalent) for EC2 to access S3
- [x] Security group (SSH + HTTP)
- [x] Auto-upload scripts to S3
- [x] Run install script (Java, Maven, Docker, WAR file)
- [x] Run build script (Docker image creation)
- [x] Access application via web browser

### ✅ Goal TIO2: ECS, ECR, and Load Balancer
- [x] Create private ECR repository
- [x] Push Docker image to ECR
- [x] Create ECS cluster
- [x] Create ECS task definition
- [x] Create ECS service with 2 tasks
- [x] Application Load Balancer
- [x] Target group configuration
- [x] Access application via load balancer DNS

### ✅ Goal TIO3a: Application Version Update
- Manual process (update HelloWorld.war, create v2, push to ECR)
- Update ECS task definition with new image version
- Deploy new version to ECS service

### ✅ Goal TIO3b: CodeCommit Integration
- [x] Create CodeCommit repository
- [x] IAM permissions for git-remote-codecommit
- [x] Clone repository
- [x] Push HelloWorld codebase to CodeCommit

---

## 🚀 **Phase-by-Phase Implementation**

### **Phase 1: TIO1 - Initial Infrastructure (EC2 + S3 + Docker)**

#### Step 1.1: Prepare Configuration

```powershell
# Navigate to your project directory
cd "c:\Users\fikra\Documents\Lesson\Cloud_Computing\Fall semester\Implementing DevOps Solutions-1209\finalprep"

# Copy the example variables file
Copy-Item terraform.tfvars.example terraform.tfvars
```

#### Step 1.2: Edit terraform.tfvars

Open `terraform.tfvars` and update:

```hcl
aws_region    = "us-east-1"
bucket_name   = "devops-lab-yourname-20251203"  # Make this unique!
instance_type = "t2.micro"
key_pair_name = "your-ec2-keypair"              # Your actual key pair name

# Leave these as false for now
enable_ecs        = false
enable_codecommit = false
use_lab_role      = false  # Set to true if using AWS Academy
```

#### Step 1.3: Initialize and Deploy

```powershell
# Initialize Terraform
terraform init

# Preview what will be created
terraform plan

# Deploy infrastructure
terraform apply
# Type 'yes' when prompted
```

**What gets created:**
- ✅ S3 bucket with `installscript.sh` and `buildscript.sh` uploaded
- ✅ EC2 instance (Amazon Linux 2)
- ✅ Security group (SSH port 22, HTTP port 80)
- ✅ IAM role and instance profile for S3/ECR access

#### Step 1.4: Connect to EC2 and Run Scripts

1. **Get the Instance Connect URL:**
   ```powershell
   terraform output instance_connect_url
   ```
   
2. **Open in browser and connect**, or use AWS Console:
   - EC2 → Instances → Select "DevOps-Instance"
   - Click **Connect** → **EC2 Instance Connect** → **Connect**

3. **Download and run the scripts:**
   ```bash
   # Get the exact commands from Terraform
   terraform output s3_scripts_download_commands
   
   # Or manually:
   aws s3 cp s3://YOUR-BUCKET-NAME/helloworld/installscript.sh .
   aws s3 cp s3://YOUR-BUCKET-NAME/helloworld/buildscript.sh .
   
   # Run install script (takes ~5 minutes)
   bash installscript.sh
   
   # Run build script
   bash buildscript.sh
   ```

4. **Access the application:**
   ```powershell
   terraform output application_url
   ```
   Copy the URL and paste in browser. You should see "Hello World v1"

✅ **TIO1 Complete!**

---

### **Phase 2: TIO2 - Container Orchestration (ECR + ECS + ALB)**

#### Step 2.1: Push Docker Image to ECR

The ECR repository is already created by Terraform. Now push your image:

```bash
# On EC2 instance (already connected from TIO1)

# Get ECR login and push commands
terraform output ecr_push_commands

# Or manually:
# 1. Login to ECR
aws ecr get-login-password --region us-east-1 | sudo docker login --username AWS --password-stdin $(terraform output -raw ecr_repository_url)

# 2. Tag the image
ECR_REPO=$(terraform output -raw ecr_repository_url)
sudo docker tag helloworld:v1 $ECR_REPO:v1

# 3. Push to ECR
sudo docker push $ECR_REPO:v1
```

#### Step 2.2: Enable ECS Infrastructure

Back on your **local machine**:

```powershell
# Edit terraform.tfvars
# Change these lines:
enable_ecs = true
use_lab_role = true  # If using AWS Academy, otherwise false

# Get the ECR image URI from AWS Console or:
# Format: 123456789012.dkr.ecr.us-east-1.amazonaws.com/helloworld:v1
ecr_image_uri = "YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/helloworld:v1"
```

To get your ECR image URI:
```powershell
terraform output ecr_repository_url
# Add :v1 at the end
```

#### Step 2.3: Deploy ECS Resources

```powershell
# Apply the updated configuration
terraform apply
# Type 'yes' when prompted
```

**What gets created:**
- ✅ ECS Cluster (devopscluster)
- ✅ ECS Task Definition (devopstask)
- ✅ ECS Service with 2 tasks
- ✅ Application Load Balancer (devopslb)
- ✅ Target Group (devopstg)
- ✅ Security groups for ALB and ECS tasks

#### Step 2.4: Access Application via Load Balancer

**Wait 5-10 minutes** for ECS tasks to become healthy, then:

```powershell
# Get the load balancer URL
terraform output load_balancer_url
```

Open this URL in your browser. You should see "Hello World v1" served from ECS!

**Verify health:**
- EC2 Console → Target Groups → devopstg → Check both targets are "healthy"
- ECS Console → Clusters → devopscluster → Services → devopsservice → Check status is "Active"

✅ **TIO2 Complete!**

---

### **Phase 3a: TIO3a - Application Version Update**

This is a manual process to demonstrate CI/CD workflow:

#### Step 3a.1: Update Application on EC2

```bash
# SSH back into EC2 instance

# Remove old WAR file
cd /opt/docker
rm -f HelloWorld.war

# Stop running container
docker ps -a
docker stop <CONTAINER_ID>  # Use first 3 characters

# Delete old WAR
cd /opt/HelloWorld/target
rm -f HelloWorld-1.war

# Edit the application version
cd /opt/HelloWorld/src/main/webapp
nano index.jsp
# Change version from v1 to v2
# Press Ctrl+S to save, Ctrl+X to exit

# Rebuild WAR file
cd /opt/HelloWorld
mvn package

# Copy new WAR
cd /opt/docker
cp /opt/HelloWorld/target/HelloWorld-1.war HelloWorld.war

# Build new Docker image
sudo docker build -f dockerfile -t helloworld:v2 .

# Test locally
sudo docker run -d -p 80:8080 helloworld:v2
```

Visit EC2 public IP to confirm v2 is running locally.

#### Step 3a.2: Push v2 to ECR

```bash
# Tag and push v2
ECR_REPO=$(aws ecr describe-repositories --repository-names helloworld --query 'repositories[0].repositoryUri' --output text)

aws ecr get-login-password --region us-east-1 | sudo docker login --username AWS --password-stdin $ECR_REPO

sudo docker tag helloworld:v2 $ECR_REPO:v2
sudo docker push $ECR_REPO:v2
```

#### Step 3a.3: Update ECS Task Definition

Back on **local machine**:

```powershell
# Update terraform.tfvars
ecr_image_uri = "YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/helloworld:v2"

# Apply changes
terraform apply
```

Wait 5-10 minutes for ECS to deploy the new version. Then visit the load balancer URL - you should see "Hello World v2"!

✅ **TIO3a Complete!**

---

### **Phase 3b: TIO3b - Source Control (CodeCommit)**

#### Step 3b.1: Enable CodeCommit

Edit `terraform.tfvars`:

```hcl
enable_codecommit = true
```

Apply:
```powershell
terraform apply
```

#### Step 3b.2: Configure Git on EC2

```bash
# SSH to EC2 instance

# Install prerequisites
sudo yum update -y
python3 --version
sudo yum install python3-pip -y
sudo yum install git -y

# Verify AWS CLI has CodeCommit commands
aws codecommit help  # Press 'q' to exit

# Configure AWS CLI
aws configure
# Press Enter for Access Key and Secret Key (leave blank)
# Region: us-east-1
# Output: json

# Install git-remote-codecommit
pip3 install git-remote-codecommit
```

#### Step 3b.3: Clone and Push to CodeCommit

```bash
# Clone the repository
git clone codecommit::us-east-1://DevOps_Codebase

# Copy HelloWorld source code
cp -r /opt/HelloWorld DevOps_Codebase
cd DevOps_Codebase

# Configure Git
git config --global init.defaultBranch main
git config --global user.name "Your Name"
git config --global user.email "your-email@example.com"

# Stage, commit, and push
git add HelloWorld
git commit -m "Added HelloWorld codebase"
git push -f origin master
```

#### Step 3b.4: Verify in AWS Console

- Go to CodeCommit Console
- Find "DevOps_Codebase" repository
- Verify HelloWorld folder is present

✅ **TIO3b Complete!**

---

## 🧹 **Cleanup Instructions**

### Option 1: Destroy Everything (Recommended after assignment)

```powershell
# This will delete ALL resources
terraform destroy
# Type 'yes' when prompted
```

### Option 2: Selective Cleanup

To clean up only ECS/CodeCommit but keep EC2 and S3:

```powershell
# Edit terraform.tfvars
enable_ecs = false
enable_codecommit = false

# Apply changes (this removes ECS and CodeCommit resources)
terraform apply
```

Then manually:
- Empty and delete S3 bucket if needed
- Terminate EC2 instance if needed

---

## 📊 **Resource Verification**

After each phase, verify in AWS Console:

### TIO1 Verification:
- [ ] EC2 instance is running
- [ ] S3 bucket exists with scripts in `helloworld/` folder
- [ ] Security group allows SSH (22) and HTTP (80)
- [ ] Application accessible via EC2 public IP

### TIO2 Verification:
- [ ] ECR repository has image with tag `v1`
- [ ] ECS cluster "devopscluster" exists
- [ ] ECS service "devopsservice" is Active with 2 running tasks
- [ ] Load balancer "devopslb" is active
- [ ] Target group shows 2 healthy targets
- [ ] Application accessible via ALB DNS

### TIO3b Verification:
- [ ] CodeCommit repository "DevOps_Codebase" exists
- [ ] Repository contains HelloWorld folder with source code

---

## 🔍 **Troubleshooting**

### Issue: S3 bucket name already exists
**Solution:** Change `bucket_name` in `terraform.tfvars` to something more unique

### Issue: EC2 can't download from S3
**Solution:** Verify IAM instance profile is attached to EC2

### Issue: ECS tasks failing
**Solution:** 
- Check ECR image URI is correct in `terraform.tfvars`
- Verify image was pushed successfully: `aws ecr list-images --repository-name helloworld`

### Issue: Load balancer shows 503 error
**Solution:** Wait longer (up to 10 minutes) for tasks to become healthy

### Issue: CodeCommit clone fails
**Solution:** 
- Verify `git-remote-codecommit` is installed: `pip3 show git-remote-codecommit`
- Check IAM permissions are attached to EC2 role

---

## 💰 **Cost Considerations**

Approximate AWS costs while resources are running:
- EC2 t2.micro: $0.0116/hour (~$0.28/day)
- S3 storage: < $0.01/month
- ECR storage: $0.10/GB/month (minimal)
- ECS Fargate: $0.04048/vCPU/hour + $0.004445/GB/hour
- ALB: $0.0225/hour (~$0.54/day)

**Total estimated cost: ~$1-2/day when ECS is running**

**Remember: Run `terraform destroy` when done to avoid charges!**

---

## 📸 **Screenshots for Assignment Submission**

Capture these for your assignment:

1. **TIO1:**
   - EC2 instance details page
   - S3 bucket with uploaded scripts
   - Browser showing application at EC2 public IP

2. **TIO2:**
   - ECR repository with pushed images
   - ECS cluster with running tasks
   - Target group showing healthy targets
   - Browser showing application at ALB DNS

3. **TIO3a:**
   - ECR with both v1 and v2 images
   - ECS task definition revisions
   - Browser showing v2 application

4. **TIO3b:**
   - CodeCommit repository with codebase
   - Terminal showing git commands

---

## 🎯 **Quick Command Reference**

```powershell
# View all outputs
terraform output

# View specific output
terraform output application_url
terraform output load_balancer_url
terraform output ecr_repository_url

# Format Terraform files
terraform fmt

# Validate configuration
terraform validate

# Show current state
terraform show

# Refresh outputs without applying
terraform refresh
```

---

**Good luck with your assignment! 🚀**
