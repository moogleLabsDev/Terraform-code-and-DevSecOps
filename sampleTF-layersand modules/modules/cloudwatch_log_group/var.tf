variable "log_group_name" {
  type        = string
  description = "Name of the CloudWatch log group (prefix)"
}

variable "env" {
  type        = string
  description = "Environment name (e.g., dev, prod)"
}

variable "retention_in_days" {
  type    = number
  default = 30
}
