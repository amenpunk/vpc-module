output "lab_vpc_id" {
  value       = aws_vpc.lab_vpc.id
  description = "The id of the VPC."
}

output "lab_vpc_arn" {
  value       = aws_vpc.lab_vpc.arn
  description = "The ARN of the VPC."
}

output "public_lab_security_group" {
  value       = aws_security_group.public_lab_sg.id
  description = "The ID of the public security group."
}

output "subnet_ids" {
  value = { for k, subnet in aws_subnet.lab_subnets : k => subnet.id }
}
