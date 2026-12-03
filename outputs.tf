output "vpc_id" {
  value       = aws_vpc.lab_vpc.id
  description = "The id of the VPC."
}

output "vpc_arn" {
  value       = aws_vpc.lab_vpc.arn
  description = "The ARN of the VPC."
}

output "public_sg" {
  value       = aws_security_group.public_lab_sg.id
  description = "The ID of the public security group."
}

output "private_sg" {
  value       = aws_security_group.private_lab_sg.id
  description = "The ID of the private security group."
}

output "public_subnet" {
  value       = [for k, s in aws_subnet.lab_subnets : s.id if startswith(k, "public")]
  description = "List of public subnet IDs."
}

output "private_subnet" {
  value       = [for k, s in aws_subnet.lab_subnets : s.id if startswith(k, "private")]
  description = "List of private subnet IDs."
}
