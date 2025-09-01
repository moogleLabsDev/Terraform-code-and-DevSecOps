variable "cluster_name" {}
variable "task_family" {}
variable "execution_role_arn" {}
variable "image" {}
variable "container_port" {}
variable "service_name" {}
variable "subnets" {
  type = list(string)
}
variable "security_group_id" {}
variable "target_group_arn" {}
variable "listener_arn" {}
variable "environment" {
  type = list(object({
    name  = string
    value = string
  }))
}
variable "region" {
  default = "us-east-1"
}
variable "cpu" {
  description = "CPU units for the ECS task"
  type        = number
}

variable "memory" {
  description = "Memory (in MiB) for the ECS task"
  type        = number
}

variable "log_group_name" {
  type = string
}


variable "container_name" {
  description = "Name of the container in the task definition"
  type        = string
}
