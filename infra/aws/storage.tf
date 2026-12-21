# Create KMS key for S3 encryption
resource "aws_kms_key" "helix" {
  description             = "KMS key for Helix ticket exports"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = {
    Name = "${var.project_name}-kms"
  }
}

# Create S3 bucket
resource "aws_s3_bucket" "helix" {
  bucket_prefix = "cap02-subitha-exports-"

  tags = {
    Name = "${var.project_name}-exports"
  }
}

# Block all public access
resource "aws_s3_bucket_public_access_block" "helix" {
  bucket = aws_s3_bucket.helix.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Enable S3 versioning
resource "aws_s3_bucket_versioning" "helix" {
  bucket = aws_s3_bucket.helix.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Enable server-side encryption using KMS
resource "aws_s3_bucket_server_side_encryption_configuration" "helix" {
  bucket = aws_s3_bucket.helix.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.helix.arn
    }
  }
}