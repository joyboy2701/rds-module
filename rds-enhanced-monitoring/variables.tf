variable "instance_name" {
  description = "The name to use for all the instance resources"
  type        = string
}

variable "project" {
  description = "project"
  type        = string
}

variable "environment" {
  description = "The name of environment"
  type        = string
}

variable "iam_role_name" {
  description = "The name of the IAM Role to be used by CloudTrail to delivery logs to CloudWatch Logs group."
  type        = string
}