terraform {
  required_version = ">= 1.12.0"

  required_providers {
    aws  = "~> 6.7"
    null = "~> 3.0"
  }

  // All of the required configuration is passed from the command line, give all of the TF_VAR_* variables are set
  // terraform init -backend-config="bucket=$(echo $TF_VAR_bucket)" -backend-config="key=$(echo $TF_VAR_key)" -backend-config="region=$(echo $TF_VAR_region)" -backend-config="dynamodb_table=$(echo $TF_VAR_dynamodb_table)"
  backend "s3" {}
}

