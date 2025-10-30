output "rolename" {
  value       = aws_iam_role.role.name
  description = "name of instance profile role"
}

output "rolearn" {
  value       = aws_iam_role.role.arn
  description = "name of the insance profile role"
}