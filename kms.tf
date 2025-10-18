# KMS Key for SNS Topic Encryption
resource "aws_kms_key" "sns" {
  count = module.this.enabled && var.enable_kms_encryption && var.enable_sns_topic ? 1 : 0

  description             = "KMS key for GuardDuty SNS topic encryption"
  deletion_window_in_days = var.kms_key_deletion_window
  enable_key_rotation     = var.kms_key_rotation_enabled

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow EventBridge to use the key for SNS"
        Effect = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "kms:ViaService" = "sns.${data.aws_region.current.name}.amazonaws.com"
          }
          ArnEquals = {
            "kms:EncryptionContext:aws:sns:topicArn" = "arn:${data.aws_partition.current.partition}:sns:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:${module.this.id}-findings"
          }
        }
      },
      {
        Sid    = "Allow SNS to use the key for specific topic"
        Effect = "Allow"
        Principal = {
          Service = "sns.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = "*"
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = "arn:${data.aws_partition.current.partition}:sns:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:${module.this.id}-findings"
          }
        }
      }
    ]
  })

  tags = module.this.tags
}

resource "aws_kms_alias" "sns" {
  count = module.this.enabled && var.enable_kms_encryption && var.enable_sns_topic ? 1 : 0

  name          = "alias/${module.this.id}-${var.kms_key_aliases.sns}"
  target_key_id = aws_kms_key.sns[0].key_id
}

# KMS Key for S3 Bucket Encryption
resource "aws_kms_key" "s3" {
  count = module.this.enabled && var.enable_kms_encryption && var.enable_s3_export ? 1 : 0

  description             = "KMS key for GuardDuty S3 bucket encryption"
  deletion_window_in_days = var.kms_key_deletion_window
  enable_key_rotation     = var.kms_key_rotation_enabled

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow GuardDuty to use the key for specific bucket"
        Effect = "Allow"
        Principal = {
          Service = "guardduty.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey",
          "kms:DescribeKey"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
          ArnLike = {
            "aws:SourceArn" = "arn:${data.aws_partition.current.partition}:guardduty:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:detector/*"
          }
        }
      },
      {
        Sid    = "Allow S3 to use the key for specific bucket"
        Effect = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
          ArnEquals = {
            "aws:SourceArn" = "arn:${data.aws_partition.current.partition}:s3:::${local.s3_bucket_name}"
          }
        }
      }
    ]
  })

  tags = module.this.tags
}

resource "aws_kms_alias" "s3" {
  count = module.this.enabled && var.enable_kms_encryption && var.enable_s3_export ? 1 : 0

  name          = "alias/${module.this.id}-${var.kms_key_aliases.s3}"
  target_key_id = aws_kms_key.s3[0].key_id
}

# KMS Key for CloudWatch Logs Encryption
resource "aws_kms_key" "cloudwatch" {
  count = module.this.enabled && var.enable_kms_encryption && var.enable_cloudwatch_logs ? 1 : 0

  description             = "KMS key for GuardDuty CloudWatch Logs encryption"
  deletion_window_in_days = var.kms_key_deletion_window
  enable_key_rotation     = var.kms_key_rotation_enabled

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowCloudWatchLogsDescribeAndGrant"
        Effect = "Allow"
        Principal = {
          Service = "logs.${data.aws_region.current.name}.amazonaws.com"
        }
        Action = [
          "kms:DescribeKey",
          "kms:CreateGrant"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      },
      {
        Sid    = "AllowCloudWatchLogsEncryptDecrypt"
        Effect = "Allow"
        Principal = {
          Service = "logs.${data.aws_region.current.name}.amazonaws.com"
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
          ArnLike = {
            "kms:EncryptionContext:aws:logs:arn" = "arn:${data.aws_partition.current.partition}:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:/aws/guardduty/${module.this.id}"
          }
        }
      }
    ]
  })

  tags = module.this.tags
}

resource "aws_kms_alias" "cloudwatch" {
  count = module.this.enabled && var.enable_kms_encryption && var.enable_cloudwatch_logs ? 1 : 0

  name          = "alias/${module.this.id}-${var.kms_key_aliases.cloudwatch}"
  target_key_id = aws_kms_key.cloudwatch[0].key_id
}

# Data sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_partition" "current" {}
