
# ------- terraform/outputs.tf -------
output "instance_public_ips" {
  description = "Public IPs of EC2 instances"
  value       = module.ec2_instances.public_ips
}

output "instance_ids" {
  description = "Instance IDs"
  value       = module.ec2_instances.instance_ids
}

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "ssh_command" {
  description = "SSH command to connect"
  value       = "ssh -i ~/.ssh/terraform-ansible-key ubuntu@${module.ec2_instances.public_ips[0]}"
}
