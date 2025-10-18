# AWS GuardDuty Terraform Module

Terraform module to deploy AWS GuardDuty with comprehensive security features including multi-account support, SNS notifications, logging, and encryption.

## Features

- **GuardDuty Detector** with all protection plans:
  - S3 Protection
  - Kubernetes (EKS) Protection
  - Malware Protection (EBS scanning)
  - RDS Protection
  - Lambda Network Activity Protection
  - Runtime Monitoring (ECS/EKS/EC2)

- **Multi-Account Support**:
  - Delegated administrator account configuration
  - Member account invitation and management
  - Organization-wide auto-enablement

- **SNS Notifications**:
  - Configurable severity filtering (LOW, MEDIUM, HIGH, CRITICAL)
  - Multiple subscription protocols (email, HTTPS, Lambda, etc.)
  - KMS encryption support

- **Logging & Storage**:
  - S3 bucket for findings export with lifecycle policies
  - CloudWatch Logs integration
  - EventBridge rules for custom routing

- **Security**:
  - KMS encryption for SNS topics, S3 buckets, and CloudWatch Logs
  - Automatic key rotation
  - Bucket policies enforcing encryption and secure transport
  - Public access blocking on S3 buckets

- **CloudPosse Standards**:
  - Follows terraform-null-label naming conventions
  - Uses context.tf for standardized tagging and naming
  - Comprehensive outputs for all resources

## Usage

### Simple Example

```hcl
module "guardduty" {
  source = "path/to/module"

  namespace   = "acme"
  environment = "prod"
  name        = "guardduty"

  # SNS Configuration
  enable_sns_topic        = true
  finding_severity_filter = ["HIGH", "CRITICAL"]

  sns_subscriptions = [
    {
      protocol = "email"
      endpoint = "security@example.com"
    }
  ]

  # Enable logging and encryption
  enable_s3_export       = true
  enable_cloudwatch_logs = true
  enable_eventbridge     = true
  enable_kms_encryption  = true

  tags = {
    Owner = "Security Team"
  }
}
```

### Complete Example with Multi-Account Support

