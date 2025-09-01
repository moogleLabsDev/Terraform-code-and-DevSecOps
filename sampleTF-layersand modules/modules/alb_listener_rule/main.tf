# modules/alb_listener_rule/main.tf

resource "aws_lb_target_group" "this" {
  name        = var.target_group_name
  port        = var.target_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 3
    protocol            = "HTTP"
    matcher             = "200-499"
    path                = "/"
    interval            = 30
  }
}

resource "aws_lb_listener_rule" "this" {
  listener_arn = var.listener_arn
  priority     = var.priority

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }

  condition {
    path_pattern {
      values = [var.path_pattern]
    }
  }
}




# resource "aws_lb_listener_rule" "this" {
#   listener_arn = var.listener_arn
#   priority     = var.priority

#   action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.this.arn
#   }

#   condition {
#     host_header {
#       values = [var.host_header] # e.g., "admin.vinevibe.com"
#     }
#   }
# }
