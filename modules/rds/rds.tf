resource "aws_db_instance" "main" {
  allocated_storage       = var.allocated_storage
  storage_type            = "gp2"
  engine                  = "mysql"
  engine_version          = "8.0.36"
  instance_class          = var.instance_class
  db_name                 = var.db_name
  username                = var.master_username
  password                = var.master_userpassword
  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids  = [aws_security_group.rds.id]
  publicly_accessible     = false
  skip_final_snapshot     = true
  storage_encrypted       = true
  backup_retention_period = 7
  enabled_cloudwatch_logs_exports = ["error", "general", "slowquery"]
  multi_az                = true

  tags = {
    Name = "${var.db_name}-mysql"
  }

  # Uncomment to use standalone RDS instead of Aurora
  # count = 0
}
