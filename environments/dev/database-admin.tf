data "aws_ssm_parameter" "admin_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_iam_role" "database_admin" {
  name = "${local.name}-database-admin"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "database_admin_ssm" {
  role       = aws_iam_role.database_admin.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "database_admin" {
  name = "${local.name}-database-admin"
  role = aws_iam_role.database_admin.name
}

resource "aws_security_group" "database_admin" {
  name_prefix = "${local.name}-database-admin-"
  description = "HTTPS access for private administration through SSM"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name}-database-admin"
  }
}

resource "aws_vpc_security_group_egress_rule" "database_admin_https" {
  security_group_id = aws_security_group.database_admin.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443

  description = "Outbound HTTPS for AWS Systems Manager"
}

resource "aws_instance" "database_admin" {
  ami           = data.aws_ssm_parameter.admin_ami.value
  instance_type = "t3.micro"

  subnet_id                   = aws_subnet.main["app_a"].id
  associate_public_ip_address = false

  iam_instance_profile = aws_iam_instance_profile.database_admin.name

  vpc_security_group_ids = [
    aws_security_group.database_admin.id,
    aws_security_group.database_client.id,
    aws_security_group.cache_client.id
  ]

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  credit_specification {
    cpu_credits = "standard"
  }

  lifecycle {
    ignore_changes = [ami]
  }

  depends_on = [
    aws_iam_role_policy_attachment.database_admin_ssm,
    aws_vpc_security_group_egress_rule.database_admin_https,
    aws_route.app_internet
  ]

  tags = {
    Name = "${local.name}-database-admin"
  }
}