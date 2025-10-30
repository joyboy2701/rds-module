resource "aws_kms_key" "this" {
  description         = var.description
  enable_key_rotation = var.enable_key_rotation
  is_enabled          = var.is_enabled
  key_usage           = var.key_usage
  multi_region        = var.multi_region
  
  deletion_window_in_days = var.deletion_window_in_days
  policy                  = var.enable_default_policy ? data.aws_iam_policy_document.default_policy[0].json : null

  tags = merge(
    var.tags,
    {
      Name        = var.name != "" ? var.name : "kms-key-${var.description}"
      Description = var.description
    }
  )
}

resource "aws_kms_alias" "this" {
  count = length(var.aliases) > 0 ? length(var.aliases) : 0

  name          = "alias/${var.aliases[count.index]}"
  target_key_id = aws_kms_key.this.key_id
}

# Default policy that allows root account and key administrators
data "aws_iam_policy_document" "default_policy" {
  count = var.enable_default_policy ? 1 : 0

  statement {
    sid       = "Enable IAM User Permissions"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }

  dynamic "statement" {
    for_each = length(var.key_administrators) > 0 ? [1] : []
    content {
      sid       = "AllowKeyAdministrators"
      effect    = "Allow"
      actions = [
        "kms:Create*",
        "kms:Describe*",
        "kms:Enable*",
        "kms:List*",
        "kms:Put*",
        "kms:Update*",
        "kms:Revoke*",
        "kms:Disable*",
        "kms:Get*",
        "kms:Delete*",
        "kms:Tag*",
        "kms:Untag*",
        "kms:ScheduleKeyDeletion",
        "kms:CancelKeyDeletion"
      ]
      resources = ["*"]

      principals {
        type        = "AWS"
        identifiers = var.key_administrators
      }
    }
  }

  dynamic "statement" {
    for_each = length(var.key_users) > 0 ? [1] : []
    content {
      sid       = "AllowKeyUsers"
      effect    = "Allow"
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      resources = ["*"]

      principals {
        type        = "AWS"
        identifiers = var.key_users
      }
    }
  }
}

data "aws_caller_identity" "current" {}