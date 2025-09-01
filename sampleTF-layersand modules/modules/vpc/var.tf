variable "name" {
  description = "Environment name prefix"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "subnet_public_a_cidr" {
  description = "CIDR block for public subnet A"
  type        = string
}

variable "subnet_public_b_cidr" {
  description = "CIDR block for public subnet B"
  type        = string
}

variable "az_a" {
  description = "Availability zone for public subnet A"
  type        = string
}

variable "az_b" {
  description = "Availability zone for public subnet B"
  type        = string
}
