terraform {
  required_version = ">= 1.10, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.62.0, < 7.0"
    }
  }

  backend "s3" {
    bucket       = "portafuse-tfstate-16fda22bd0ad10d6719b205460"
    key          = "environments/dev/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = "Portafuse"
      Environment = "dev"
      ManagedBy   = "Terraform"
    }
  }
}