resource "aws_vpc" "lab_vpc" {
  cidr_block = var.vpc_cidr
  tags = {
    Name = var.vpc_name
  }
}

resource "aws_subnet" "lab_subnets" {
  for_each   = var.vpc_cidr_blocks
  vpc_id     = aws_vpc.lab_vpc.id
  cidr_block = each.value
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

resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4" {
  security_group_id = aws_security_group.lab_sg.id
  cidr_ipv4         = aws_vpc.lab_vpc.cidr_block
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_network_acl" "lab_acls" {
  vpc_id     = aws_vpc.lab_vpc.id
  subnet_ids = [for subnet in aws_subnet.lab_subnets : subnet.id]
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
