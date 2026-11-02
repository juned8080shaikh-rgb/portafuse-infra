resource "aws_security_group" "database_client" {
  name_prefix = "${local.name}-db-client-"
  description = "Attached to workloads requiring PostgreSQL access"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name}-db-client"
  }
}

resource "aws_security_group" "database" {
  name_prefix = "${local.name}-database-"
  description = "Protects the Portafuse PostgreSQL database"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name}-database"
  }
}

resource "aws_vpc_security_group_egress_rule" "client_to_database" {
  security_group_id            = aws_security_group.database_client.id
  referenced_security_group_id = aws_security_group.database.id

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

  description = "Allow clients to connect to PostgreSQL"
}

resource "aws_vpc_security_group_ingress_rule" "database_from_client" {
  security_group_id            = aws_security_group.database.id
  referenced_security_group_id = aws_security_group.database_client.id

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

  description = "Allow PostgreSQL from designated database clients"
}

resource "aws_db_subnet_group" "main" {
  name        = "${local.name}-database"
  description = "Private database subnets across two Availability Zones"

  subnet_ids = [
    aws_subnet.main["database_a"].id,
    aws_subnet.main["database_b"].id
  ]

  tags = {
    Name = "${local.name}-database"
  }
}