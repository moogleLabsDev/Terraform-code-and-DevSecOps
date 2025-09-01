data "template_file" "buildspec" {
  template = var.buildspec_file
}


resource "aws_codebuild_project" "this" {
  name          = var.project_name
  service_role  = var.codebuild_role_arn
  build_timeout = 60

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = var.codebuild_image
    image_pull_credentials_type = "CODEBUILD"
    privileged_mode             = true
    type                        = "LINUX_CONTAINER"

    environment_variable {
      name  = "DOCKERHUB_USERNAME"
      value = var.dockerhub_username
      type  = "SECRETS_MANAGER"
    }

    environment_variable {
      name  = "DOCKERHUB_PASSWORD"
      value = var.dockerhub_password
      type  = "SECRETS_MANAGER"
    }
  }

  logs_config {
    cloudwatch_logs {
      status = "ENABLED"
    }

    s3_logs {
      status              = "DISABLED"
      encryption_disabled = false
    }
  }

  source {
    type            = "GITHUB"
    location        = var.github_url
    buildspec       = data.template_file.buildspec.rendered
    git_clone_depth = 1
  }

  tags = {
    Environment = var.env
  }
}
