# TIO2: ECS, ECR, and Load Balancer Infrastructure
# This file provisions resources for Goal TIO2

# ECR Private Repository
resource "aws_ecr_repository" "helloworld" {
  name                 = "helloworld"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = false
  }

  tags = {
    Name        = "HelloWorld Repository"
    Environment = "Lab"
  }
}

# ECS Cluster
resource "aws_ecs_cluster" "devops_cluster" {
  name = "devopscluster"

  tags = {
    Name        = "DevOps Cluster"
    Environment = "Lab"
  }
}

# ECS Task Execution Role (uses LabRole if available, otherwise creates one)
data "aws_iam_role" "lab_role" {
  count = var.use_lab_role ? 1 : 0
  name  = "LabRole"
}

resource "aws_iam_role" "ecs_task_execution_role" {
  count = var.use_lab_role ? 0 : 1
  name  = "DevOps-ECS-Task-Execution-Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {
  count      = var.use_lab_role ? 0 : 1
  role       = aws_iam_role.ecs_task_execution_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Application Load Balancer
resource "aws_lb" "devops_lb" {
  count              = var.enable_ecs ? 1 : 0
  name               = "devopslb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.devops_alb_sg[0].id]
  subnets            = data.aws_subnets.default.ids

  tags = {
    Name        = "DevOps Load Balancer"
    Environment = "Lab"
  }
}

# Security Group for ALB
resource "aws_security_group" "devops_alb_sg" {
  count       = var.enable_ecs ? 1 : 0
  name        = "devops-alb-sg"
  description = "Security group for DevOps ALB"

  ingress {
    description = "HTTP from anywhere"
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
    Name = "DevOps-ALB-SG"
  }
}

# Target Group
resource "aws_lb_target_group" "devops_tg" {
  count       = var.enable_ecs ? 1 : 0
  name        = "devopstg"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = data.aws_vpc.default.id
  target_type = "ip"

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200"
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }

  tags = {
    Name        = "DevOps Target Group"
    Environment = "Lab"
  }
}

# ALB Listener
resource "aws_lb_listener" "devops_listener" {
  count             = var.enable_ecs ? 1 : 0
  load_balancer_arn = aws_lb.devops_lb[0].arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.devops_tg[0].arn
  }
}

# Get default VPC
data "aws_vpc" "default" {
  default = true
}

# Get default subnets
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Security Group for ECS Tasks
resource "aws_security_group" "ecs_tasks_sg" {
  count       = var.enable_ecs ? 1 : 0
  name        = "devops-ecs-tasks-sg"
  description = "Security group for ECS tasks"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description     = "Allow traffic from ALB"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.devops_alb_sg[0].id]
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "DevOps-ECS-Tasks-SG"
  }
}

# ECS Task Definition
resource "aws_ecs_task_definition" "devops_task" {
  count                    = var.enable_ecs && var.ecr_image_uri != "" ? 1 : 0
  family                   = "devopstask"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  task_role_arn            = var.use_lab_role ? data.aws_iam_role.lab_role[0].arn : aws_iam_role.ecs_task_execution_role[0].arn
  execution_role_arn       = var.use_lab_role ? data.aws_iam_role.lab_role[0].arn : aws_iam_role.ecs_task_execution_role[0].arn

  container_definitions = jsonencode([
    {
      name      = "devopsimage"
      image     = var.ecr_image_uri
      essential = true
      portMappings = [
        {
          containerPort = 8080
          hostPort      = 8080
          protocol      = "tcp"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/devopstask"
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "ecs"
          "awslogs-create-group"  = "true"
        }
      }
    }
  ])

  tags = {
    Name        = "DevOps Task Definition"
    Environment = "Lab"
  }
}

# ECS Service
resource "aws_ecs_service" "devops_service" {
  count           = var.enable_ecs && var.ecr_image_uri != "" ? 1 : 0
  name            = "devopsservice"
  cluster         = aws_ecs_cluster.devops_cluster.id
  task_definition = aws_ecs_task_definition.devops_task[0].arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = data.aws_subnets.default.ids
    security_groups  = [aws_security_group.ecs_tasks_sg[0].id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.devops_tg[0].arn
    container_name   = "devopsimage"
    container_port   = 8080
  }

  depends_on = [
    aws_lb_listener.devops_listener
  ]

  tags = {
    Name        = "DevOps Service"
    Environment = "Lab"
  }
}
