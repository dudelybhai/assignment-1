module "vpc" {
  source = "../../modules/vpc"

  environment          = var.environment
  vpc_cidr             = "10.0.0.0/16"
  availability_zones   = ["${var.region}a", "${var.region}b"]
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.20.0/24"]
}

module "security" {
  source = "../../modules/security"

  vpc_id      = module.vpc.vpc_id
  environment = var.environment
}

module "iam" {
  source = "../../modules/iam"

  environment = var.environment
  region      = var.region
}

module "observability" {
  source = "../../modules/observability"

  environment = var.environment
}

module "platform" {
  source = "../../modules/platform"

  environment        = var.environment
  region             = var.region
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids
  alb_sg_id          = module.security.alb_sg_id
  ecs_tasks_sg_id    = module.security.ecs_tasks_sg_id
  execution_role_arn = module.iam.ecs_task_execution_role_arn
  task_role_arn      = module.iam.ecs_task_role_arn
  log_group_name     = module.observability.log_group_name
}
