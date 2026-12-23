# ALB Security Group
resource "aws_security_group" "alb" {
  name_prefix = "${var.project_name}-alb-"
  description = "Security group for Helix ALB"
  vpc_id      = aws_vpc.main.id
 
  ingress {
    description = "HTTP access from approved IP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }
 
  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
 
  tags = {
    Name = "${var.project_name}-alb-sg"
  }
}
 
# ECS Fargate Security Group
resource "aws_security_group" "ecs" {
  name_prefix = "${var.project_name}-ecs-"
  description = "Security group for ECS Fargate tasks"
  vpc_id      = aws_vpc.main.id
 
  ingress {
    description     = "Allow application traffic from ALB"
    from_port       = var.container_port
    to_port         = var.container_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
 
  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
 
  tags = {
    Name = "${var.project_name}-ecs-sg"
  }
}
 
# ECS Task Execution IAM Role
resource "aws_iam_role" "ecs_execution" {
  name_prefix = "helix-ecs-execution-"
 
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
 
    Statement = [
      {
        Effect = "Allow"
 
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
 
        Action = "sts:AssumeRole"
      }
    ]
  })
}
 
# ECS Task Execution Policy Attachment
resource "aws_iam_role_policy_attachment" "ecs_execution" {
  role       = aws_iam_role.ecs_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}
 
# ECS Task IAM Role
resource "aws_iam_role" "ecs_task" {
  name_prefix       = "helix-ecs-task-"
  assume_role_policy = aws_iam_role.ecs_execution.assume_role_policy
}
 
# ECS S3 Access Policy
resource "aws_iam_role_policy" "ecs_s3_policy" {
  name = "${var.project_name}-ecs-s3-policy"
  role = aws_iam_role.ecs_task.id
 
  policy = jsonencode({
    Version = "2012-10-17"
 
    Statement = [
      {
        Sid    = "ListTicketBucket"
        Effect = "Allow"
 
        Action = [
          "s3:ListBucket"
        ]
 
        Resource = aws_s3_bucket.helix.arn
      },
      {
        Sid    = "ReadWriteTicketObjects"
        Effect = "Allow"
 
        Action = [
          "s3:PutObject",
          "s3:GetObject"
        ]
 
        Resource = "${aws_s3_bucket.helix.arn}/*"
      }
    ]
  })
}
 
# ECS KMS Encryption and Decryption Policy
resource "aws_iam_role_policy" "ecs_kms_policy" {
  name = "${var.project_name}-ecs-kms-policy"
  role = aws_iam_role.ecs_task.id
 
  policy = jsonencode({
    Version = "2012-10-17"
 
    Statement = [
      {
        Sid    = "AllowKMSEncryptionDecryption"
        Effect = "Allow"
 
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:GenerateDataKey",
          "kms:DescribeKey"
        ]
 
        Resource = aws_kms_key.helix.arn
      }
    ]
  })
}
 
# S3 Bucket Policy for ECS Access
resource "aws_s3_bucket_policy" "helix_policy" {
  bucket = aws_s3_bucket.helix.id
 
  policy = jsonencode({
    Version = "2012-10-17"
 
    Statement = [
      {
        Sid    = "AllowECSTaskListBucket"
        Effect = "Allow"
 
        Principal = {
          AWS = aws_iam_role.ecs_task.arn
        }
 
        Action = [
          "s3:ListBucket"
        ]
 
        Resource = aws_s3_bucket.helix.arn
      },
      {
        Sid    = "AllowECSTaskReadWriteObjects"
        Effect = "Allow"
 
        Principal = {
          AWS = aws_iam_role.ecs_task.arn
        }
 
        Action = [
          "s3:PutObject",
          "s3:GetObject"
        ]
 
        Resource = "${aws_s3_bucket.helix.arn}/*"
      }
    ]
  })
}
 
has context menu
