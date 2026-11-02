resource "aws_secretsmanager_secret" "cache" {
  name                    = "portafuse/dev/cache/Redis"
  description             = "Portafuse Redis authentication credentials"
  recovery_window_in_days = 30
}

ephemeral "aws_secretsmanager_secret_version" "cache" {
  secret_id = aws_secretsmanager_secret.cache.arn
}

resource "aws_elasticache_replication_group" "main" {
  replication_group_id = "${local.name}-redis"
  description          = "Portafuse development product cache"

  engine               = "redis"
  engine_version       = "7.1"
  parameter_group_name = "default.redis7"

  node_type          = "cache.t4g.micro"
  num_cache_clusters = 1
  port               = 6379

  automatic_failover_enabled = false
  multi_az_enabled           = false

  subnet_group_name = aws_elasticache_subnet_group.main.name

  security_group_ids = [
    aws_security_group.cache.id
  ]

  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
  transit_encryption_mode    = "required"

  auth_token_wo = jsondecode(
    ephemeral.aws_secretsmanager_secret_version.cache.secret_string
  ).password

  auth_token_wo_version = 1

  auto_minor_version_upgrade = true
  snapshot_retention_limit   = 0

  tags = {
    Name = "${local.name}-redis"
  }
}