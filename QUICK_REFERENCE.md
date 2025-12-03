# Quick Reference - Terraform Commands & Outputs

## 🔧 Essential Terraform Commands

```powershell
# Initialize (first time only)
terraform init

# Preview changes
terraform plan

# Apply changes
terraform apply

# Destroy all resources
terraform destroy

# View all outputs
terraform output

# View specific output
terraform output application_url

# Format code
terraform fmt

# Validate configuration
terraform validate
```

## 📋 TIO1: Initial Setup Outputs

```powershell
# S3 bucket name
terraform output s3_bucket_name

# EC2 public IP
terraform output ec2_public_ip

# Application URL (EC2)
terraform output application_url

# EC2 Instance Connect URL
terraform output instance_connect_url

# Commands to download scripts
terraform output s3_scripts_download_commands
```

## 📋 TIO2: ECS/ECR Outputs

```powershell
# ECR repository URL
terraform output ecr_repository_url

# ECR push commands
terraform output ecr_push_commands

# ECS cluster name
terraform output ecs_cluster_name

# Load balancer DNS
terraform output load_balancer_dns

# Application URL (ALB)
terraform output load_balancer_url
```

## 📋 TIO3b: CodeCommit Outputs

```powershell
# CodeCommit repository name
terraform output codecommit_repository_name

# CodeCommit HTTPS URL
terraform output codecommit_clone_url_https

# Git clone command
terraform output codecommit_clone_command
```

## 🎯 Phase-by-Phase Activation

### TIO1 (Default - Always Active)
```hcl
# terraform.tfvars
enable_ecs        = false
enable_codecommit = false
```

### TIO2 (Enable ECS)
```hcl
# terraform.tfvars
enable_ecs    = true
use_lab_role  = true  # If using AWS Academy
ecr_image_uri = "123456789012.dkr.ecr.us-east-1.amazonaws.com/helloworld:v1"
```

Then apply:
```powershell
terraform apply
```

### TIO3b (Enable CodeCommit)
```hcl
# terraform.tfvars
enable_codecommit = true
```

Then apply:
```powershell
terraform apply
```

## 📦 Files Structure

```
finalprep/
├── main.tf              # Core infrastructure (EC2, S3, IAM)
├── ecs.tf               # ECS, ECR, ALB resources (TIO2)
├── codecommit.tf        # CodeCommit repository (TIO3b)
├── variables.tf         # Input variables
├── outputs.tf           # Output values
├── terraform.tfvars     # Your configuration (create from example)
├── terraform.tfvars.example
├── user_data.sh         # EC2 bootstrap script
├── installscript.sh     # Install dependencies
├── buildscript.sh       # Build Docker image
├── README.md            # Quick start
├── COMPLETE_GUIDE.md    # Full assignment guide
└── .gitignore
```

## 🔍 Useful AWS CLI Commands (on EC2)

```bash
# List S3 buckets
aws s3 ls

# Download from S3
aws s3 cp s3://bucket-name/file.sh .

# ECR login
aws ecr get-login-password --region us-east-1 | sudo docker login --username AWS --password-stdin ACCOUNT.dkr.ecr.us-east-1.amazonaws.com

# List ECR images
aws ecr list-images --repository-name helloworld

# Docker commands
docker images
docker ps -a
docker tag helloworld:v1 ECR_REPO:v1
docker push ECR_REPO:v1

# CodeCommit
git clone codecommit::us-east-1://DevOps_Codebase
```

## ⚡ Quick Workflow

### Complete TIO1
```powershell
# 1. Setup
Copy-Item terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

# 2. Deploy
terraform init
terraform apply

# 3. Connect to EC2 (use Instance Connect URL from output)
# 4. Run scripts on EC2
bash installscript.sh
bash buildscript.sh

# 5. Access app
terraform output application_url
```

### Add TIO2 (ECS)
```powershell
# 1. Push image to ECR (on EC2)
terraform output ecr_push_commands

# 2. Update terraform.tfvars
enable_ecs = true
ecr_image_uri = "..."

# 3. Deploy ECS
terraform apply

# 4. Access via ALB (wait 5-10 min)
terraform output load_balancer_url
```

### Add TIO3b (CodeCommit)
```powershell
# 1. Update terraform.tfvars
enable_codecommit = true

# 2. Deploy
terraform apply

# 3. On EC2, setup git
pip3 install git-remote-codecommit
git clone codecommit::us-east-1://DevOps_Codebase
```

## 🧹 Cleanup

```powershell
# Remove everything
terraform destroy

# Or selectively disable
# Edit terraform.tfvars:
enable_ecs = false
enable_codecommit = false
terraform apply
```

## 🆘 Emergency Troubleshooting

```powershell
# Check Terraform state
terraform show

# Refresh outputs
terraform refresh

# Force unlock (if stuck)
terraform force-unlock LOCK_ID

# Re-initialize
rm -rf .terraform
terraform init

# Check AWS resources directly
# Go to AWS Console and verify:
# - EC2 instances
# - S3 buckets
# - ECR repositories
# - ECS clusters
# - Load balancers
```

## 💡 Pro Tips

1. **Always check outputs** after apply:
   ```powershell
   terraform output
   ```

2. **Save your ECR image URI** from first push - you'll need it for terraform.tfvars

3. **Wait for ECS tasks** to be healthy before accessing ALB (5-10 minutes)

4. **Use Instance Connect** instead of SSH for easier access

5. **Enable resources incrementally**:
   - TIO1 first (EC2, S3)
   - Then TIO2 (ECS, ECR)
   - Finally TIO3b (CodeCommit)

6. **Check costs** with AWS Cost Explorer to avoid surprises

7. **Destroy when done** to avoid charges:
   ```powershell
   terraform destroy
   ```
