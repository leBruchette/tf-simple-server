# had issues resolved the envars when running init, but these commands work when running directly in a shell
# leaving here for copy/pasting
# note - .private/* is intended to be .gitignore'd as this script contains mildly sensitive information
#init-remote-backend:
#	source .private/export_backend_envars.sh && \
#	terraform init -backend-config="bucket=$(echo $TF_VAR_bucket)" -backend-config="key=$(echo $TF_VAR_key)" -backend-config="region=$(echo $TF_VAR_region)" -backend-config="dynamodb_table=$(echo $TF_VAR_dynamodb_table)"

cost-estimate:
	./scripts/cost_estimate.sh
	rm tfplan.binary tfplan.json

plan:
	terraform plan

apply:
	terraform apply

destroy:
	terraform destroy