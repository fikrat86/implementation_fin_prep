variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "S3 bucket name for scripts (must be globally unique)"
  type        = string
  # Update this with your unique bucket name
  default     = "devops-lab-scripts-123456"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_pair_name" {
  description = "Name of the EC2 key pair for SSH access"
  type        = string
  # Update this with your key pair name
}

variable "enable_ecs" {
  description = "Enable ECS cluster, service, and load balancer (TIO2)"
  type        = bool
  default     = false
}

variable "enable_codecommit" {
  description = "Enable CodeCommit repository (TIO3b)"
  type        = bool
  default     = false
}

variable "use_lab_role" {
  description = "Use existing LabRole for ECS tasks (set to true in lab environment)"
  type        = bool
  default     = false
}

variable "use_lab_instance_profile" {
  description = "Use existing LabInstanceProfile for EC2 (set to true in AWS Academy)"
  type        = bool
  default     = false
}

variable "ecr_image_uri" {
  description = "ECR image URI for ECS task (e.g., account-id.dkr.ecr.region.amazonaws.com/helloworld:v1)"
  type        = string
  default     = ""
}
