output "db_endpoint" {
  description = "RDS database endpoint"
  value       = aws_rds_cluster.main.endpoint
  sensitive   = true
}

output "db_reader_endpoint" {
  description = "RDS database reader endpoint"
  value       = aws_rds_cluster.main.reader_endpoint
  sensitive   = true
}

output "db_name" {
  description = "Database name"
  value       = aws_rds_cluster.main.database_name
}

output "db_username" {
  description = "Database username"
  value       = aws_rds_cluster.main.master_username
  sensitive   = true
}

output "db_port" {
  description = "Database port"
  value       = aws_rds_cluster.main.port
}
