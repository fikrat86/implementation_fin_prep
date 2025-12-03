terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# S3 Bucket for scripts
resource "aws_s3_bucket" "devops_scripts" {
  bucket = var.bucket_name

  tags = {
    Name        = "DevOps Lab Scripts"
    Environment = "Lab"
  }
}

# Disable block public access for the bucket
resource "aws_s3_bucket_public_access_block" "devops_scripts" {
  bucket = aws_s3_bucket.devops_scripts.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Upload installscript.sh to S3
resource "aws_s3_object" "installscript" {
  bucket = aws_s3_bucket.devops_scripts.id
  key    = "helloworld/installscript.sh"
  source = "${path.module}/installscript.sh"
  etag   = filemd5("${path.module}/installscript.sh")
}

# Upload buildscript.sh to S3
resource "aws_s3_object" "buildscript" {
  bucket = aws_s3_bucket.devops_scripts.id
  key    = "helloworld/buildscript.sh"
  source = "${path.module}/buildscript.sh"
  etag   = filemd5("${path.module}/buildscript.sh")
}

# Security Group for EC2
resource "aws_security_group" "devops_sg" {
  name        = "devops-lab-sg"
  description = "Security group for DevOps lab instance"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "DevOps-Lab-SG"
  }
}

# Get the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Check for existing LabInstanceProfile (AWS Academy)
data "aws_iam_instance_profile" "lab_profile" {
  count = var.use_lab_instance_profile ? 1 : 0
  name  = "LabInstanceProfile"
}

# IAM Role for EC2 to access S3 (only if not using LabInstanceProfile)
resource "aws_iam_role" "ec2_s3_access" {
  count = var.use_lab_instance_profile ? 0 : 1
  name  = "DevOps-EC2-S3-Access-Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "DevOps-EC2-S3-Access"
  }
}

# Attach S3 and ECR policies to the role
resource "aws_iam_role_policy" "ec2_s3_ecr_policy" {
  count = var.use_lab_instance_profile ? 0 : 1
  name  = "EC2-S3-ECR-Policy"
  role  = aws_iam_role.ec2_s3_access[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.devops_scripts.arn,
          "${aws_s3_bucket.devops_scripts.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload"
        ]
        Resource = "*"
      }
    ]
  })
}

# Instance Profile for EC2 (only if not using LabInstanceProfile)
resource "aws_iam_instance_profile" "ec2_profile" {
  count = var.use_lab_instance_profile ? 0 : 1
  name  = "DevOps-Instance-Profile"
  role  = aws_iam_role.ec2_s3_access[0].name
}

# EC2 Instance
resource "aws_instance" "devops_instance" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.instance_type
  key_name               = var.key_pair_name
  vpc_security_group_ids = [aws_security_group.devops_sg.id]
  iam_instance_profile   = var.use_lab_instance_profile ? data.aws_iam_instance_profile.lab_profile[0].name : aws_iam_instance_profile.ec2_profile.name

  user_data = templatefile("${path.module}/user_data.sh", {
    bucket_name = aws_s3_bucket.devops_scripts.id
  })

  tags = {
    Name = "DevOps-Instance"
  }

  depends_on = [
    aws_s3_object.installscript,
    aws_s3_object.buildscript
  ]
}
