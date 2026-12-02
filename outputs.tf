output "lab_vpc_arn" {
  value       = aws_vpc.lab_vpc.arn
  description = "The ARN of the VPC."
}

output "lab_security_group_id" {
  value       = aws_security_group.lab_sg.id
  description = "The ID of the security group."
}

output "subnet_ids" {
  value = { for k, subnet in aws_subnet.lab_subnets : k => subnet.id }
}
