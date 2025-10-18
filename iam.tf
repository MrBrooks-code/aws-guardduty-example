# IAM Role for GuardDuty Publishing to S3
resource "aws_iam_role" "guardduty_s3_publishing" {
  count = module.this.enabled && var.enable_s3_export ? 1 : 0

  name               = "${module.this.id}-guardduty-s3-publishing"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "guardduty.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = module.this.tags
}

# IAM Policy for GuardDuty S3 Publishing
resource "aws_iam_role_policy" "guardduty_s3_publishing" {
  count = module.this.enabled && var.enable_s3_export ? 1 : 0

  name = "${module.this.id}-guardduty-s3-publishing-policy"
  role = aws_iam_role.guardduty_s3_publishing[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowGuardDutyToUseS3Bucket"
        Effect = "Allow"
        Action = [
          "s3:GetBucketLocation",
          "s3:PutObject"
        ]
        Resource = [
          aws_s3_bucket.findings[0].arn,
          "${aws_s3_bucket.findings[0].arn}/*"
        ]
      },
      {
        Sid    = "AllowGuardDutyToUseKMSKey"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey",
          "kms:DescribeKey"
        ]
        Resource = var.enable_kms_encryption ? [aws_kms_key.s3[0].arn] : []
      }
    ]
  })
}

# IAM Role for EventBridge to invoke CloudWatch Logs
resource "aws_iam_role" "eventbridge_cloudwatch" {
  count = module.this.enabled && var.enable_eventbridge && var.enable_cloudwatch_logs ? 1 : 0

  name               = "${module.this.id}-eventbridge-cloudwatch"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = module.this.tags
}

# IAM Policy for EventBridge to CloudWatch Logs
resource "aws_iam_role_policy" "eventbridge_cloudwatch" {
  count = module.this.enabled && var.enable_eventbridge && var.enable_cloudwatch_logs ? 1 : 0

  name = "${module.this.id}-eventbridge-cloudwatch-policy"
  role = aws_iam_role.eventbridge_cloudwatch[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "${aws_cloudwatch_log_group.guardduty_findings[0].arn}:*"
      }
    ]
  })
}

# Attach Additional IAM Policies
resource "aws_iam_role_policy_attachment" "additional" {
  for_each = module.this.enabled && var.enable_s3_export ? {
    for idx, policy_arn in var.additional_iam_policy_arns : idx => policy_arn
  } : {}

  role       = aws_iam_role.guardduty_s3_publishing[0].name
  policy_arn = each.value
}
