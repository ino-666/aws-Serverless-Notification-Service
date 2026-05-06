module "notification_service" {
  source = "../../modules/service/notification-pipeline"

  aws_region          = "ap-northeast-1"
  project_name        = "my-notification-app"
  environment         = "dev"
  slack_webhook_url   = var.slack_webhook_url
  discord_webhook_url = var.discord_webhook_url
}

output "endpoint_url" {
  value = module.notification_service.api_url
}