```hcl
module "guardduty" {
  source = "path/to/module"

  namespace   = "acme"
  environment = "prod"
  stage       = "security"
  name        = "guardduty"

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

  # SNS Configuration with multiple subscribers
  enable_sns_topic        = true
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

  # S3 Configuration with lifecycle
  enable_s3_export           = true
  s3_versioning_enabled      = true
  s3_lifecycle_rules_enabled = true
  s3_transition_days         = 90
  s3_expiration_days         = 365

  # CloudWatch Configuration
  enable_cloudwatch_logs        = true
  cloudwatch_log_retention_days = 90

  # KMS Encryption
  enable_kms_encryption    = true
  kms_key_rotation_enabled = true

  tags = {
    Owner      = "Security Team"
    Compliance = "SOC2"
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.3 |
| aws | >= 5.0 |

## Providers

| Name | Version |
|------|---------|
| aws | >= 5.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| this | cloudposse/label/null | 0.25.0 |

## Resources

| Name | Type |
|------|------|
| aws_guardduty_detector | resource |
| aws_guardduty_detector_feature | resource |
| aws_guardduty_organization_admin_account | resource |
| aws_guardduty_organization_configuration | resource |
| aws_guardduty_organization_configuration_feature | resource |
| aws_guardduty_member | resource |
| aws_guardduty_publishing_destination | resource |
| aws_kms_key | resource |
| aws_kms_alias | resource |
| aws_s3_bucket | resource |
| aws_s3_bucket_versioning | resource |
| aws_s3_bucket_server_side_encryption_configuration | resource |
| aws_s3_bucket_public_access_block | resource |
| aws_s3_bucket_lifecycle_configuration | resource |
| aws_s3_bucket_policy | resource |
| aws_sns_topic | resource |
| aws_sns_topic_policy | resource |
| aws_sns_topic_subscription | resource |
| aws_cloudwatch_log_group | resource |
| aws_cloudwatch_log_resource_policy | resource |
| aws_cloudwatch_event_rule | resource |
| aws_cloudwatch_event_target | resource |
| aws_iam_role | resource |
| aws_iam_role_policy | resource |
| aws_caller_identity | data source |
| aws_region | data source |
| aws_partition | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| finding_publishing_frequency | Specifies the frequency of notifications sent for subsequent finding occurrences | `string` | `"SIX_HOURS"` | no |
| enable_s3_protection | Enable S3 Protection for GuardDuty | `bool` | `true` | no |
| enable_kubernetes_protection | Enable Kubernetes (EKS) Protection for GuardDuty | `bool` | `true` | no |
| enable_malware_protection | Enable Malware Protection for GuardDuty | `bool` | `true` | no |
| enable_rds_protection | Enable RDS Protection for GuardDuty | `bool` | `true` | no |
| enable_runtime_monitoring | Enable Runtime Monitoring for GuardDuty (ECS/EKS) | `bool` | `true` | no |
| enable_lambda_protection | Enable Lambda Network Activity Protection for GuardDuty | `bool` | `true` | no |
| enable_delegated_admin | Enable this account as GuardDuty delegated administrator | `bool` | `false` | no |
| admin_account_id | AWS Account ID to designate as the GuardDuty delegated administrator | `string` | `""` | no |
| member_accounts | List of member accounts to invite to GuardDuty | `list(object({ account_id = string, email = string }))` | `[]` | no |
| auto_enable_organization_members | Indicates the auto-enablement configuration of GuardDuty for the member accounts in the organization | `string` | `"NEW"` | no |
| enable_sns_topic | Enable SNS topic for GuardDuty findings notifications | `bool` | `true` | no |
| sns_subscriptions | List of SNS topic subscriptions | `list(object({ protocol = string, endpoint = string }))` | `[]` | no |
| finding_severity_filter | List of finding severities to trigger SNS notifications | `list(string)` | `["HIGH", "CRITICAL"]` | no |
| enable_s3_export | Enable S3 bucket for exporting GuardDuty findings | `bool` | `true` | no |
| s3_bucket_name | Name of the S3 bucket for GuardDuty findings export | `string` | `""` | no |
| s3_lifecycle_rules_enabled | Enable lifecycle rules for S3 bucket | `bool` | `true` | no |
| s3_transition_days | Number of days before transitioning objects to GLACIER storage class | `number` | `90` | no |
| s3_expiration_days | Number of days before expiring objects | `number` | `365` | no |
| s3_versioning_enabled | Enable versioning for S3 bucket | `bool` | `true` | no |
| enable_cloudwatch_logs | Enable CloudWatch Logs for GuardDuty findings | `bool` | `true` | no |
| cloudwatch_log_retention_days | Number of days to retain CloudWatch logs | `number` | `30` | no |
| enable_eventbridge | Enable EventBridge rules for GuardDuty findings | `bool` | `true` | no |
| eventbridge_target_arns | Additional EventBridge target ARNs (Lambda, SNS, SQS, etc.) | `list(string)` | `[]` | no |
| enable_kms_encryption | Enable KMS encryption for SNS, S3, and CloudWatch | `bool` | `true` | no |
| kms_key_deletion_window | Duration in days before KMS key deletion | `number` | `30` | no |
| kms_key_rotation_enabled | Enable automatic KMS key rotation | `bool` | `true` | no |
| kms_key_aliases | KMS key aliases for different services | `object({ sns = string, s3 = string, cloudwatch = string })` | See variables.tf | no |
| filter_archived_findings | Filter archived findings from notifications | `bool` | `true` | no |
| additional_iam_policy_arns | Additional IAM policy ARNs to attach to GuardDuty role | `list(string)` | `[]` | no |
| aws_region | AWS region to deploy resources in | `string` | `"us-east-1"` | no |

### Context Variables

This module uses the CloudPosse context.tf pattern. See [terraform-null-label](https://github.com/cloudposse/terraform-null-label) for more information.

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| enabled | Set to false to prevent the module from creating any resources | `bool` | `null` | no |
| namespace | ID element. Usually an abbreviation of your organization name | `string` | `null` | no |
| tenant | ID element. A customer identifier | `string` | `null` | no |
| environment | ID element. Usually used for region or role | `string` | `null` | no |
| stage | ID element. Usually used to indicate role | `string` | `null` | no |
| name | ID element. Usually the component or solution name | `string` | `null` | no |
| delimiter | Delimiter to be used between ID elements | `string` | `null` | no |
| attributes | Additional attributes to add to ID | `list(string)` | `[]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |
| context | Single object for setting entire context at once | `any` | See context.tf | no |

