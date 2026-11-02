resource "aws_db_parameter_group" "postgres" {
  name_prefix = "${local.name}-postgres17-"
  family      = "postgres17"
  description = "Portafuse PostgreSQL 17 settings"

  parameter {
    name         = "rds.force_ssl"
    value        = "1"
    apply_method = "pending-reboot"
  }

  tags = {
    Name = "${local.name}-postgres17"
  }
}

resource "aws_db_instance" "postgres" {
  identifier = "${local.name}-postgres"

  engine         = "postgres"
  engine_version = "17.11"
  instance_class = "db.t4g.micro"

  db_name  = "portafuse"
  username = "portafuse_admin"

  manage_master_user_password = true

  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true

  db_subnet_group_name = aws_db_subnet_group.main.name

  vpc_security_group_ids = [
    aws_security_group.database.id
  ]

  parameter_group_name = aws_db_parameter_group.postgres.name

  port                = 5432
  publicly_accessible = false
  multi_az            = false

  backup_retention_period = 7
  backup_window           = "18:00-18:30"
  maintenance_window      = "sun:19:00-sun:20:00"
  copy_tags_to_snapshot   = true

  auto_minor_version_upgrade = true

  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "${local.name}-postgres-final"

  tags = {
    Name = "${local.name}-postgres"
  }
}