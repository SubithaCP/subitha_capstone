# Create Amazon ECR repository
resource "aws_ecr_repository" "helix" {
  name = var.project_name

  # Prevent overwriting existing image tags
  image_tag_mutability = "IMMUTABLE"

  # Scan Docker images for vulnerabilities
  image_scanning_configuration {
    scan_on_push = true
  }

  # Encrypt container images at rest
  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name = "${var.project_name}-ecr"
  }
}