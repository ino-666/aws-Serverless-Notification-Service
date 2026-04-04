locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}

module "iam" {
  source = "../../modules/iam"

  project_name = var.project_name
  environment  = var.environment

  sqs_queue_arn = module.sqs_main.queue_arn

  common_tags = local.common_tags
}

module "lambda_api" {
  source = "../../modules/lambda"

  project_name = var.project_name
  environment  = var.environment

  iam_role_arn = module.iam.lambda_role_arn
  filename     = "../../../../app/notification/bootstrap.zip"

  sqs_queue_url = module.sqs_main.queue_url

  common_tags = local.common_tags
}

module "apigateway" {
  source = "../../modules/apigateway"

  project_name = var.project_name
  environment  = var.environment

  lambda_invoke_arn    = module.lambda_api.invoke_arn
  lambda_function_name = module.lambda_api.function_name

  common_tags = local.common_tags
}

module "sqs_main" {
  source = "../../modules/sqs"

  project_name = var.project_name
  environment  = var.environment

  queue_name = "notifications-sqs"

  visibility_timeout_seconds = var.visibility_timeout_seconds

  enable_dlq        = var.enable_dlq
  max_receive_count = var.max_receive_count

  common_tags = local.common_tags
}