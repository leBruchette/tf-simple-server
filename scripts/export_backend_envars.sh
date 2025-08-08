#!/bin/bash
# just an example of setting envars required for the s3 backend
# copy this script into .private/export_backend_envars.sh and add your details (./private/** is gitignored)
# don't forget to 'source .private/export_backend_envars' prior to running terraform init
export TF_VAR_bucket="YOUR_BUCKET_NAME"
export TF_VAR_key="YOUR_BUCKET_KEY"
export TF_VAR_region="YOUR_AWS_REGION"
export TF_VAR_dynamodb_table="YOUR_TERRAFORM_LOCK_TABLE"