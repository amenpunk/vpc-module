variable "env" {
  type        = string
  default     = "dev"
  description = "The environment name (e.g., dev, staging, prod)."
}

variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "The AWS region to deploy resources in."
}

variable "vpc_name" {
  type        = string
  default     = "lab-terra-vpc"
  description = "The name of the VPC to create."
}
variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/21"
  description = "The CIDR block for the VPC."
}
variable "vpc_cidr_blocks" {
  type = map(string)
  default = {
    "public_a"  = "10.0.1.0/27"
    "public_b"  = "10.0.2.0/27"
    "private_a" = "10.0.3.0/27"
    "private_b" = "10.0.4.0/27"
  }
  description = "Map of subnet names to their CIDR blocks."
}

variable "allowed_ports" {
  type        = list(string)
  default     = ["22", "80", "443"]
  description = "List of allowed ports for public security group."
}

variable "allowed_ports_private" {
  type        = list(string)
  default     = ["22", "3306"]
  description = "List of allowed ports for private security group."

}

variable "admin_cidr" {
  type        = string
  default     = "192.168.1.10/32"
  description = "CIDR block for admin access. Leave empty to allow all."
}
