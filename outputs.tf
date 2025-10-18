# GuardDuty Detector Outputs
output "guardduty_detector_id" {
  description = "The ID of the GuardDuty detector"
  value       = module.this.enabled ? aws_guardduty_detector.this[0].id : null
}

output "guardduty_detector_arn" {
  description = "The ARN of the GuardDuty detector"
  value       = module.this.enabled ? aws_guardduty_detector.this[0].arn : null
}

output "guardduty_account_id" {
  description = "The AWS account ID of the GuardDuty detector"
  value       = module.this.enabled ? aws_guardduty_detector.this[0].account_id : null
}

# SNS Outputs
output "sns_topic_arn" {
  description = "The ARN of the SNS topic for GuardDuty findings"
  value       = module.this.enabled && var.enable_sns_topic ? aws_sns_topic.guardduty_findings[0].arn : null
}

output "sns_topic_name" {
  description = "The name of the SNS topic for GuardDuty findings"
  value       = module.this.enabled && var.enable_sns_topic ? aws_sns_topic.guardduty_findings[0].name : null
}

# S3 Bucket Outputs
output "s3_bucket_id" {
  description = "The ID of the S3 bucket for GuardDuty findings export"
  value       = module.this.enabled && var.enable_s3_export ? aws_s3_bucket.findings[0].id : null
}

output "s3_bucket_arn" {
  description = "The ARN of the S3 bucket for GuardDuty findings export"
  value       = module.this.enabled && var.enable_s3_export ? aws_s3_bucket.findings[0].arn : null
}

output "s3_bucket_domain_name" {
  description = "The domain name of the S3 bucket"
  value       = module.this.enabled && var.enable_s3_export ? aws_s3_bucket.findings[0].bucket_domain_name : null
}

# CloudWatch Logs Outputs
output "cloudwatch_log_group_name" {
  description = "The name of the CloudWatch Log Group for GuardDuty findings"
  value       = module.this.enabled && var.enable_cloudwatch_logs ? aws_cloudwatch_log_group.guardduty_findings[0].name : null
}

output "cloudwatch_log_group_arn" {
  description = "The ARN of the CloudWatch Log Group for GuardDuty findings"
  value       = module.this.enabled && var.enable_cloudwatch_logs ? aws_cloudwatch_log_group.guardduty_findings[0].arn : null
}

# EventBridge Rule Outputs
output "eventbridge_rule_name" {
  description = "The name of the EventBridge rule for GuardDuty findings"
  value       = module.this.enabled && var.enable_eventbridge ? aws_cloudwatch_event_rule.guardduty_findings[0].name : null
}

output "eventbridge_rule_arn" {
  description = "The ARN of the EventBridge rule for GuardDuty findings"
  value       = module.this.enabled && var.enable_eventbridge ? aws_cloudwatch_event_rule.guardduty_findings[0].arn : null
}

# KMS Key Outputs
output "kms_key_sns_arn" {
  description = "The ARN of the KMS key used for SNS topic encryption"
  value       = module.this.enabled && var.enable_kms_encryption && var.enable_sns_topic ? aws_kms_key.sns[0].arn : null
}

output "kms_key_s3_arn" {
  description = "The ARN of the KMS key used for S3 bucket encryption"
  value       = module.this.enabled && var.enable_kms_encryption && var.enable_s3_export ? aws_kms_key.s3[0].arn : null
}

output "kms_key_cloudwatch_arn" {
  description = "The ARN of the KMS key used for CloudWatch Logs encryption"
  value       = module.this.enabled && var.enable_kms_encryption && var.enable_cloudwatch_logs ? aws_kms_key.cloudwatch[0].arn : null
}

# IAM Role Outputs
output "iam_role_guardduty_s3_publishing_arn" {
  description = "The ARN of the IAM role for GuardDuty S3 publishing"
  value       = module.this.enabled && var.enable_s3_export ? aws_iam_role.guardduty_s3_publishing[0].arn : null
}

output "iam_role_eventbridge_cloudwatch_arn" {
  description = "The ARN of the IAM role for EventBridge to CloudWatch Logs"
  value       = module.this.enabled && var.enable_eventbridge && var.enable_cloudwatch_logs ? aws_iam_role.eventbridge_cloudwatch[0].arn : null
}

# Delegated Admin Outputs
output "guardduty_admin_account_id" {
  description = "The AWS account ID designated as GuardDuty delegated administrator"
  value       = module.this.enabled && var.enable_delegated_admin && var.admin_account_id != "" ? var.admin_account_id : null
}

output "guardduty_member_accounts" {
  description = "List of GuardDuty member account IDs"
  value       = module.this.enabled && var.enable_delegated_admin ? [for member in var.member_accounts : member.account_id] : []
}

# Publishing Destination Outputs
output "guardduty_publishing_destination_id" {
  description = "The ID of the GuardDuty publishing destination"
  value       = module.this.enabled && var.enable_s3_export ? aws_guardduty_publishing_destination.s3[0].id : null
}

# Module Context Outputs
output "id" {
  description = "Disambiguated ID from context"
  value       = module.this.id
}

output "tags" {
  description = "A mapping of tags from context"
  value       = module.this.tags
}
