# ------- ansible/inventory/dynamic_inventory.py -------
#!/usr/bin/env python3
"""
Dynamic Inventory Script for AWS EC2 Instances
Fetches running instances and returns Ansible inventory
"""

import boto3
import json
import sys
import os

def get_inventory():
    """Fetch EC2 instances and build Ansible inventory"""
    
    # Configuration
    region = os.environ.get('AWS_REGION', 'ap-south-1')
    ssh_user = os.environ.get('ANSIBLE_SSH_USER', 'ubuntu')
    ssh_key = os.environ.get('ANSIBLE_SSH_KEY', os.path.expanduser('~/.ssh/terraform-ansible-key'))
    
    try:
        # Initialize EC2 client
        ec2 = boto3.client('ec2', region_name=region)
        
        # Fetch running instances
        response = ec2.describe_instances(
            Filters=[
                {'Name': 'instance-state-name', 'Values': ['running']},
                {'Name': 'tag:ManagedBy', 'Values': ['Terraform']}
            ]
        )
        
        # Build inventory
        hosts = []
        hostvars = {}
        groups = {
            'webservers': [],
            'all': []
        }
        
        for reservation in response['Reservations']:
            for instance in reservation['Instances']:
                public_ip = instance.get('PublicIpAddress')
                private_ip = instance.get('PrivateIpAddress')
                instance_id = instance.get('InstanceId')
                
                if public_ip:
                    hosts.append(public_ip)
                    groups['all'].append(public_ip)
                    
                    # Get tags
                    tags = {tag['Key']: tag['Value'] for tag in instance.get('Tags', [])}
                    
                    # Add to role-based groups
                    if tags.get('Role') == 'webserver':
                        groups['webservers'].append(public_ip)
                    
                    # Build host variables
                    hostvars[public_ip] = {
                        'ansible_host': public_ip,
                        'ansible_user': ssh_user,
                        'ansible_ssh_private_key_file': ssh_key,
                        'ansible_python_interpreter': '/usr/bin/python3',
                        'instance_id': instance_id,
                        'private_ip': private_ip,
                        'instance_name': tags.get('Name', 'unknown'),
                        'environment': tags.get('Environment', 'unknown'),
                        'role': tags.get('Role', 'unknown')
                    }
        
        # Build final inventory structure
        inventory = {
            'all': {
                'hosts': groups['all'],
                'vars': {
                    'ansible_connection': 'ssh',
                    'ansible_ssh_common_args': '-o StrictHostKeyChecking=no'
                }
            },
            'webservers': {
                'hosts': groups['webservers']
            },
            '_meta': {
                'hostvars': hostvars
            }
        }
        
        return inventory
        
    except Exception as e:
        print(json.dumps({'error': str(e)}), file=sys.stderr)
        sys.exit(1)

def main():
    """Main function"""
    inventory = get_inventory()
    print(json.dumps(inventory, indent=2))

if __name__ == '__main__':
    main()
