locals {
  name_prefix = "travelmemory-${var.environment}"
  # IPv6 CIDRs contain ":" (e.g. 2a02:.../128); IPv4 use cidr_blocks (e.g. 1.2.3.4/32).
  ssh_is_ipv6 = strcontains(var.ssh_cidr, ":")
}

resource "aws_security_group" "web" {
  name        = "${local.name_prefix}-web-sg"
  description = "TravelMemory web server - SSH from admin, HTTP/HTTPS from internet"
  vpc_id      = data.aws_vpc.default.id

  dynamic "ingress" {
    for_each = local.ssh_is_ipv6 ? [] : [1]
    content {
      description = "SSH from your IP (IPv4)"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [var.ssh_cidr]
    }
  }

  dynamic "ingress" {
    for_each = local.ssh_is_ipv6 ? [1] : []
    content {
      description      = "SSH from your IP (IPv6)"
      from_port        = 22
      to_port          = 22
      protocol         = "tcp"
      ipv6_cidr_blocks = [var.ssh_cidr]
    }
  }

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound (IPv4)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description      = "All outbound (IPv6)"
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "${local.name_prefix}-web-sg"
  }
}

resource "aws_security_group" "db" {
  name        = "${local.name_prefix}-db-sg"
  description = "TravelMemory MongoDB - MongoDB and SSH from web; SSH from admin IP"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description     = "MongoDB from web server only"
    from_port       = 27017
    to_port         = 27017
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  ingress {
    description     = "SSH from web server (Ansible ProxyJump)"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  dynamic "ingress" {
    for_each = local.ssh_is_ipv6 ? [] : [1]
    content {
      description = "SSH from your IP during setup (IPv4)"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [var.ssh_cidr]
    }
  }

  dynamic "ingress" {
    for_each = local.ssh_is_ipv6 ? [1] : []
    content {
      description      = "SSH from your IP during setup (IPv6)"
      from_port        = 22
      to_port          = 22
      protocol         = "tcp"
      ipv6_cidr_blocks = [var.ssh_cidr]
    }
  }

  egress {
    description = "Outbound for apt / MongoDB packages"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name_prefix}-db-sg"
  }
}
