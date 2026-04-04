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
  sns_topic_arn = module.sns.topic_arn

  common_tags = local.common_tags
}

module "lambda_auth" {
  source = "../../modules/lambda"

  function_name = "notification-auth"

  project_name = var.project_name
  environment  = var.environment

  iam_role_arn = module.iam.auth_role_arn
  filename     = "../../../../app/notification/auth/bootstrap.zip"

  environment_variables = {
    SQS_QUEUE_URL = module.sqs_main.queue_url
  }

  common_tags = local.common_tags
}

module "lambda_sns" {
  source = "../../modules/lambda"

  function_name = "notification-sns"

  project_name = var.project_name
  environment  = var.environment

  iam_role_arn = module.iam.sns_role_arn
  filename     = "../../../../app/notification/sns/bootstrap.zip"

  environment_variables = {
    SNS_TOPIC_ARN = module.sns.topic_arn
  }

  common_tags = local.common_tags
}

resource "aws_lambda_event_source_mapping" "sqs_to_sns" {
  event_source_arn = module.sqs_main.queue_arn
  function_name    = module.lambda_sns.function_name

  batch_size = 1
}

module "apigateway" {
  source = "../../modules/apigateway"

  project_name = var.project_name
  environment  = var.environment

  lambda_invoke_arn    = module.lambda_auth.invoke_arn
  lambda_function_name = module.lambda_auth.function_name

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

module "sns" {
  source = "../../modules/sns"

  project_name = var.project_name
  environment  = var.environment

  common_tags = local.common_tags
}