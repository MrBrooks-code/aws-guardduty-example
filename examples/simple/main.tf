provider "aws" {
  region = "us-east-1"
}

module "guardduty_simple" {
  source = "../.."

  # Context/Naming
  namespace   = "acme"
  environment = "dev"
  name        = "guardduty"
  aws_region  = "us-east-1"
  # GuardDuty Configuration - Use defaults for protection plans
  finding_publishing_frequency = "SIX_HOURS"

  # SNS Configuration
  enable_sns_topic        = true
  finding_severity_filter = ["HIGH", "CRITICAL"]

  sns_subscriptions = [
    {
      protocol = "email"
      endpoint = "alerts@example.com"
    }
  ]

  # Enable S3 export with defaults
  enable_s3_export = true

  # Enable CloudWatch Logs with defaults
  enable_cloudwatch_logs = true

  # Enable EventBridge with defaults
  enable_eventbridge = true

  # Enable KMS encryption
  enable_kms_encryption = true

  tags = {
    Owner = "DevOps Team"
  }
}

output "guardduty_detector_id" {
  description = "The ID of the GuardDuty detector"
  value       = module.guardduty_simple.guardduty_detector_id
}

output "sns_topic_arn" {
  description = "The ARN of the SNS topic"
  value       = module.guardduty_simple.sns_topic_arn
}
