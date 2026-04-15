#variables.tf
variable "project_name" {
  default = "serverless-notification-service"
}

variable "environment" {
  default = "dev"
}

variable "aws_region" {
  description = "AWSリージョン"
  default     = "ap-northeast-1"
}

variable "slack_webhook_url" {
  type = string
}

variable "discord_webhook_url" {
  type = string
}