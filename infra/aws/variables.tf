variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "cap02-helix"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.10.0.0/16"
}

variable "container_port" {
  description = "Helix application port"
  type        = number
  default     = 8080
}

variable "image_uri" {
  description = "Docker image URI from Amazon ECR"
  type        = string
}

variable "allowed_cidr" {
  description = "Approved public IP address in CIDR format"
  type        = string
}

variable "expiry" {
  description = "Resource cleanup date"
  type        = string
}
variable "alert_email" {
  description = "Email address for CloudWatch alarm notifications"
  type        = string
}