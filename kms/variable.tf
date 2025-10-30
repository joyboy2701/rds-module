variable "description" {
  description = "The description of the key as viewed in AWS console"
  type        = string
  default     = "KMS Key managed by Terraform"
}

variable "enable_key_rotation" {
  description = "Specifies whether key rotation is enabled"
  type        = bool
  default     = true
}

variable "is_enabled" {
  description = "Specifies whether the key is enabled"
  type        = bool
  default     = true
}

variable "key_usage" {
  description = "Specifies the intended use of the key. Defaults to ENCRYPT_DECRYPT, and only symmetric encryption and decryption are supported."
  type        = string
  default     = "ENCRYPT_DECRYPT"
  validation {
    condition     = contains(["ENCRYPT_DECRYPT", "SIGN_VERIFY"], var.key_usage)
    error_message = "Key usage must be either ENCRYPT_DECRYPT or SIGN_VERIFY."
  }
}

variable "multi_region" {
  description = "Indicates whether the KMS key is a multi-Region key"
  type        = bool
  default     = false
}

variable "deletion_window_in_days" {
  description = "Duration in days after which the key is deleted after destruction of the resource"
  type        = number
  default     = 10
  validation {
    condition     = var.deletion_window_in_days >= 7 && var.deletion_window_in_days <= 30
    error_message = "Deletion window must be between 7 and 30 days."
  }
}

variable "enable_default_policy" {
  description = "Whether to enable the default key policy"
  type        = bool
  default     = true
}

variable "aliases" {
  description = "List of aliases to create for the KMS key"
  type        = list(string)
  default     = []
}

variable "key_administrators" {
  description = "List of IAM ARNs that can administer the KMS key"
  type        = list(string)
  default     = []
}

variable "key_users" {
  description = "List of IAM ARNs that can use the KMS key for encryption/decryption"
  type        = list(string)
  default     = []
}

variable "name" {
  description = "Name of the KMS key (used for tagging)"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Additional tags to apply to the KMS key"
  type        = map(string)
  default     = {}
}

variable "project" {
  description = "Project name for tagging"
  type        = string
  default     = ""
}

variable "environment" {
  description = "Environment name for tagging"
  type        = string
  default     = ""
}