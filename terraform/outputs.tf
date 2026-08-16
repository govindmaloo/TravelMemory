output "aws_region" {
  description = "AWS region in use."
  value       = var.aws_region
}

output "vpc_id" {
  description = "Default VPC ID."
  value       = data.aws_vpc.default.id
}

output "subnet_ids" {
  description = "All subnet IDs in the default VPC."
  value       = data.aws_subnets.default.ids
}

output "web_subnet_id" {
  description = "Subnet for the web EC2 instance (Step 1.5)."
  value       = local.web_subnet_id
}

output "db_subnet_id" {
  description = "Subnet for the database EC2 instance (Step 1.5)."
  value       = local.db_subnet_id
}

output "web_subnet_az" {
  description = "Availability zone of the web subnet."
  value       = data.aws_subnet.default[local.web_subnet_id].availability_zone
}

output "db_subnet_az" {
  description = "Availability zone of the database subnet."
  value       = data.aws_subnet.default[local.db_subnet_id].availability_zone
}

output "ubuntu_ami_id" {
  description = "Ubuntu 22.04 AMI for EC2 (Step 1.5)."
  value       = data.aws_ami.ubuntu.id
}

output "web_security_group_id" {
  description = "Security group ID for the web server."
  value       = aws_security_group.web.id
}

output "db_security_group_id" {
  description = "Security group ID for the database server."
  value       = aws_security_group.db.id
}

output "web_iam_role_name" {
  description = "IAM role name attached to the web EC2 instance."
  value       = aws_iam_role.web.name
}

output "db_iam_role_name" {
  description = "IAM role name attached to the database EC2 instance."
  value       = aws_iam_role.db.name
}

output "web_instance_profile_name" {
  description = "Instance profile for the web server (Step 1.5)."
  value       = aws_iam_instance_profile.web.name
}

output "db_instance_profile_name" {
  description = "Instance profile for the database server (Step 1.5)."
  value       = aws_iam_instance_profile.db.name
}

output "web_instance_id" {
  description = "EC2 instance ID for the web server."
  value       = aws_instance.web.id
}

output "db_instance_id" {
  description = "EC2 instance ID for the database server."
  value       = aws_instance.db.id
}

output "web_public_ip" {
  description = "Public IP of the web server (assignment deliverable)."
  value       = aws_instance.web.public_ip
}

output "web_private_ip" {
  description = "Private IP of the web server (Ansible inventory)."
  value       = aws_instance.web.private_ip
}

output "db_private_ip" {
  description = "Private IP of the database server (MONGO_URI, Ansible)."
  value       = aws_instance.db.private_ip
}
