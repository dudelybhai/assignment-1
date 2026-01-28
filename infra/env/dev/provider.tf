terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  backend "s3" {
    bucket         = "terraform-state-bucket-name" # Placeholder
    key            = "assignment-1/dev/terraform.tfstate"
    region         = "ap-southeast-1"
    encrypt        = true
    dynamodb_table = "terraform-lock-table"
  }
}

provider "aws" {
  region = var.region
  
  default_tags {
    tags = {
      Project     = "GCC-Assessment"
      Environment = var.environment
      Owner       = "Candidate"
    }
  }
}
