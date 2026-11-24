output "lab_vpc_arn" {
  value       = aws_vpc.lab_vpc.arn
  description = "The ARN of the VPC."
}

output "acl_id" {
  value       = aws_network_acl.lab_acls.id
  description = "acl id of the VPC."
}

output "lab_security_group_id" {
  value       = aws_security_group.lab_sg.id
  description = "The ID of the security group."
}
