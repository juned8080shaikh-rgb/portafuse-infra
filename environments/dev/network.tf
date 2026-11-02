data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

locals {
  name = "portafuse-dev"

  azs = slice(
    sort(data.aws_availability_zones.available.names),
    0,
    2
  )

  subnets = {
    public_a = {
      cidr = "10.20.0.0/24"
      az   = local.azs[0]
      tier = "public"
    }
    public_b = {
      cidr = "10.20.1.0/24"
      az   = local.azs[1]
      tier = "public"
    }
    app_a = {
      cidr = "10.20.16.0/20"
      az   = local.azs[0]
      tier = "app"
    }
    app_b = {
      cidr = "10.20.32.0/20"
      az   = local.azs[1]
      tier = "app"
    }
    database_a = {
      cidr = "10.20.64.0/24"
      az   = local.azs[0]
      tier = "database"
    }
    database_b = {
      cidr = "10.20.65.0/24"
      az   = local.azs[1]
      tier = "database"
    }
  }
}

resource "aws_vpc" "main" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${local.name}-vpc"
  }
}

resource "aws_subnet" "main" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = false

  tags = merge(
    {
      Name = "${local.name}-${each.key}"
      Tier = each.value.tier
    },
    each.value.tier == "public" ? {
      "kubernetes.io/role/elb" = "1"
    } : {},
    each.value.tier == "app" ? {
      "kubernetes.io/role/internal-elb" = "1"
    } : {}
  )
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.name}-igw"
  }
}

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "${local.name}-nat-eip"
  }
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.main["public_a"].id

  depends_on = [aws_internet_gateway.main]

  tags = {
    Name = "${local.name}-nat"
  }
}

resource "aws_route_table" "main" {
  for_each = toset(["public", "app", "database"])

  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.name}-${each.key}-routes"
  }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.main["public"].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route" "app_internet" {
  route_table_id         = aws_route_table.main["app"].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main.id
}

resource "aws_route_table_association" "main" {
  for_each = local.subnets

  subnet_id = aws_subnet.main[each.key].id

  route_table_id = aws_route_table.main[
    each.value.tier
  ].id
}