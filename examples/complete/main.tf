provider "aws" {
  region = "us-east-1"
}

module "guardduty_complete" {
  source = "../.."

  # Context/Naming
  namespace   = "acme"
  environment = "prod"
  stage       = "security"
  name        = "guardduty"

  # GuardDuty Configuration
  finding_publishing_frequency = "FIFTEEN_MINUTES"

  # Enable all protection plans
  enable_s3_protection         = true
  enable_kubernetes_protection = true
  enable_malware_protection    = true
  enable_rds_protection        = true
  enable_runtime_monitoring    = true
  enable_lambda_protection     = true

  # Delegated Admin Configuration
  enable_delegated_admin           = true
  admin_account_id                 = "123456789012"
  auto_enable_organization_members = "ALL"

  member_accounts = [
    {
      account_id = "111111111111"
      email      = "aws-account-1@example.com"
    },
    {
      account_id = "222222222222"
      email      = "aws-account-2@example.com"
    }
  ]

  # SNS Configuration
  enable_sns_topic       = true
  finding_severity_filter = ["HIGH", "CRITICAL"]

  sns_subscriptions = [
    {
      protocol = "email"
      endpoint = "security-team@example.com"
    },
    {
      protocol = "https"
      endpoint = "https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK"
    }
  ]

  # S3 Configuration
  enable_s3_export           = true
  s3_versioning_enabled      = true
  s3_lifecycle_rules_enabled = true
  s3_transition_days         = 90
  s3_expiration_days         = 365

  # CloudWatch Configuration
  enable_cloudwatch_logs        = true
  cloudwatch_log_retention_days = 90

  # EventBridge Configuration
  enable_eventbridge = true

  # KMS Encryption
  enable_kms_encryption    = true
  kms_key_rotation_enabled = true
  kms_key_deletion_window  = 30

  kms_key_aliases = {
    sns        = "guardduty-sns"
    s3         = "guardduty-s3"
    cloudwatch = "guardduty-cloudwatch"
  }

  # Additional Configuration
  filter_archived_findings = true

  tags = {
    Owner       = "Security Team"
    Environment = "Production"
    Compliance  = "SOC2"
  }
}

output "guardduty_detector_id" {
  description = "The ID of the GuardDuty detector"
  value       = module.guardduty_complete.guardduty_detector_id
}

output "sns_topic_arn" {
  description = "The ARN of the SNS topic"
  value       = module.guardduty_complete.sns_topic_arn
}

output "s3_bucket_name" {
  description = "The name of the S3 bucket"
  value       = module.guardduty_complete.s3_bucket_id
}

output "cloudwatch_log_group_name" {
  description = "The name of the CloudWatch Log Group"
  value       = module.guardduty_complete.cloudwatch_log_group_name
}
