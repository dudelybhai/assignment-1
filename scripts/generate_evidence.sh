#!/bin/bash
set -e

# Create evidence directory
mkdir -p docs/evidence

echo "Generating Application Verification Evidence..."
# Start App
docker run -d -p 8080:80 --name evidence-app assignment-1-app
sleep 2
# Capture Output
curl -v http://localhost:8080 > docs/evidence/app_curl.txt 2>&1
# Cleanup
docker rm -f evidence-app


echo "Generating Terraform Plan Evidence..."

# Reset files to clean state (idempotency)
git checkout infra/env/dev/provider.tf infra/modules/observability/main.tf

# Overwrite provider.tf with local config
cat > infra/env/dev/provider.tf <<EOF
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  # Backend disabled for evidence generation
}

provider "aws" {
  region = var.region
  access_key = "mock"
  secret_key = "mock"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  
  default_tags {
    tags = {
      Project     = "GCC-Assessment"
      Environment = var.environment
      Owner       = "Candidate"
    }
  }
}
EOF

# Modify observability/main.tf using macOS-compatible sed
# Use temp file to be safe
# 1. Comment out data source
sed 's/data "aws_caller_identity" "current" {}/# data "aws_caller_identity" "current" {}/' infra/modules/observability/main.tf > infra/modules/observability/main.tf.tmp && mv infra/modules/observability/main.tf.tmp infra/modules/observability/main.tf
# 2. Replace usages
sed 's/data\.aws_caller_identity\.current\.account_id/local.current_account_id/g' infra/modules/observability/main.tf > infra/modules/observability/main.tf.tmp && mv infra/modules/observability/main.tf.tmp infra/modules/observability/main.tf

# Create separate locals file for mock value
echo 'locals { current_account_id = "123456789012" }' > infra/modules/observability/locals_mock.tf

# Debug: Print file content to confirm changes
cat infra/modules/observability/main.tf
cat infra/modules/observability/locals_mock.tf

# Run Plan using Docker
docker run --rm -v $(pwd):/workspace -w /workspace/infra/env/dev \
  hashicorp/terraform:latest init -reconfigure

docker run --rm -v $(pwd):/workspace -w /workspace/infra/env/dev \
  hashicorp/terraform:latest plan -no-color > docs/evidence/terraform_plan.txt

# Restore files
git checkout infra/env/dev/provider.tf infra/modules/observability/main.tf
rm infra/modules/observability/locals_mock.tf

echo "Generating Security Scan Evidence..."
trivy fs . > docs/evidence/security_scan.txt

echo "Evidence generation complete! Check docs/evidence/"
