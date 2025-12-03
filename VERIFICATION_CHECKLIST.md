# Assignment Verification Checklist

Use this checklist to ensure you've completed all requirements from the DevOps PDF instructions.

---

## ✅ Goal TIO1: Launch EC2, S3, Scripts, and Docker Application

### A. EC2 Instance Launch
- [ ] Instance launched in **US East (N. Virginia)** region
- [ ] AMI: **Amazon Linux 2**
- [ ] Instance type: **t2.micro**
- [ ] Key pair created/selected
- [ ] Network settings: Allow **SSH** and **HTTP** traffic
- [ ] IAM Role attached (LabInstanceProfile or Terraform-created role)
- [ ] Instance is in **running** state

**Terraform Verification:**
```powershell
terraform output ec2_instance_id
terraform output ec2_public_ip
```

### B. S3 Bucket Creation
- [ ] Bucket created in **N. Virginia** region
- [ ] Bucket name is unique
- [ ] Block all public access: **Unchecked**
- [ ] Folder `helloworld` created
- [ ] `installscript.sh` uploaded to folder
- [ ] `buildscript.sh` uploaded to folder

**Terraform Verification:**
```powershell
terraform output s3_bucket_name
aws s3 ls s3://YOUR-BUCKET-NAME/helloworld/
```

### C. Run Install and Build Scripts
- [ ] Connected to EC2 via Instance Connect
- [ ] Downloaded scripts from S3 using `aws s3 cp` command
- [ ] Ran `installscript.sh` successfully (~5 minutes)
- [ ] Java installed (OpenJDK 11)
- [ ] Maven installed (version 3.9.4)
- [ ] Docker installed and started
- [ ] HelloWorld source code downloaded and unzipped
- [ ] WAR file created at `/opt/HelloWorld/target/HelloWorld-1.war`
- [ ] Ran `buildscript.sh` successfully
- [ ] Docker image `helloworld:v1` created
- [ ] Docker container running on port 80
- [ ] Application accessible at `http://EC2_PUBLIC_IP/`
- [ ] Browser shows "Hello World" application

**Manual Verification on EC2:**
```bash
java -version
mvn -version
docker -v
docker images | grep helloworld
docker ps
ls -l /opt/HelloWorld/target/HelloWorld-1.war
```

**Screenshots Needed:**
1. EC2 instance details page showing "running" state
2. S3 bucket showing uploaded scripts in `helloworld/` folder
3. Browser displaying application at EC2 public IP

---

## ✅ Goal TIO2: ECR, ECS Cluster, and Load Balancer

### A. ECR Repository and Docker Image Push
- [ ] Private ECR repository `helloworld` created
- [ ] Repository created in **N. Virginia** region
- [ ] Logged into ECR from EC2 instance
- [ ] Tagged Docker image for ECR (helloworld:v1)
- [ ] Pushed image with tag `v1` to ECR
- [ ] Image visible in ECR repository

**Terraform Verification:**
```powershell
terraform output ecr_repository_url
aws ecr list-images --repository-name helloworld
```

### B. ECS Cluster Creation
- [ ] Cluster name: `devopscluster`
- [ ] Cluster created in **N. Virginia** region
- [ ] Cluster status: **Active**

**Terraform Verification:**
```powershell
terraform output ecs_cluster_name
aws ecs list-clusters
```

### C. ECS Task Definition
- [ ] Task definition family: `devopstask`
- [ ] Task role: **LabRole** (or Terraform-created role)
- [ ] Task execution role: **LabRole** (or Terraform-created role)
- [ ] Container name: `devopsimage`
- [ ] Image URI: Correct ECR image URI with `:v1` tag
- [ ] Container port mapping: **8080**
- [ ] Task definition created successfully

**Manual Verification:**
```powershell
aws ecs list-task-definitions
aws ecs describe-task-definition --task-definition devopstask
```

### D. Application Load Balancer
- [ ] Load balancer type: **Application Load Balancer**
- [ ] Load balancer name: `devopslb`
- [ ] Target group name: `devopstg`
- [ ] Target group port: **8080**
- [ ] Load balancer status: **Active**
- [ ] DNS name available

**Terraform Verification:**
```powershell
terraform output load_balancer_dns
terraform output load_balancer_url
```

