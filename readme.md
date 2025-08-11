# tf-simple-server

Infrastructure as Code (IaC) for deploying the [`go-simple-server`](https://github.com/leBruchette/go-simple-server) behind an AWS API Gateway using Terraform.

## 🚀 Overview

This project provisions a simple HTTP server on AWS using Terraform. It sets up:
- A VPC with public subnets
- An EC2 instance running the Go-based server
- An API Gateway that proxies requests to the EC2 instance
- Security groups and IAM roles for secure access

## 📁 Project Structure

```
.
├── api.tf          # API Gateway configuration
├── main.tf         # Core resources and orchestration
├── network.tf      # VPC, subnets, and networking setup
├── outputs.tf      # Output values like public IP and API endpoint
├── vars.tf         # Input variables
├── versions.tf     # Provider and Terraform version constraints
├── scripts/        # Helper scripts (e.g., user_data)
└── Makefile        # Optional automation commands
```

## 🧱 Requirements

- Terraform ≥ 1.0
- AWS CLI configured with appropriate credentials
- An existing key pair for EC2 access

## ⚙️ Usage

1. Clone the repo:
   ```bash
   git clone https://github.com/leBruchette/tf-simple-server.git
   cd tf-simple-server
   ```

2. Set terraform variables in `scripts/export_backend_envars.sh` for bootstrapping an S3 backend to store terraform state
  ```bash
  #!/bin/bash
  # just an example of setting envars required for the s3 backend
  # copy this script into .private/export_backend_envars.sh and add your details (./private/** is gitignored)
  # don't forget to 'source .private/export_backend_envars' prior to running terraform init
  export TF_VAR_bucket="YOUR_BUCKET_NAME"
  export TF_VAR_key="YOUR_BUCKET_KEY"
  export TF_VAR_region="YOUR_AWS_REGION"
  export TF_VAR_dynamodb_table="YOUR_TERRAFORM_LOCK_TABLE"
  ```

2. Initialize Terraform with backend configuration variables:
   ```bash
   terraform init \
   -backend-config="bucket=$(echo $TF_VAR_bucket)" \
   -backend-config="key=$(echo $TF_VAR_key)" \
   -backend-config="region=$(echo $TF_VAR_region)" \
   -backend-config="dynamodb_table=$(echo $TF_VAR_dynamodb_table)"
   ```

3. Review and apply the configuration.:
   ```bash
   terraform plan
   # push_image=true will pull go-simple-server from ghcr and pushes to ecr
   terraform apply -var "push_image=true" 
   ```

4. After deployment, Terraform will output:
    - API Gateway endpoint

## 💰 Cost Estimate:
To estimate AWS resource costs before deployment, you can use the provided Makefile target `cost-estimate`:

```bash
make cost-estimate
````

This will install, authenticate and run `infracost` and provide a cost breakdown of your infrastructure using `terraform plan`
```bash
Project: leBruchette/tf-simple-server/tfplan.json

 Name                                                      Monthly Qty  Unit                  Monthly Cost   
                                                                                                             
 aws_instance.simpleserver                                                                                   
 ├─ Instance usage (Linux/UNIX, on-demand, t3.micro)               730  hours                        $7.59   
 └─ root_block_device                                                                                        
    └─ Storage (general purpose SSD, gp2)                            8  GB                           $0.80   
                                                                                                             
 aws_apigatewayv2_api.http_api                                                                               
 └─ Requests (first 300M)                             Monthly cost depends on usage: $1.00 per 1M requests   
                                                                                                             
 aws_ecr_repository.simpleserver                                                                             
 └─ Storage                                           Monthly cost depends on usage: $0.10 per GB            
                                                                                                             
 OVERALL TOTAL                                                                                      $8.39 

*Usage costs can be estimated by updating Infracost Cloud settings, see docs for other options.

──────────────────────────────────
19 cloud resources were detected:
∙ 3 were estimated
∙ 16 were free

┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┳━━━━━━━━━━━━━━━┳━━━━━━━━━━━━━┳━━━━━━━━━━━━┓
┃ Project                                            ┃ Baseline cost ┃ Usage cost* ┃ Total cost ┃
┣━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━╋━━━━━━━━━━━━━━━╋━━━━━━━━━━━━━╋━━━━━━━━━━━━┫
┃ leBruchette/tf-simple-server/tfplan.json           ┃            $8 ┃           - ┃         $8 ┃
┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┻━━━━━━━━━━━━━━━┻━━━━━━━━━━━━━┻━━━━━━━━━━━━┛
```

## 🔐 Security Notes

- The EC2 instance is publicly accessible via API Gateway.
- Security groups restrict access to port 80.
- You can customize CIDR blocks and IAM roles in `vars.tf`.

## 🧹 Cleanup

To destroy all resources:
```bash
terraform destroy
```

## 📄 License

MIT License. See [LICENSE](LICENSE) for details.
