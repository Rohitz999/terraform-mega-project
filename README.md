# Terraform Mega Project

A comprehensive Infrastructure as Code (IaC) solution using Terraform to deploy a containerized application on AWS ECS with load balancing and networking.

## Project Structure

```
terraform-mega-project/
├── modules/                      # Reusable Terraform modules
│   ├── alb/                      # Application Load Balancer module
│   │   ├── main.tf              # ALB, target group, and listener resources
│   │   ├── output.tf            # Module outputs (ARN, DNS name, etc.)
│   │   └── variable.tf          # Input variables
│   ├── iam/                      # IAM roles and policies module
│   │   ├── main.tf              # IAM role definitions
│   │   ├── output.tf            # Role ARNs for other modules
│   │   └── variable.tf          # Input variables
│   └── vpc/                      # VPC and networking module
│       ├── main.tf              # VPC, subnets, security groups
│       ├── output.tf            # VPC IDs and subnet IDs
│       └── variable.tf          # Input variables
├── terraform-ecs-nodejs/        # Main ECS application configuration
│   ├── main.tf                  # ECS cluster, task definition, service
│   ├── variable.tf              # Input variables
│   ├── provider.tf              # AWS provider configuration
│   ├── locals.tf                # Local values (naming conventions)
│   ├── output.tf                # Stack outputs
│   └── terraform.tfvars         # Variable values (auto-loaded)
└── README.md                    # This file
```

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- AWS CLI configured with credentials
- AWS Account with appropriate permissions

## Quick Start

### 1. Navigate to the ECS configuration directory

```bash
cd terraform-ecs-nodejs
```

### 2. Initialize Terraform

```bash
terraform init
```

This will download the necessary providers and modules.

### 3. Review the plan

```bash
terraform plan
```

This shows you what resources will be created.

### 4. Apply the configuration

```bash
terraform apply
```

When prompted, review the changes and type `yes` to proceed.

## Configuration

### Variables

Edit `terraform-ecs-nodejs/terraform.tfvars` to customize:

- **region** - AWS region (default: ap-south-1)
- **env** - Environment name (dev, staging, prod)
- **project_name** - Project name for resource naming
- **cidr** - VPC CIDR block (e.g., 10.0.0.0/16)
- **public_subnets** - List of public subnet CIDR blocks
- **azs** - List of availability zones
- **image** - Docker image for ECS tasks (e.g., nginx:latest)

Example:
```hcl
region       = "ap-south-1"
env          = "dev"
project_name = "nova-project"
cidr         = "10.0.0.0/16"
public_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
azs            = ["ap-south-1a", "ap-south-1b"]
image        = "nginx:latest"
```

## Modules

### VPC Module (`modules/vpc/`)

Creates:
- VPC with configurable CIDR
- Public subnets across multiple AZs
- Internet Gateway
- Route tables and routes
- Security groups for ALB and ECS

**Inputs:**
- `cidr` - VPC CIDR block
- `public_subnets` - List of subnet CIDR blocks
- `azs` - List of availability zones
- `env` - Environment name

**Outputs:**
- `vpc_id` - VPC ID
- `public_subnet_ids` - List of public subnet IDs
- `ecs_security_group_id` - Security group for ECS tasks
- `alb_security_group_id` - Security group for ALB

### ALB Module (`modules/alb/`)

Creates:
- Application Load Balancer
- Target group
- Listener rules

**Inputs:**
- `vpc_id` - VPC ID
- `public_subnet_ids` - Subnet IDs for ALB
- `alb_security_group_id` - Security group ID
- `env` - Environment name

**Outputs:**
- `alb_arn` - Load balancer ARN
- `alb_dns_name` - Load balancer DNS name
- `target_group_arn` - Target group ARN
- `alb_zone_id` - Zone ID for Route53 (if needed)

### IAM Module (`modules/iam/`)

Creates:
- ECS task execution role with permissions for CloudWatch Logs and ECR

**Inputs:**
- `env` - Environment name

**Outputs:**
- `execution_role_arn` - ARN of the ECS task execution role

## Outputs

After `terraform apply`, the following outputs are available:

```bash
terraform output
```

Key outputs include:
- Load balancer DNS name for accessing the application
- ECS cluster information
- VPC and subnet details

## Destroying Resources

To remove all created resources:

```bash
terraform destroy
```

Review the plan and type `yes` when prompted.

## Troubleshooting

### Validation Errors

```bash
terraform validate
```

Ensures your configuration is syntactically correct.

### Format Issues

```bash
terraform fmt
```

Automatically formats your Terraform files.

### State Issues

If Terraform state becomes out of sync:

```bash
terraform refresh
```

## Notes

- The ALB has deletion protection enabled to prevent accidental deletion. Modify `enable_deletion_protection` in `modules/alb/main.tf` if needed.
- Task definitions use Fargate launch type (serverless)
- Public subnets with auto-assigned public IPs for container access

## Cost Optimization

- Use spot instances if switching to EC2 launch type
- Adjust task count in `terraform-ecs-nodejs/main.tf` based on load
- Consider using auto-scaling policies

## Support

For issues or questions, check the Terraform documentation or AWS console for detailed error messages.
