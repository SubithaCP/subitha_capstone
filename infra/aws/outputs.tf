# VPC ID
output "vpc_id" {
  description = "AWS VPC ID"
  value       = aws_vpc.main.id
}

# Public Subnet IDs
output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = aws_subnet.public[*].id
}

# Private Subnet IDs
output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = aws_subnet.private[*].id
}

# ECR Repository URL
output "ecr_repository_url" {
  description = "Amazon ECR repository URL"
  value       = aws_ecr_repository.helix.repository_url
}

# ECS Cluster Name
output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.helix.name
}

# ECS Service Name
output "ecs_service_name" {
  description = "ECS Fargate service name"
  value       = aws_ecs_service.helix.name
}

# ALB DNS Name
output "alb_dns_name" {
  description = "Application Load Balancer DNS name"
  value       = aws_lb.helix.dns_name
}

# Application URL
output "application_url" {
  description = "Helix application URL"
  value       = "http://${aws_lb.helix.dns_name}"
}

# S3 Bucket Name
output "s3_bucket_name" {
  description = "S3 bucket for ticket exports"
  value       = aws_s3_bucket.helix.id
}

# KMS Key ARN
output "kms_key_arn" {
  description = "KMS encryption key ARN"
  value       = aws_kms_key.helix.arn
}

# CloudWatch Log Group
output "cloudwatch_log_group" {
  description = "CloudWatch log group name"
  value       = aws_cloudwatch_log_group.helix.name
}

# SNS Topic ARN
output "sns_topic_arn" {
  description = "SNS alert topic ARN"
  value       = aws_sns_topic.helix_alerts.arn
}