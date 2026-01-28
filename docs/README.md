# GCC Controls Map and SHIP-HAT Integration

## 1. GCC-Ready Controls Map

| GCC Control Domain | Implementation in this Assignment |
| :--- | :--- |
| **Network Segmentation** | VPC with Public/Private subnets across 2 AZs. App resources in Private subnets. |
| **Least Privilege (IAM)** | Scoped IAM roles for ECS Task Execution and Task Role. No wildcards in critical permissions. |
| **Encryption at Rest** | KMS CMK used for CloudWatch Logs and defined for S3/EBS encryption (via KMS module). |
| **Encryption in Transit** | ALB set up for TLS termination (HTTPS) forwarding to containers. |
| **Logging & Monitoring** | CloudWatch Log Group with KMS encryption. Alarms for CPU % and 5xx errors. |
| **Infrastructure as Code** | Terraform used for all resources. State stored in S3 with DynamoDB locking. |
| **Policy Enforcement** | CI/CD pipeline enforces `terraform validate`, `tflint`, and `trivy` scans before apply. |

## 2. SHIP-HAT Integration Strategy

SHIP-HAT (Secure Hybrid Integration Pipeline - Hive Agile Testing) is the Singapore GovTech CI/CD platform.

To integrate this solution with SHIP-HAT:

1.  **Source Code**: Repository would be hosted on **SHIP-HAT GitLab**.
2.  **CI Pipeline**:
    *   Migrate GitHub Actions steps to **GitLab CI (`.gitlab-ci.yml`)**.
    *   Use SHIP-HAT provided runners (Runner images usually pre-hardened).
3.  **Compliance Scanning**:
    *   Integrate **Modify** stage to run **Sonarqube** (Code Quality).
    *   Integrate **Fortify** / **Checkmarx** (SAST).
    *   Integrate **Twistlock** / **Trivy** (Container Scanning) - *Already included Trivy*.
4.  **Deployment**:
    *   Use **SHIP-HAT CD** (component of GitLab or Bamboo) to trigger Terraform apply.
    *   Enforce **Manual Approval** gates for Production environment (as modeled in GitHub Actions Environment).
5.  **Connectivity**:
    *   Ensure SHIP-HAT runners have connectivity to the target AWS GCC VPC (usually via Transit Gateway or Direct Connect).

## 3. Architecture Diagram

```mermaid
graph TD
    User((User)) -->|HTTPS| ALB[Application Load Balancer]
    subgraph VPC ["VPC (10.0.0.0/16)"]
        subgraph Public_Subnets ["Public Subnets"]
            ALB
            NAT[NAT Gateway]
        end
        subgraph Private_Subnets ["Private Subnets"]
            ECS[ECS Fargate Service]
            ECS -->|Pull Image| ECR[ECR Repository]
            ECS -->|Logs| CW[CloudWatch Logs]
        end
    end
    
    ALB -->|HTTP| ECS
    ECS -->|Outbound| NAT
    NAT -->|Internet| IGW[Internet Gateway]
```

## 4. Threat Model (Short)

*   **Threat**: Public access to container.
    *   **Mitigation**: Containers in private subnets, only accept traffic from ALB Security Group.
*   **Threat**: Unencrypted Secrets.
    *   **Mitigation**: Use Systems Manager Parameter Store or Secrets Manager (not fully effectively impl in simple demo but recommended), KMS for state/logs.
*   **Threat**: Malicious Image.
    *   **Mitigation**: ECR Image Scanning on push, Pipeline Trivy scan.
