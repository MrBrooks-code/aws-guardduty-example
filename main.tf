# AWS GuardDuty Terraform Module
#
# This module deploys AWS GuardDuty with comprehensive security features including:
# - Multi-account delegated admin support
# - All protection plans (S3, EKS, Malware, RDS, Lambda, Runtime Monitoring)
# - SNS notifications for High/Critical findings
# - S3 bucket for findings export with encryption
# - CloudWatch Logs integration
# - EventBridge rules for custom routing
# - KMS encryption for all components

locals {
  enabled = module.this.enabled

  # Generate bucket name if not provided
  s3_bucket_name = var.s3_bucket_name != "" ? var.s3_bucket_name : "${module.this.id}-findings"
}

# GuardDuty Detector
resource "aws_guardduty_detector" "this" {
  count = module.this.enabled ? 1 : 0

  enable                       = true
  finding_publishing_frequency = var.finding_publishing_frequency

  datasources {
    s3_logs {
      enable = var.enable_s3_protection
    }

    kubernetes {
      audit_logs {
        enable = var.enable_kubernetes_protection
      }
    }

    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          enable = var.enable_malware_protection
        }
      }
    }
  }

  tags = module.this.tags
}

# GuardDuty Detector Features (for RDS, Lambda, Runtime Monitoring)
resource "aws_guardduty_detector_feature" "rds_login_events" {
  count = module.this.enabled && var.enable_rds_protection ? 1 : 0

  detector_id = aws_guardduty_detector.this[0].id
  name        = "RDS_LOGIN_EVENTS"
  status      = "ENABLED"
}

resource "aws_guardduty_detector_feature" "lambda_network_logs" {
  count = module.this.enabled && var.enable_lambda_protection ? 1 : 0

  detector_id = aws_guardduty_detector.this[0].id
  name        = "LAMBDA_NETWORK_LOGS"
  status      = "ENABLED"
}

resource "aws_guardduty_detector_feature" "runtime_monitoring" {
  count = module.this.enabled && var.enable_runtime_monitoring ? 1 : 0

  detector_id = aws_guardduty_detector.this[0].id
  name        = "RUNTIME_MONITORING"
  status      = "ENABLED"

  additional_configuration {
    name   = "EKS_ADDON_MANAGEMENT"
    status = "ENABLED"
  }

  additional_configuration {
    name   = "ECS_FARGATE_AGENT_MANAGEMENT"
    status = "ENABLED"
  }

  additional_configuration {
    name   = "EC2_AGENT_MANAGEMENT"
    status = "ENABLED"
  }
}

# GuardDuty Organization Admin Delegated Account
resource "aws_guardduty_organization_admin_account" "this" {
  count = module.this.enabled && var.enable_delegated_admin && var.admin_account_id != "" ? 1 : 0

  admin_account_id = var.admin_account_id
}

# GuardDuty Organization Configuration
resource "aws_guardduty_organization_configuration" "this" {
  count = module.this.enabled && var.enable_delegated_admin ? 1 : 0

  detector_id                      = aws_guardduty_detector.this[0].id
  auto_enable_organization_members = var.auto_enable_organization_members

  datasources {
    s3_logs {
      auto_enable = var.enable_s3_protection
    }

    kubernetes {
      audit_logs {
        enable = var.enable_kubernetes_protection
      }
    }

    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          auto_enable = var.enable_malware_protection
        }
      }
    }
  }

  depends_on = [aws_guardduty_organization_admin_account.this]
}

# GuardDuty Organization Configuration Features
resource "aws_guardduty_organization_configuration_feature" "rds" {
  count = module.this.enabled && var.enable_delegated_admin && var.enable_rds_protection ? 1 : 0

  detector_id = aws_guardduty_detector.this[0].id
  name        = "RDS_LOGIN_EVENTS"
  auto_enable = "ALL"

  depends_on = [aws_guardduty_organization_configuration.this]
}

resource "aws_guardduty_organization_configuration_feature" "lambda" {
  count = module.this.enabled && var.enable_delegated_admin && var.enable_lambda_protection ? 1 : 0

  detector_id = aws_guardduty_detector.this[0].id
  name        = "LAMBDA_NETWORK_LOGS"
  auto_enable = "ALL"

  depends_on = [aws_guardduty_organization_configuration.this]
}

resource "aws_guardduty_organization_configuration_feature" "runtime" {
  count = module.this.enabled && var.enable_delegated_admin && var.enable_runtime_monitoring ? 1 : 0

  detector_id = aws_guardduty_detector.this[0].id
  name        = "RUNTIME_MONITORING"
  auto_enable = "ALL"

  additional_configuration {
    name        = "EKS_ADDON_MANAGEMENT"
    auto_enable = "ALL"
  }

  additional_configuration {
    name        = "ECS_FARGATE_AGENT_MANAGEMENT"
    auto_enable = "ALL"
  }

  additional_configuration {
    name        = "EC2_AGENT_MANAGEMENT"
    auto_enable = "ALL"
  }

  depends_on = [aws_guardduty_organization_configuration.this]
}

# GuardDuty Member Accounts
resource "aws_guardduty_member" "members" {
  for_each = module.this.enabled && var.enable_delegated_admin ? {
    for member in var.member_accounts : member.account_id => member
  } : {}

  detector_id = aws_guardduty_detector.this[0].id
  account_id  = each.value.account_id
  email       = each.value.email
  invite      = true

  lifecycle {
    ignore_changes = [invite]
  }

  depends_on = [aws_guardduty_organization_admin_account.this]
}

# GuardDuty Publishing Destination (S3)
resource "aws_guardduty_publishing_destination" "s3" {
  count = module.this.enabled && var.enable_s3_export ? 1 : 0

  detector_id     = aws_guardduty_detector.this[0].id
  destination_arn = aws_s3_bucket.findings[0].arn
  kms_key_arn     = var.enable_kms_encryption ? aws_kms_key.s3[0].arn : null

  depends_on = [
    aws_s3_bucket_policy.findings,
    aws_s3_bucket_public_access_block.findings
  ]
}
