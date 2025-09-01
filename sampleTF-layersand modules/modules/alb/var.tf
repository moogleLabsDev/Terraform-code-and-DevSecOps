variable "name" {}
variable "vpc_id" {}
variable "subnet_ids" {
  type = list(string)
}
variable "security_group_id" {}
variable "target_group_name" {}
variable "target_port" {
  type = number
}


variable "listener_rules" {
  type = list(object({
    path             = string
    priority         = number
    target_group_name = string
    target_port      = number
  }))
  default = []
}



variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS"
  type        = string
}
