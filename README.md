# DevOps Lab - Terraform Infrastructure as Code

This Terraform configuration automates the complete provisioning of AWS resources for **ALL** DevOps lab assignment goals (TIO1, TIO2, TIO3a, TIO3b).

## 📚 Documentation

- **[COMPLETE_GUIDE.md](COMPLETE_GUIDE.md)** - Comprehensive step-by-step guide for all TIO goals
- **README.md** (this file) - Quick start guide

## 🎯 Coverage - All TIO Goals

### ✅ TIO1: EC2, S3, and Docker Application
- S3 Bucket with installation and build scripts
- EC2 Instance (Amazon Linux 2, t2.micro)
- Security Groups (SSH + HTTP)
- IAM Role & Instance Profile for S3/ECR access
- Auto-deployed scripts

### ✅ TIO2: Container Orchestration
- ECR Private Repository
- ECS Cluster (devopscluster)
- ECS Task Definition & Service (2 tasks)
- Application Load Balancer
- Target Group with health checks

### ✅ TIO3a: Version Management
- Support for multiple image versions (v1, v2, v3)
- ECS task definition updates
- Blue-green deployment capability

### ✅ TIO3b: Source Control
- CodeCommit Repository
- IAM permissions for git-remote-codecommit
- Integration with EC2 for code management

## Prerequisites

1. **Terraform installed**: Download from [terraform.io](https://www.terraform.io/downloads)
2. **AWS CLI configured**: Run `aws configure` with your credentials
3. **EC2 Key Pair**: Create one in AWS Console if you don't have it

## 🚀 Quick Start (TIO1 Only)

### Step 1: Configure

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:
```hcl
bucket_name   = "devops-lab-yourname-20251203"  # Make unique!
key_pair_name = "your-ec2-keypair"
```

### Step 2: Deploy

```powershell
terraform init
terraform plan
terraform apply  # Type 'yes'
```

### Step 3: Run Scripts on EC2

```powershell
# Get connection URL
terraform output instance_connect_url
```

Connect via browser, then:
```bash
aws s3 cp s3://YOUR-BUCKET/helloworld/installscript.sh .
aws s3 cp s3://YOUR-BUCKET/helloworld/buildscript.sh .
bash installscript.sh  # Takes ~5 minutes
bash buildscript.sh
```

### Step 4: Access Application

```powershell
terraform output application_url
```

## 📖 Complete Assignment Guide

For full instructions covering **all TIO goals** (TIO1, TIO2, TIO3a, TIO3b), see:

👉 **[COMPLETE_GUIDE.md](COMPLETE_GUIDE.md)** 👈

This includes:
- Phase-by-phase implementation
- ECS cluster setup
- ECR image management
- CodeCommit integration
- Troubleshooting tips
- Screenshots guide

## Terraform Commands

```powershell
# View outputs
terraform output

# View specific output
terraform output ec2_public_ip

# Destroy all resources (cleanup)
terraform destroy

# Format configuration files
terraform fmt

# Validate configuration
terraform validate
```

## Manual Script Execution Option

If you prefer to run scripts manually after instance creation, the user_data script only downloads them. You can then SSH in and execute:

```bash
cd /home/ec2-user
bash installscript.sh
bash buildscript.sh
```

## Troubleshooting

**Issue**: S3 bucket name already exists
- **Solution**: Change `bucket_name` in `terraform.tfvars` to something unique

**Issue**: EC2 instance can't access S3
- **Solution**: Verify IAM role is attached (check `aws_iam_instance_profile`)

**Issue**: Can't access application on port 80
- **Solution**: Check security group allows HTTP from 0.0.0.0/0

**Issue**: Scripts not in /home/ec2-user
- **Solution**: Check `/var/log/user-data.log` on EC2 for errors

## Cost Considerations

- EC2 t2.micro: ~$0.0116/hour
- S3 storage: Minimal (< $0.01)
- Data transfer: Minimal

**Remember to run `terraform destroy` when done to avoid charges!**

## Assignment Submission

After completing the lab:
1. Take screenshots of the running application
2. Note the S3 bucket name and EC2 instance ID from outputs
3. Document any issues encountered
4. Run `terraform destroy` to clean up resources
