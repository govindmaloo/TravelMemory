provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile

  default_tags {
    tags = {
      Project     = var.project_tag
      ManagedBy   = "terraform"
      Application = "travelmemory"
    }
  }
}
