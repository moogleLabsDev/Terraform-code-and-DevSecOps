output "execution_role_arn" {
  value = aws_iam_role.ecs_task_execution_role.arn
}



output "role_arn" {
  value = aws_iam_role.ecs_task_execution_role.arn
}

output "role_name" {
  value = aws_iam_role.ecs_task_execution_role.name
}


output "codebuild_role_arn" {
  value = aws_iam_role.codebuild_role.arn
}

output "codepipeline_role_arn" {
  value = aws_iam_role.codepipeline_role.arn
}