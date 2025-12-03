output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.devops_scripts.id
}

output "ec2_instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.devops_instance.id
}

output "ec2_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.devops_instance.public_ip
}

output "application_url" {
  description = "URL to access the HelloWorld application"
  value       = "http://${aws_instance.devops_instance.public_ip}/"
}

output "ssh_command" {
  description = "Command to SSH into the instance"
  value       = "ssh -i <your-key.pem> ec2-user@${aws_instance.devops_instance.public_ip}"
}

output "instance_connect_url" {
  description = "AWS Console link to connect via EC2 Instance Connect"
  value       = "https://console.aws.amazon.com/ec2/v2/home?region=${var.aws_region}#ConnectToInstance:instanceId=${aws_instance.devops_instance.id}"
}

# TIO1 Outputs
output "s3_scripts_download_commands" {
  description = "Commands to download scripts from S3 on EC2"
  value = <<-EOT
    aws s3 cp s3://${aws_s3_bucket.devops_scripts.id}/helloworld/installscript.sh .
    aws s3 cp s3://${aws_s3_bucket.devops_scripts.id}/helloworld/buildscript.sh .
    bash installscript.sh
    bash buildscript.sh
  EOT
}

# TIO2 Outputs
output "ecr_repository_url" {
  description = "ECR repository URL for pushing Docker images"
  value       = aws_ecr_repository.helloworld.repository_url
}

output "ecr_push_commands" {
  description = "Commands to push Docker image to ECR"
  value = var.enable_ecs ? <<-EOT
    aws ecr get-login-password --region ${var.aws_region} | sudo docker login --username AWS --password-stdin ${aws_ecr_repository.helloworld.repository_url}
    sudo docker tag helloworld:v1 ${aws_ecr_repository.helloworld.repository_url}:v1
    sudo docker push ${aws_ecr_repository.helloworld.repository_url}:v1
  EOT : "ECS not enabled. Set enable_ecs = true in terraform.tfvars"
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = aws_ecs_cluster.devops_cluster.name
}

output "load_balancer_dns" {
  description = "DNS name of the Application Load Balancer"
  value       = var.enable_ecs ? aws_lb.devops_lb[0].dns_name : "ECS not enabled"
}

output "load_balancer_url" {
  description = "URL to access the application via Load Balancer"
  value       = var.enable_ecs ? "http://${aws_lb.devops_lb[0].dns_name}/" : "ECS not enabled"
}

# TIO3b Outputs
output "codecommit_repository_name" {
  description = "Name of the CodeCommit repository"
  value       = var.enable_codecommit ? aws_codecommit_repository.devops_codebase[0].repository_name : "CodeCommit not enabled"
}

output "codecommit_clone_url_https" {
  description = "HTTPS clone URL for CodeCommit repository"
  value       = var.enable_codecommit ? aws_codecommit_repository.devops_codebase[0].clone_url_http : "CodeCommit not enabled"
}

output "codecommit_clone_command" {
  description = "Git clone command for CodeCommit (using git-remote-codecommit)"
  value       = var.enable_codecommit ? "git clone codecommit::${var.aws_region}://DevOps_Codebase" : "CodeCommit not enabled"
}
