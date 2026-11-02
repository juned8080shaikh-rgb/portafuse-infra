resource "aws_security_group" "cache_client" {
  name_prefix = "${local.name}-cache-client-"
  description = "Attached to workloads requiring Redis access"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name}-cache-client"
  }
}

resource "aws_security_group" "cache" {
  name_prefix = "${local.name}-cache-"
  description = "Protects the Portafuse Redis cache"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name}-cache"
  }
}

resource "aws_vpc_security_group_egress_rule" "client_to_cache" {
  security_group_id            = aws_security_group.cache_client.id
  referenced_security_group_id = aws_security_group.cache.id

  ip_protocol = "tcp"
  from_port   = 6379
  to_port     = 6379

  description = "Allow clients to connect to Redis"
}

resource "aws_vpc_security_group_ingress_rule" "cache_from_client" {
  security_group_id            = aws_security_group.cache.id
  referenced_security_group_id = aws_security_group.cache_client.id

  ip_protocol = "tcp"
  from_port   = 6379
  to_port     = 6379

  description = "Allow Redis from designated cache clients"
}

resource "aws_elasticache_subnet_group" "main" {
  name        = "${local.name}-cache"
  description = "Private application subnets for Portafuse cache"

  subnet_ids = [
    aws_subnet.main["app_a"].id,
    aws_subnet.main["app_b"].id
  ]

  tags = {
    Name = "${local.name}-cache"
  }
}