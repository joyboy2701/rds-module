output "key_id" {
  description = "The globally unique identifier for the key"
  value       = aws_kms_key.this.key_id
}

output "key_arn" {
  description = "The Amazon Resource Name (ARN) of the key"
  value       = aws_kms_key.this.arn
}

output "key_alias_arns" {
  description = "ARNs of all created key aliases"
  value       = aws_kms_alias.this[*].arn
}

output "key_alias_names" {
  description = "Names of all created key aliases"
  value       = aws_kms_alias.this[*].name
}