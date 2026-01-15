# Terraform-Ansible-Automation

![Image Description Here](https://miro.medium.com/v2/resize:fit:1145/1*N-vD2_Ou2EhAcNhHziYJTQ.png)

## Prerequisites

Ensure the following tools are installed and configured:

### 1. Install AWS CLI v2

```bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
sudo apt install unzip -y
unzip awscliv2.zip
sudo ./aws/install
aws --version
```

### 2. Install Terraform

```bash
sudo apt-get update && sudo apt-get install -y gnupg software-properties-common
wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor | sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt-get install terraform
```

### 3. Install Ansible

```bash
sudo apt update
sudo apt install software-properties-common
sudo apt-add-repository --yes --update ppa:ansible/ansible
sudo apt install ansible -y
```

### 4. Install Python and Modules

```bash
sudo apt update && sudo apt install -y python3 python3-pip &&
pip3 install --user boto3 botocore &&
python3 -c "import boto3; print('boto3 installed successfully:', boto3.__version__)"
```

## 🚀 Quick Start (Fully Automated)

```bash
# Before proceeding, you must open setup.sh and provide your AWS_ACCESS_KEY and AWS_SECRET_KEY, or ensure your AWS CLI is pre-configured with the necessary permissions.

# One-command deployment
sudo chmod +x setup.sh deploy.sh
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
