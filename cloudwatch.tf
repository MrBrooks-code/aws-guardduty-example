# CloudWatch Log Group for GuardDuty Findings
resource "aws_cloudwatch_log_group" "guardduty_findings" {
  count = module.this.enabled && var.enable_cloudwatch_logs ? 1 : 0

  name              = "/aws/guardduty/${module.this.id}"
  retention_in_days = var.cloudwatch_log_retention_days
  kms_key_id        = var.enable_kms_encryption ? aws_kms_key.cloudwatch[0].arn : null

  tags = merge(
    module.this.tags,
    {
      Name = "${module.this.id}-guardduty-findings"
    }
  )

  depends_on = [aws_kms_key.cloudwatch]
}

# CloudWatch Log Resource Policy for EventBridge
resource "aws_cloudwatch_log_resource_policy" "guardduty_findings" {
  count = module.this.enabled && var.enable_cloudwatch_logs ? 1 : 0

  policy_name     = "${module.this.id}-guardduty-logs-policy"
  policy_document = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowEventBridgeToCreateLogStream"
        Effect = "Allow"
        Principal = {
          Service = [
            "events.amazonaws.com",
            "delivery.logs.amazonaws.com"
          ]
        }
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "${aws_cloudwatch_log_group.guardduty_findings[0].arn}:*"
      }
    ]
  })
}
