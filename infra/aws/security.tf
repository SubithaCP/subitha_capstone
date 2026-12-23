# ECS Task Role Policy for S3 Access
resource "aws_iam_role_policy" "ecs_s3_policy" {
  name = "${var.project_name}-ecs-s3-policy"
  role = aws_iam_role.ecs_task.id
 
  policy = jsonencode({
    Version = "2012-10-17"
 
    Statement = [
      {
        Effect = "Allow"
 
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ]
 
        Resource = [
          aws_s3_bucket.tickets.arn,
          "${aws_s3_bucket.tickets.arn}/*"
        ]
      }
    ]
  })
}
 
 
