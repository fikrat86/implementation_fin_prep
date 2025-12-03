# TIO3b: CodeCommit Repository Infrastructure
# This file provisions resources for Goal TIO3b

# CodeCommit Repository
resource "aws_codecommit_repository" "devops_codebase" {
  count           = var.enable_codecommit ? 1 : 0
  repository_name = "DevOps_Codebase"
  description     = "DevOps codebase repository for HelloWorld application"

  tags = {
    Name        = "DevOps Codebase"
    Environment = "Lab"
  }
}

# IAM Policy for CodeCommit access (to be attached to EC2 role)
resource "aws_iam_role_policy" "codecommit_access" {
  count = var.enable_codecommit && !var.use_lab_instance_profile ? 1 : 0
  name  = "CodeCommit-Access-Policy"
  role  = aws_iam_role.ec2_s3_access[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "codecommit:GitPull",
          "codecommit:GitPush",
          "codecommit:GetRepository",
          "codecommit:ListRepositories",
          "codecommit:CreateBranch",
          "codecommit:GetBranch",
          "codecommit:ListBranches"
        ]
        Resource = [
          aws_codecommit_repository.devops_codebase[0].arn
        ]
      }
    ]
  })
}
