variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "ap-south-1"
}

variable "aws_profile" {
  description = "AWS CLI profile (use default with IAM access keys in ~/.aws/credentials)."
  type        = string
  default     = "default"
}

variable "project_tag" {
  description = "Value for the Project tag on all resources."
  type        = string
  default     = "travelmemory-terraform"
}

variable "environment" {
  description = "Environment name used in resource names."
  type        = string
  default     = "dev"
}

variable "ssh_cidr" {
  description = "Your public IP for SSH to web (and db during setup). IPv4: x.x.x.x/32. IPv6: addr/128."
  type        = string
}

variable "key_name" {
  description = "Name of an existing EC2 key pair in this region (create in AWS Console first)."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for web and db servers. Stay on t2.micro (Free Tier eligible)."
  type        = string
  default     = "t2.micro"

  validation {
    condition     = contains(["t2.micro", "t3.micro", "t4g.micro"], var.instance_type)
    error_message = "Use only Free Tier eligible types: t2.micro, t3.micro, or t4g.micro."
  }
}

variable "root_volume_size" {
  description = "Root EBS volume size (GiB) per instance. 8 GiB is enough; 2x8 stays under 30 GiB Free Tier."
  type        = number
  default     = 8

  validation {
    condition     = var.root_volume_size >= 8 && var.root_volume_size <= 30
    error_message = "Keep root volume between 8 and 30 GiB to minimize cost."
  }
}
