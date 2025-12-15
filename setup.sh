# ------- setup.sh -------
#!/bin/bash
set -e

echo "==================================="
echo "Starting Infrastructure Setup"
echo "==================================="

# Configuration
AWS_ACCESS_KEY=""
AWS_SECRET_KEY=""
SSH_KEY_NAME="terraform-ansible-key"
SSH_KEY_PATH="$HOME/.ssh/${SSH_KEY_NAME}"
AWS_REGION="ap-south-1"
KEY_PAIR_NAME="terraform-ansible-keypair"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Step 1: Generate SSH Key if not exists
echo -e "${YELLOW}[1/5] Checking SSH key...${NC}"
if [ ! -f "$SSH_KEY_PATH" ]; then
    echo "Generating new SSH key pair..."
    ssh-keygen -t rsa -b 4096 -f "$SSH_KEY_PATH" -N "" -C "terraform-ansible-automation"
    chmod 600 "$SSH_KEY_PATH"
    chmod 644 "${SSH_KEY_PATH}.pub"
    echo -e "${GREEN}✓ SSH key generated at $SSH_KEY_PATH${NC}"
else
    echo -e "${GREEN}✓ SSH key already exists${NC}"
fi

# Step 2: Import key to AWS
echo -e "${YELLOW}[2/5] Importing SSH key to AWS...${NC}"
KEY_EXISTS=$(aws ec2 describe-key-pairs --key-names "$KEY_PAIR_NAME" --region "$AWS_REGION" 2>/dev/null || echo "NOT_FOUND")

if [[ "$KEY_EXISTS" == "NOT_FOUND" ]]; then
    aws ec2 import-key-pair \
        --key-name "$KEY_PAIR_NAME" \
        --public-key-material fileb://${SSH_KEY_PATH}.pub \
        --region "$AWS_REGION"
    echo -e "${GREEN}✓ Key pair imported to AWS${NC}"
else
    echo -e "${GREEN}✓ Key pair already exists in AWS${NC}"
fi

# Step 3: Create Terraform tfvars file
echo -e "${YELLOW}[3/5] Creating terraform.tfvars...${NC}"
cat > terraform/terraform.tfvars <<EOF
aws_region     = "$AWS_REGION"
environment    = "prod"
instance_count = 3
instance_type  = "t3.small"
key_name       = "$KEY_PAIR_NAME"
EOF
echo -e "${GREEN}✓ terraform.tfvars created${NC}"

# Step 4: Update Ansible configuration
echo -e "${YELLOW}[4/5] Updating Ansible configuration...${NC}"
cat > ansible/ansible.cfg <<EOF
[defaults]
inventory = inventory/dynamic_inventory.py
host_key_checking = False
remote_user = ubuntu
private_key_file = $SSH_KEY_PATH
retry_files_enabled = False
interpreter_python = auto_silent
timeout = 30

[inventory]
enable_plugins = script

[privilege_escalation]
become = True
become_method = sudo
become_user = root
become_ask_pass = False

[ssh_connection]
ssh_args = -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null
EOF
echo -e "${GREEN}✓ ansible.cfg updated${NC}"

# Step 5: Make dynamic inventory executable
echo -e "${YELLOW}[5/5] Setting up dynamic inventory script...${NC}"
chmod +x ansible/inventory/dynamic_inventory.py
echo -e "${GREEN}✓ Dynamic inventory script is executable${NC}"

echo ""
echo -e "${GREEN}==================================="
echo "Setup completed successfully!"
echo "===================================${NC}"
echo ""
echo "Next steps:"
echo "1. cd terraform && terraform init"
echo "2. terraform plan"
echo "3. terraform apply"
echo "4. cd ../ansible && ansible-playbook playbooks/site.yml"
echo ""
