terraform {
  required_version = ">= 1.12.0"

  required_providers {
    aws  = "~> 6.7"
    null = "~> 3.0"
  }


  // terraform init -backend-config="bucket=$(echo $TF_VAR_bucket)" -backend-config="key=$(echo $TF_VAR_key)" -backend-config="region=$(echo $TF_VAR_region)" -backend-config="dynamodb_table=$(echo $TF_VAR_dynamodb_table)"
  backend "s3" {
    # bucket         = "689385914997-terraform-state-bucket"
    # key            = "terraform/states/689385914997-tf-httpbin.tfstate"
    # region         = "us-east-1"
    # dynamodb_table = "689385914997-terraform-locks"
  }
}

