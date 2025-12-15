# Terraform-Ansible-Automation

![Image Description Here](https://miro.medium.com/v2/resize:fit:1145/1*N-vD2_Ou2EhAcNhHziYJTQ.png)

## 🚀 Quick Start (Fully Automated)

```bash
# One-command deployment
bash deploy.sh
```

## 🔧 Manual Step-by-Step

### Step 1: Setup (SSH Keys + Config)

```bash
bash setup.sh
```

This will:

- Generate SSH key pair (terraform-ansible-key)
- Import public key to AWS
- Create terraform.tfvars
- Configure Ansible
- Set permissions on dynamic inventory script

### Step 2: Deploy Infrastructure

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### Step 3: Test Dynamic Inventory

```bash
cd ../ansible
./inventory/dynamic_inventory.py
ansible -i inventory/dynamic_inventory.py all --list-hosts
ansible -i inventory/dynamic_inventory.py all -m ping
```

### Step 4: Configure Servers

```bash
ansible-playbook -i inventory/dynamic_inventory.py playbooks/site.yml
```

## 🔍 Testing

```bash
# Test dynamic inventory
ansible-inventory -i inventory/dynamic_inventory.py --list

# Test connectivity
ansible -i inventory/dynamic_inventory.py all -m ping

# Run specific playbook
ansible-playbook -i inventory/dynamic_inventory.py playbooks/test_connectivity.yml
```

## 🧹 Clean

```bash
cd terraform
terraform destroy
aws ec2 delete-key-pair --key-name terraform-ansible-keypair --region ap-south-1
rm -f ~/.ssh/terraform-ansible-key*
```
