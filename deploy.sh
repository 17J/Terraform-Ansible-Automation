# ============================================
# DEPLOYMENT AUTOMATION SCRIPT
# ============================================

# ------- deploy.sh -------
#!/bin/bash
set -e

echo "======================================="
echo "Full Stack Deployment - Terraform + Ansible"
echo "======================================="

# Step 1: Run setup
echo "Running setup script..."
bash setup.sh

# Step 2: Deploy infrastructure
echo ""
echo "======================================="
echo "Step 1: Deploying Infrastructure"
echo "======================================="
cd terraform
terraform init
terraform plan -out=tfplan
terraform apply tfplan

# Get outputs
echo ""
echo "Infrastructure deployed. Getting outputs..."
terraform output

# Step 3: Wait for instances
echo ""
echo "Waiting 60 seconds for instances to fully initialize..."
sleep 60

# Step 4: Test connectivity
echo ""
echo "======================================="
echo "Step 2: Testing Connectivity"
echo "======================================="
cd ../ansible
ansible -i inventory/dynamic_inventory.py all -m ping

# Step 5: Run Ansible playbooks
echo ""
echo "======================================="
echo "Step 3: Configuring Servers"
echo "======================================="
ansible-playbook -i inventory/dynamic_inventory.py playbooks/site.yml

# Step 6: Display results
echo ""
echo "======================================="
echo "Deployment Completed Successfully!"
echo "======================================="
echo ""
echo "Access your servers:"
cd ../terraform
terraform output -json | jq -r '.instance_public_ips.value[]' | while read ip; do
    echo "http://$ip"
done

echo ""
echo "SSH into servers:"
terraform output ssh_command
