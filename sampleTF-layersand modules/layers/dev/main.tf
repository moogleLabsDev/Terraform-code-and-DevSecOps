module "vpc" {
  source               = "../../modules/vpc"
  name                 = "dev-qa"
  vpc_cidr             = "10.0.0.0/16"
  subnet_public_a_cidr = "10.0.1.0/24"
  subnet_public_b_cidr = "10.0.2.0/24"
  az_a                 = "us-east-1a"
  az_b                 = "us-east-1b"
}

provider "aws" {
  region = "us-east-1"
}

module "security_groups" {
  source       = "../../modules/security_group"
  vpc_id       = module.vpc.vpc_id
  alb_sg_name  = "Tevio-dev-lb-sg"
  ecs_sg_name  = "Tevio-dev-sg-ecs"
  ecs_ports    = [3000, 8000, 4002, 4003]
}


#cluster
resource "aws_ecs_cluster" "dev_cluster" {
  name = var.cluster_name
}

variable "cluster_name" {
  description = "ECS cluster name"
  default     = "dev-cluster"
}

module "alb" {
  source             = "../../modules/alb"
  name               = "dev-alb"
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.public_subnets
  security_group_id  = module.security_groups.alb_sg_id
  target_group_name  = "dev-tg-admin"
  target_port        = 80
  certificate_arn    = "arn:aws:acm:us-east-1:xxxxxxxxxxxx:certificate/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
}

module "analytics_routing" {
  source            = "../../modules/alb_listener_rule"
  vpc_id            = module.vpc.vpc_id
  target_group_name = "dev-analytics-tg"
  target_port       = 8000
  listener_arn      = module.alb.listener_arn
  priority          = 1
  path_pattern      = "/admin/*"
  host_header       = "analytics.vinevibe.com" # <- domain-based routing
}




module "ecs" {
  source             = "../../modules/ecs"
  cluster_name       = aws_ecs_cluster.dev_cluster.name
  task_family        = "dev-admin-task"
  execution_role_arn = module.iam.execution_role_arn
  image              = "xxxxxxxxxxxxxx.dkr.ecr.us-east-1.amazonaws.com/layersmodules:latest"
  container_port     = 3000
  container_name     = "dev-admin-container"
  service_name       = "dev-admin-services"
  subnets            = module.vpc.public_subnets
  security_group_id  = module.security_groups.ecs_sg_id
  target_group_arn   = module.alb.target_group_arn
  listener_arn       = module.alb.listener_arn
  log_group_name     = module.cloudwatch_logs.log_group_name

  cpu    = 256
  memory = 512
  region = "us-east-1"

  environment = [
    for pair in split("\n", file("${path.module}/../env/dev.env")) : {
      name  = split("=", pair)[0]
      value = join("=", slice(split("=", pair), 1, length(split("=", pair))))
    }
    if length(split("=", pair)) > 1
  ]
}



module "iam" {
  source    = "../../modules/iam" 
  role_name                  = "ecsTaskExecutionRole-dev"
  name_prefix                = "layers-modules-dev"
  artifacts_bucket_arn       = module.artifacts.bucket_arn
  region                     = "us-east-1"
  account_id                 = "107368385520"

}

module "artifacts" {
  source      = "../../modules/s3_artifact_bucket"
  bucket_name = "artifacts-layers-modules-dev-209888"
  tags = {
    Environment = "dev"
    Project     = "layers-and-modules"
  }
}


module "dockerhub_secret" {
  source              = "../../modules/secrets_manager"
  secret_name         = "dockerhub-credentials"
  dockerhub_username  = "xxxxxxx"
  dockerhub_password  = "xxxxxxx"
}


module "cloudwatch_logs" {
  source           = "../../modules/cloudwatch_log_group"
  log_group_name   = "auth-log-group"
  env              = "dev"
  retention_in_days = 30
}








module "codebuild" {
  source               = "../../modules/codebuild"
  project_name         = "layers-modules-ecs-codebuild-dev"
  codebuild_image      = "aws/codebuild/standard:6.0"
  buildspec_file       = file("${path.module}/buildspec_auth.yml")
  codebuild_role_arn   = module.iam.codebuild_role_arn
  github_url           = "https://github.com/sample/lmcicd.git"
  dockerhub_username   = "dockerhub-credentials:username"
  dockerhub_password   = "dockerhub-credentials:password"
  env                  = "dev"
}



module "codepipeline" {
  source                  = "../../modules/codepipeline"
  pipeline_name           = "layers-modules-ecs-codepipleine-dev-auth"
  codepipeline_role_arn   = module.iam.codepipeline_role_arn
  artifacts_bucket_name   = "artifacts-layers-modules-dev-209888"
  repo_owner              = "arjit547"
  repo_name               = "lmcicd"
  branch                  = "main"
  connection_arn          = "arn:aws:codeconnections:us-east-1:xxxxxxxxxxx:connection/xxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
  codebuild_project_name  = module.codebuild.project_name
  ecs_cluster             = "dev-cluster"
  ecs_service             = "dev-admin-services"
  imagedefinitions_file   = "imagedefinitions_auth.json"
}




###2ndservices

module "ecs_analytics" {
  source             = "../../modules/ecs"
  cluster_name       = aws_ecs_cluster.dev_cluster.name
  task_family        = "dev-analytics-task"
  execution_role_arn = module.iam.execution_role_arn
  image              = "xxxxxxxxxxx.dkr.ecr.us-east-1.amazonaws.com/djangolm:latest"
  container_port     = 8000
  container_name     = "dev-analytics-container"
  service_name       = "dev-analytics-services"
  subnets            = module.vpc.public_subnets
  security_group_id  = module.security_groups.ecs_sg_id
  target_group_arn   = module.analytics_routing.target_group_arn
  listener_arn       = module.alb.listener_arn
  log_group_name     = aws_cloudwatch_log_group.second_service.name

  cpu    = 256
  memory = 512
  region = "us-east-1"

  environment = [
    for pair in split("\n", file("${path.module}/../env/dev-analytics.env")) : {
      name  = split("=", pair)[0]
      value = join("=", slice(split("=", pair), 1, length(split("=", pair))))
    }
    if length(split("=", pair)) > 1
  ]
}



resource "aws_cloudwatch_log_group" "second_service" {
  name              = "/ecs/dev-second-service"
  retention_in_days = 7
}