## Outputs

| Name | Description |
|------|-------------|
| guardduty_detector_id | The ID of the GuardDuty detector |
| guardduty_detector_arn | The ARN of the GuardDuty detector |
| guardduty_account_id | The AWS account ID of the GuardDuty detector |
| sns_topic_arn | The ARN of the SNS topic for GuardDuty findings |
| sns_topic_name | The name of the SNS topic for GuardDuty findings |
| s3_bucket_id | The ID of the S3 bucket for GuardDuty findings export |
| s3_bucket_arn | The ARN of the S3 bucket for GuardDuty findings export |
| s3_bucket_domain_name | The domain name of the S3 bucket |
| cloudwatch_log_group_name | The name of the CloudWatch Log Group for GuardDuty findings |
| cloudwatch_log_group_arn | The ARN of the CloudWatch Log Group for GuardDuty findings |
| eventbridge_rule_name | The name of the EventBridge rule for GuardDuty findings |
| eventbridge_rule_arn | The ARN of the EventBridge rule for GuardDuty findings |
| kms_key_sns_arn | The ARN of the KMS key used for SNS topic encryption |
| kms_key_s3_arn | The ARN of the KMS key used for S3 bucket encryption |
| kms_key_cloudwatch_arn | The ARN of the KMS key used for CloudWatch Logs encryption |
| iam_role_guardduty_s3_publishing_arn | The ARN of the IAM role for GuardDuty S3 publishing |
| iam_role_eventbridge_cloudwatch_arn | The ARN of the IAM role for EventBridge to CloudWatch Logs |
| guardduty_admin_account_id | The AWS account ID designated as GuardDuty delegated administrator |
| guardduty_member_accounts | List of GuardDuty member account IDs |
| guardduty_publishing_destination_id | The ID of the GuardDuty publishing destination |
| id | Disambiguated ID from context |
| tags | A mapping of tags from context |

## Examples

See the [examples](./examples) directory for working examples:

- [Simple](./examples/simple) - Basic GuardDuty deployment with SNS notifications
- [Complete](./examples/complete) - Full-featured deployment with multi-account support

## Security Considerations

1. **KMS Encryption**: This module creates separate KMS keys for SNS, S3, and CloudWatch Logs with automatic rotation enabled by default. All KMS key policies implement least-privilege access:
   - **SNS KMS Key**: Restricted to specific SNS topic ARN, requires access via SNS service
   - **S3 KMS Key**: Restricted to specific S3 bucket ARN and GuardDuty detector, with source account validation
   - **CloudWatch Logs KMS Key**: Restricted by source account, with separate permissions for setup vs encryption operations

2. **S3 Security**: The S3 bucket is configured with:
   - Public access blocking
   - Encryption at rest (KMS or AES256)
   - Encryption in transit enforcement
   - Versioning enabled
   - Lifecycle policies for cost optimization
   - Bucket policy restricting access to GuardDuty service only

3. **SNS Security**: SNS topics are encrypted with KMS and have restrictive access policies limiting publish permissions to EventBridge.

4. **IAM Permissions**: The module creates minimal IAM roles with least-privilege policies for GuardDuty and EventBridge.

5. **Findings Filtering**: By default, only HIGH and CRITICAL severity findings trigger notifications to reduce noise.

6. **Multi-Partition Support**: All ARNs are dynamically constructed using partition data source, ensuring compatibility with standard AWS, GovCloud, and China regions.

## License

Apache 2.0 License

## Authors

Created and maintained by your organization.
