# Infrastructure

This directory contains the Terraform infrastructure code for Assignment 1.

## Structure

- **`env/dev`**: The instantiation of the infrastructure for the Development environment. This is where `terraform plan` and `apply` are run.
- **`modules/`**: Reusable Terraform modules.
    - **`vpc`**: Networking (VPC, Subnets, IGW, NAT).
    - **`security`**: Security Groups.
    - **`iam`**: IAM Roles and Policies.
    - **`platform`**: ECS Cluster, Task Definitions, Services, Load Balancers.
    - **`observability`**: CloudWatch Logs, Alarms, KMS Keys.
- **`bootstrap/`**: (Optional) Initial setup scripts or config.

## Usage

To deploy the development environment:

```bash
cd infra/env/dev
terraform init
terraform plan
terraform apply
```

Note: You need valid AWS credentials configured.
