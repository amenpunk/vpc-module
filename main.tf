resource "aws_vpc" "lab_vpc" {
  cidr_block = var.vpc_cidr
  tags = {
    Name = var.vpc_name
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_subnet" "lab_subnets" {
  for_each                = var.vpc_cidr_blocks
  vpc_id                  = aws_vpc.lab_vpc.id
  cidr_block              = each.value
  availability_zone       = endswith(each.key, "_a") ? data.aws_availability_zones.available.names[0] : data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = startswith(each.key, "public")
  tags = {
    Name = "${var.vpc_name}-${each.key}"
  }
}

resource "aws_security_group" "lab_sg" {
  name        = "${var.vpc_name}-sg"
  description = "Security group for ${var.vpc_name}"
  vpc_id      = aws_vpc.lab_vpc.id
  tags = {
    Name = "${var.vpc_name}-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allowed_ports" {
  for_each          = toset(var.allowed_ports)
  security_group_id = aws_security_group.lab_sg.id
  cidr_ipv4         = aws_vpc.lab_vpc.cidr_block
  from_port         = each.value
  ip_protocol       = "tcp"
  to_port           = each.value
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.lab_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_network_acl" "lab_acls" {
  vpc_id = aws_vpc.lab_vpc.id
  subnet_ids = [
    for k, subnet in aws_subnet.lab_subnets : subnet.id
    if startswith(k, "public")
  ]
  ingress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  egress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  tags = {
    Name = "${var.vpc_name}-acls"
  }
}

resource "aws_internet_gateway" "lab_igw" {
  vpc_id = aws_vpc.lab_vpc.id
  tags = {
    Name = "${var.vpc_name}-igw"
  }
}

resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.lab_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lab_igw.id
  }
  tags = {
    Name = "${var.vpc_name}-public-rt"
  }
}

resource "aws_route_table" "private_route_table" {
  vpc_id = aws_vpc.lab_vpc.id
  tags = {
    Name = "${var.vpc_name}-private-rt"
  }
}

resource "aws_route_table_association" "lab_table_assoc" {
  for_each       = aws_subnet.lab_subnets
  subnet_id      = each.value.id
  route_table_id = startswith(each.key, "public") ? aws_route_table.public_route_table.id : aws_route_table.private_route_table.id
}

