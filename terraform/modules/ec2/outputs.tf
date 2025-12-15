output "instance_ids" {
  description = "Instance IDs"
  value       = aws_instance.web[*].id
}

output "public_ips" {
  description = "Public IPs"
  value       = aws_instance.web[*].public_ip
}

output "private_ips" {
  description = "Private IPs"
  value       = aws_instance.web[*].private_ip
}
