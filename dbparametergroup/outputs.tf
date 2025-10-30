output "this_parametergroupname" {
  description = "parameter group name"
  value       = aws_db_parameter_group.this.name
}

output "this_parametergroupclustername" {
  description = "cluster parameter group name"
  value       = aws_rds_cluster_parameter_group.this.name
}