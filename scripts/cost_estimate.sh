# check if infracost is installed
if ! command -v infracost >/dev/null 2>&1; then
  echo "Installing Infracost..."
  sudo curl -fsSL https://raw.githubusercontent.com/infracost/infracost/master/scripts/install.sh | sh
fi

echo "Authenticating with Infracost..."
# check if we have an api key and set as envar, otherwise login to authenticate using your browser
api_key=$(awk '/api_key:/ {print $2}' ~/.config/infracost/credentials.yml)
if [ -z "$api_key" ]; then
  infracost auth login
else
  export INFRACOST_API_KEY="$api_key"
fi

# Generate cost estimate
echo "Generating Terraform plan..."
rm -f tfplan.binary tfplan.json
terraform plan -out=tfplan.binary && terraform show -json tfplan.binary > tfplan.json
echo "Running Infracost breakdown..."
infracost breakdown --path tfplan.json
