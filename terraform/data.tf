# Default VPC (cost-optimized — no custom VPC or NAT Gateway).
# See docs/ARCHITECTURE.md

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_subnet" "default" {
  for_each = toset(data.aws_subnets.default.ids)
  id       = each.value
}

# Ubuntu 22.04 LTS — used in a later step for EC2
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# AZs where the chosen instance type can run (avoids ap-south-1c t2.micro errors).
data "aws_ec2_instance_type_offerings" "app" {
  filter {
    name   = "instance-type"
    values = [var.instance_type]
  }
  location_type = "availability-zone"
}

# Pick subnets in AZs that support var.instance_type (e.g. t2.micro not in ap-south-1c).
locals {
  instance_type_azs = toset(data.aws_ec2_instance_type_offerings.app.locations)

  eligible_subnet_ids = sort([
    for id, subnet in data.aws_subnet.default : id
    if contains(local.instance_type_azs, subnet.availability_zone)
  ])

  # DB on first eligible subnet; web on second (avoids ap-south-1c and keeps partial applies stable).
  db_subnet_id  = local.eligible_subnet_ids[0]
  web_subnet_id = length(local.eligible_subnet_ids) > 1 ? local.eligible_subnet_ids[1] : local.eligible_subnet_ids[0]
}
