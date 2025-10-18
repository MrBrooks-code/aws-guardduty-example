# EventBridge Rule for GuardDuty Findings
resource "aws_cloudwatch_event_rule" "guardduty_findings" {
  count = module.this.enabled && var.enable_eventbridge ? 1 : 0

  name        = "${module.this.id}-guardduty-findings"
  description = "Capture GuardDuty findings based on severity"

  # Construct event pattern based on severity levels
  # Using contains to check for HIGH or CRITICAL in the filter list
  event_pattern = contains(var.finding_severity_filter, "HIGH") && contains(var.finding_severity_filter, "CRITICAL") && length(var.finding_severity_filter) == 2 ? (
    # HIGH and CRITICAL only
    var.filter_archived_findings ? jsonencode({
      source      = ["aws.guardduty"]
      detail-type = ["GuardDuty Finding"]
      detail = {
        severity = [{ numeric = [">=", 7] }]
        service  = { archived = [false] }
      }
    }) : jsonencode({
      source      = ["aws.guardduty"]
      detail-type = ["GuardDuty Finding"]
      detail = {
        severity = [{ numeric = [">=", 7] }]
      }
    })
  ) : (
    # All severities or custom combination - use minimum threshold
    var.filter_archived_findings ? jsonencode({
      source      = ["aws.guardduty"]
      detail-type = ["GuardDuty Finding"]
      detail = {
        severity = [{ numeric = [">=", contains(var.finding_severity_filter, "LOW") ? 1 : contains(var.finding_severity_filter, "MEDIUM") ? 4 : contains(var.finding_severity_filter, "HIGH") ? 7 : 9] }]
        service  = { archived = [false] }
      }
    }) : jsonencode({
      source      = ["aws.guardduty"]
      detail-type = ["GuardDuty Finding"]
      detail = {
        severity = [{ numeric = [">=", contains(var.finding_severity_filter, "LOW") ? 1 : contains(var.finding_severity_filter, "MEDIUM") ? 4 : contains(var.finding_severity_filter, "HIGH") ? 7 : 9] }]
      }
    })
  )

  tags = module.this.tags
}

# EventBridge Target: SNS Topic
resource "aws_cloudwatch_event_target" "sns" {
  count = module.this.enabled && var.enable_eventbridge && var.enable_sns_topic ? 1 : 0

  rule      = aws_cloudwatch_event_rule.guardduty_findings[0].name
  target_id = "SendToSNS"
  arn       = aws_sns_topic.guardduty_findings[0].arn

  input_transformer {
    input_paths = {
      severity    = "$.detail.severity"
      finding_id  = "$.detail.id"
      type        = "$.detail.type"
      account     = "$.detail.accountId"
      region      = "$.detail.region"
      description = "$.detail.description"
    }
    input_template = <<-TEMPLATE
    {
      "Finding ID": <finding_id>,
      "Type": <type>,
      "Severity": <severity>,
      "Account": <account>,
      "Region": <region>,
      "Description": <description>,
      "Link": "https://console.aws.amazon.com/guardduty/home?region=<region>#/findings?macros=current&fId=<finding_id>"
    }
    TEMPLATE
  }
}

# EventBridge Target: CloudWatch Logs
resource "aws_cloudwatch_event_target" "cloudwatch_logs" {
  count = module.this.enabled && var.enable_eventbridge && var.enable_cloudwatch_logs ? 1 : 0

  rule      = aws_cloudwatch_event_rule.guardduty_findings[0].name
  target_id = "SendToCloudWatchLogs"
  arn       = aws_cloudwatch_log_group.guardduty_findings[0].arn
}

# EventBridge Targets: Additional Custom Targets
resource "aws_cloudwatch_event_target" "custom" {
  for_each = module.this.enabled && var.enable_eventbridge ? {
    for idx, arn in var.eventbridge_target_arns : idx => arn
  } : {}

  rule      = aws_cloudwatch_event_rule.guardduty_findings[0].name
  target_id = "CustomTarget-${each.key}"
  arn       = each.value
}
