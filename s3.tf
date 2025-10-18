# S3 Bucket for GuardDuty Findings Export
resource "aws_s3_bucket" "findings" {
  count = module.this.enabled && var.enable_s3_export ? 1 : 0

  bucket        = var.s3_bucket_name != "" ? var.s3_bucket_name : "${module.this.id}-findings"
  force_destroy = false

  tags = merge(
    module.this.tags,
    {
      Name = "${module.this.id}-findings"
    }
  )
}

# S3 Bucket Versioning
resource "aws_s3_bucket_versioning" "findings" {
  count = module.this.enabled && var.enable_s3_export && var.s3_versioning_enabled ? 1 : 0

  bucket = aws_s3_bucket.findings[0].id

  versioning_configuration {
    status = "Enabled"
  }
}

# S3 Bucket Encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "findings" {
  count = module.this.enabled && var.enable_s3_export ? 1 : 0

  bucket = aws_s3_bucket.findings[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = var.enable_kms_encryption ? "aws:kms" : "AES256"
      kms_master_key_id = var.enable_kms_encryption ? aws_kms_key.s3[0].arn : null
    }
    bucket_key_enabled = var.enable_kms_encryption
  }
}

# S3 Bucket Public Access Block
resource "aws_s3_bucket_public_access_block" "findings" {
  count = module.this.enabled && var.enable_s3_export ? 1 : 0

  bucket = aws_s3_bucket.findings[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 Bucket Lifecycle Configuration
resource "aws_s3_bucket_lifecycle_configuration" "findings" {
  count = module.this.enabled && var.enable_s3_export && var.s3_lifecycle_rules_enabled ? 1 : 0

  bucket = aws_s3_bucket.findings[0].id

  rule {
    id     = "guardduty-findings-lifecycle"
    status = "Enabled"

    transition {
      days          = var.s3_transition_days
      storage_class = "GLACIER"
    }

    expiration {
      days = var.s3_expiration_days
    }

    noncurrent_version_transition {
      noncurrent_days = var.s3_transition_days
      storage_class   = "GLACIER"
    }

    noncurrent_version_expiration {
      noncurrent_days = var.s3_expiration_days
    }
  }
}

# S3 Bucket Logging
resource "aws_s3_bucket_logging" "findings" {
  count = module.this.enabled && var.enable_s3_export ? 1 : 0

  bucket = aws_s3_bucket.findings[0].id

  target_bucket = aws_s3_bucket.findings[0].id
  target_prefix = "access-logs/"
}

# S3 Bucket Policy for GuardDuty
resource "aws_s3_bucket_policy" "findings" {
  count = module.this.enabled && var.enable_s3_export ? 1 : 0

  bucket = aws_s3_bucket.findings[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowGuardDutyGetBucketLocation"
        Effect = "Allow"
        Principal = {
          Service = "guardduty.amazonaws.com"
        }
        Action   = "s3:GetBucketLocation"
        Resource = aws_s3_bucket.findings[0].arn
      },
      {
        Sid    = "AllowGuardDutyPutObject"
        Effect = "Allow"
        Principal = {
          Service = "guardduty.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.findings[0].arn}/*"
      },
      {
        Sid    = "DenyUnencryptedObjectUploads"
        Effect = "Deny"
        Principal = {
          Service = "guardduty.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.findings[0].arn}/*"
        Condition = {
          StringNotEquals = {
            "s3:x-amz-server-side-encryption" = var.enable_kms_encryption ? "aws:kms" : "AES256"
          }
        }
      },
      {
        Sid    = "DenyInsecureTransport"
        Effect = "Deny"
        Principal = {
          Service = "guardduty.amazonaws.com"
        }
        Action   = "s3:*"
        Resource = [
          aws_s3_bucket.findings[0].arn,
          "${aws_s3_bucket.findings[0].arn}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })

  depends_on = [aws_s3_bucket_public_access_block.findings]
}
