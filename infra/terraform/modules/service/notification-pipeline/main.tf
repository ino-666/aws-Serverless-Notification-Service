locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}

module "iam" {
  source = "../../resource/iam"

  project_name = var.project_name
  environment  = var.environment

  sqs_queue_arn = module.sqs_auth.queue_arn
  sns_topic_arn = module.sns.topic_arn
  slack_queue_arn = module.sqs_slack.queue_arn
  discord_queue_arn = module.sqs_discord.queue_arn

  common_tags = local.common_tags
}

module "lambda_auth" {
  source = "../../resource/lambda"

  function_name = "notification-auth"

  project_name = var.project_name
  environment  = var.environment

  iam_role_arn = module.iam.auth_role_arn
  filename     = "../../../../app/notification/auth/bootstrap.zip"

  environment_variables = {
    SQS_AUTH_QUEUE_URL = module.sqs_auth.queue_url
  }

  common_tags = local.common_tags
}

module "lambda_sns" {
  source = "../../resource/lambda"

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
  event_source_arn = module.sqs_auth.queue_arn
  function_name    = module.lambda_sns.function_name

  batch_size = 1
}

module "lambda_slack" {
  source = "../../resource/lambda"

  function_name = "notification-slack"

  project_name = var.project_name
  environment  = var.environment

  iam_role_arn = module.iam.slack_role_arn
  filename     = "../../../../app/notification/slack/bootstrap.zip"

  environment_variables = {
    SLACK_WEBHOOK_URL = var.slack_webhook_url
  }

  common_tags = local.common_tags
}

resource "aws_lambda_event_source_mapping" "slack" {
  event_source_arn = module.sqs_slack.queue_arn
  function_name    = module.lambda_slack.function_name
  batch_size       = 1
}

module "lambda_discord" {
  source = "../../resource/lambda"

  function_name = "notification-discord"

  project_name = var.project_name
  environment  = var.environment

  iam_role_arn = module.iam.discord_role_arn
  filename     = "../../../../app/notification/discord/bootstrap.zip"

  environment_variables = {
    DISCORD_WEBHOOK_URL = var.discord_webhook_url
  }

  common_tags = local.common_tags
}

resource "aws_lambda_event_source_mapping" "discord" {
  event_source_arn = module.sqs_discord.queue_arn
  function_name    = module.lambda_discord.function_name
  batch_size       = 1
}

module "apigateway" {
  source = "../../resource/apigateway"

  project_name = var.project_name
  environment  = var.environment

  lambda_invoke_arn    = module.lambda_auth.invoke_arn
  lambda_function_name = module.lambda_auth.function_name

  common_tags = local.common_tags
}

module "sqs_auth" {
  source = "../../resource/sqs"

  project_name = var.project_name
  environment  = var.environment

  queue_name = "notifications-sqs"

  visibility_timeout_seconds = 30

  enable_dlq        = true
  max_receive_count = 3

  common_tags = local.common_tags
}

module "sqs_slack" {
  source = "../../resource/sqs"

  project_name = var.project_name
  environment  = var.environment

  queue_name = "slack"
  allow_sns_rewrite = true

  visibility_timeout_seconds = 30

  enable_dlq        = true
  max_receive_count = 3

  common_tags = local.common_tags
}

module "sqs_discord" {
  source = "../../resource/sqs"

  project_name = var.project_name
  environment  = var.environment

  queue_name = "discord"
  allow_sns_rewrite = true

  visibility_timeout_seconds = 30

  enable_dlq        = true
  max_receive_count = 3

  common_tags = local.common_tags
}

module "sns" {
  source = "../../resource/sns"

  project_name = var.project_name
  environment  = var.environment

  slack_queue_arn   = module.sqs_slack.queue_arn
  discord_queue_arn = module.sqs_discord.queue_arn

  common_tags = local.common_tags
}