# SNS Topic for GuardDuty Findings
resource "aws_sns_topic" "guardduty_findings" {
  count = module.this.enabled && var.enable_sns_topic ? 1 : 0

  name              = "${module.this.id}-findings"
  display_name      = "GuardDuty Findings Notifications"
  kms_master_key_id = var.enable_kms_encryption ? aws_kms_key.sns[0].id : null

  tags = merge(
    module.this.tags,
    {
      Name = "${module.this.id}-findings"
    }
  )
}

# SNS Topic Policy
resource "aws_sns_topic_policy" "guardduty_findings" {
  count = module.this.enabled && var.enable_sns_topic ? 1 : 0

  arn = aws_sns_topic.guardduty_findings[0].arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowEventBridgeToPublish"
        Effect = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
        Action   = "SNS:Publish"
        Resource = aws_sns_topic.guardduty_findings[0].arn
      },
      {
        Sid    = "AllowAccountOwnerToManage"
        Effect = "Allow"
        Principal = {
          AWS = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action = [
          "SNS:GetTopicAttributes",
          "SNS:SetTopicAttributes",
          "SNS:AddPermission",
          "SNS:RemovePermission",
          "SNS:DeleteTopic",
          "SNS:Subscribe",
          "SNS:ListSubscriptionsByTopic",
          "SNS:Publish"
        ]
        Resource = aws_sns_topic.guardduty_findings[0].arn
      }
    ]
  })
}

# SNS Topic Subscriptions
resource "aws_sns_topic_subscription" "guardduty_findings" {
  for_each = module.this.enabled && var.enable_sns_topic ? {
    for idx, subscription in var.sns_subscriptions : "${subscription.protocol}-${idx}" => subscription
  } : {}

  topic_arn = aws_sns_topic.guardduty_findings[0].arn
  protocol  = each.value.protocol
  endpoint  = each.value.endpoint
}