### E. ECS Service
- [ ] Service name: `devopsservice`
- [ ] Desired tasks: **2**
- [ ] Launch type: **FARGATE**
- [ ] Service uses correct task definition (devopstask)
- [ ] Service connected to correct load balancer (devopslb)
- [ ] Service status: **Active**
- [ ] Both tasks in **Running** state
- [ ] Both targets in target group are **Healthy**

**Manual Verification:**
```powershell
aws ecs list-services --cluster devopscluster
aws ecs describe-services --cluster devopscluster --services devopsservice
```

**AWS Console Verification:**
- EC2 → Target Groups → devopstg → Targets tab → Both targets "healthy"
- ECS → Clusters → devopscluster → Services → devopsservice → Status "Active"
- ECS → Clusters → devopscluster → Tasks → 2 tasks in "Running" state

### F. Access Application via Load Balancer
- [ ] Waited 5-10 minutes for tasks to become healthy
- [ ] Accessed application via load balancer DNS
- [ ] Browser displays "Hello World" application
- [ ] Application served from ECS containers (not EC2)

**Screenshots Needed:**
1. ECR repository showing pushed image with tag `v1`
2. ECS cluster page showing active status
3. ECS service page showing 2 running tasks
4. Target group showing 2 healthy targets
5. Load balancer details page
6. Browser displaying application at ALB DNS name

---

## ✅ Goal TIO3a: Application Version Update

### A. Update HelloWorld.war to v2
- [ ] Removed old HelloWorld.war from `/opt/docker`
- [ ] Stopped running Docker container
- [ ] Deleted old WAR file from `/opt/HelloWorld/target`
- [ ] Edited `index.jsp` and changed version to **v2**
- [ ] Rebuilt WAR with `mvn package`
- [ ] Copied new WAR to `/opt/docker`
- [ ] Built new Docker image `helloworld:v2`
- [ ] Tested locally - confirmed v2 running on EC2 public IP

**Manual Verification on EC2:**
```bash
docker images | grep helloworld
# Should see both v1 and v2
docker ps
curl localhost  # Should show v2
```

### B. Push v2 Image to ECR
- [ ] Logged into ECR
- [ ] Tagged image as `helloworld:v2`
- [ ] Pushed v2 image to ECR repository
- [ ] Verified v2 image appears in ECR

**Verification:**
```bash
aws ecr list-images --repository-name helloworld
# Should show both v1 and v2 tags
```

### C. Create New Task Definition Revision
- [ ] Created new task definition revision (revision 2)
- [ ] Updated Image URI to point to `:v2` tag
- [ ] All other settings kept the same
- [ ] Two task definition revisions exist

**Terraform Approach:**
- [ ] Updated `ecr_image_uri` in `terraform.tfvars` to use `:v2`
- [ ] Ran `terraform apply`
- [ ] New task definition created

### D. Update ECS Service
- [ ] Updated service to use task definition revision 2
- [ ] Service updated successfully
- [ ] Old tasks (v1) stopped
- [ ] New tasks (v2) started
- [ ] Both new tasks in **Running** state
- [ ] Both targets **Healthy** in target group

### E. Access Updated Application
- [ ] Accessed application via same ALB DNS
- [ ] Browser now shows **v2** of application
- [ ] Version changed from v1 to v2

**Screenshots Needed:**
1. ECR showing both v1 and v2 images
2. ECS task definition showing 2 revisions
3. ECS service running revision 2
4. Browser displaying v2 application

---

## ✅ Goal TIO3b: CodeCommit Repository and Git Integration

### A. Create CodeCommit Repository
- [ ] Repository created in **N. Virginia** region
- [ ] Repository name: `DevOps_Codebase`
- [ ] Repository status: **Active**
- [ ] HTTPS (GRC) clone URL available

**Terraform Verification:**
```powershell
terraform output codecommit_repository_name
terraform output codecommit_clone_url_https
terraform output codecommit_clone_command
```

### B. Install Prerequisites on EC2
- [ ] Ran `sudo yum update -y`
- [ ] Verified Python 3 installed
- [ ] Installed `python3-pip`
- [ ] Installed `git`
- [ ] Verified AWS CodeCommit CLI commands work (`aws codecommit help`)
- [ ] Configured AWS CLI (`aws configure`)
  - Access Key: **blank** (press Enter)
  - Secret Key: **blank** (press Enter)
  - Region: **us-east-1**
  - Output: **json**
- [ ] Installed `git-remote-codecommit` via pip3

**Verification on EC2:**
```bash
python3 --version
pip3 --version
git --version
pip3 show git-remote-codecommit
```

