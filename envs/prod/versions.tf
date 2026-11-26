terraform {
  required_version = ">= 1.10"
  required_providers { aws = { source = "hashicorp/aws", version = "~> 5.80" } }
  backend "s3" {
    bucket       = "REPLACE-tfstate-bucket"
    key          = "prod/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true # native S3 locking (TF >= 1.10)
  }
}
provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Environment = var.environment
      ManagedBy   = "terraform"
      Repo        = "infra-aws"
      DataClass   = "confidential" # Vanta uses tags for asset ownership/classification
      Owner       = var.owner_email
    }
  }
}
