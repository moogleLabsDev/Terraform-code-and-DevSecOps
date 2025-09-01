variable "vpc_id" {
  type = string
}

variable "alb_sg_name" {
  type = string
}

variable "ecs_sg_name" {
  type = string
}

variable "ecs_ports" {
  type = list(number)
}