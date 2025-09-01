variable "target_group_name" {
  description = "Name of the target group"
  type        = string
}

variable "target_port" {
  description = "Port on which targets receive traffic"
  type        = number
}

variable "vpc_id" {
  description = "VPC ID where the target group resides"
  type        = string
}

variable "listener_arn" {
  description = "ARN of the load balancer listener"
  type        = string
}

variable "priority" {
  description = "Rule priority for the listener"
  type        = number
}

variable "path_pattern" {
  description = "Path pattern to match for this rule (e.g. /users/*)"
  type        = string
}

variable "host_header" {
  description = "The domain name (host header) to match"
  type        = string
}