### C. Clone Repository and Push Code
- [ ] Cloned repository using `git clone codecommit::us-east-1://DevOps_Codebase`
- [ ] Copied `/opt/HelloWorld` to cloned repository folder
- [ ] Configured Git user name
- [ ] Configured Git user email
- [ ] Staged HelloWorld folder with `git add`
- [ ] Committed with message "Added Codebase"
- [ ] Pushed to master branch with `git push -f origin master`
- [ ] Push completed successfully

**Verification on EC2:**
```bash
cd DevOps_Codebase
git status
git log
```

### D. Verify in AWS Console
- [ ] Opened CodeCommit console
- [ ] Found `DevOps_Codebase` repository
- [ ] Clicked on repository
- [ ] Verified `HelloWorld` folder exists
- [ ] Can browse source code files

**Screenshots Needed:**
1. CodeCommit repository page showing DevOps_Codebase
2. Repository contents showing HelloWorld folder
3. Terminal showing git clone and push commands

---

## 🧹 Cleanup Verification

### TIO1 Cleanup (if not proceeding to TIO2)
- [ ] EC2 instance terminated
- [ ] S3 bucket emptied
- [ ] S3 bucket deleted

### TIO2 Cleanup (if not proceeding to TIO3)
- [ ] ECS service deleted
- [ ] ECS tasks stopped
- [ ] ECS cluster deleted
- [ ] Target group deleted
- [ ] Load balancer deleted
- [ ] ECR images deleted
- [ ] ECR repository deleted

### TIO3b Cleanup (final cleanup)
- [ ] CodeCommit repository deleted

### Terraform Cleanup (All Resources)
- [ ] Ran `terraform destroy`
- [ ] Confirmed deletion with `yes`
- [ ] All resources removed
- [ ] Verified in AWS Console:
  - No EC2 instances running
  - No S3 buckets from lab
  - No ECS clusters
  - No load balancers
  - No ECR repositories
  - No CodeCommit repositories

**Final Verification:**
```powershell
terraform show  # Should show no resources
aws ec2 describe-instances --filters "Name=tag:Name,Values=DevOps-Instance"
aws s3 ls | grep devops-lab
aws ecs list-clusters
aws ecr describe-repositories
aws codecommit list-repositories
```

---

## 📊 Assignment Submission Checklist

### Required Screenshots (Minimum)
- [ ] **TIO1**: EC2 instance page, S3 bucket with scripts, Application in browser (EC2 IP)
- [ ] **TIO2**: ECR repository with image, ECS cluster, Service with 2 tasks, Healthy targets, Application in browser (ALB DNS)
- [ ] **TIO3a**: ECR with v2 image, Updated task definition, Application showing v2
- [ ] **TIO3b**: CodeCommit repository with codebase

### Required Documentation
- [ ] List of AWS resources created
- [ ] S3 bucket name used
- [ ] ECR repository name
- [ ] ECS cluster name
- [ ] Load balancer DNS name
- [ ] Any issues encountered and how they were resolved
- [ ] Terraform configuration files (if requested)

### Cleanup Confirmation
- [ ] All resources destroyed/deleted
- [ ] AWS bill checked (should be minimal if cleaned up promptly)
- [ ] No lingering resources that could incur charges

---

## 🎯 Scoring Checklist

### TIO1 Points
- [ ] EC2 instance successfully launched
- [ ] S3 bucket created and scripts uploaded
- [ ] IAM role properly configured
- [ ] Scripts executed successfully
- [ ] Application accessible via browser

### TIO2 Points
- [ ] ECR repository created and image pushed
- [ ] ECS cluster created
- [ ] Task definition created with correct configuration
- [ ] Service created with 2 tasks
- [ ] Load balancer properly configured
- [ ] Application accessible via load balancer

### TIO3a Points
- [ ] Application version updated to v2
- [ ] New Docker image built and pushed
- [ ] Task definition updated
- [ ] Service successfully running v2

### TIO3b Points
- [ ] CodeCommit repository created
- [ ] Git prerequisites installed
- [ ] Repository cloned successfully
- [ ] Code pushed to repository

---

## ✅ Final Check

Before submission:
- [ ] All required TIO goals completed
- [ ] All screenshots captured
- [ ] All resources cleaned up (to avoid charges)
- [ ] Documentation complete
- [ ] Terraform files saved (if required for submission)

**Good luck with your assignment! 🚀**
