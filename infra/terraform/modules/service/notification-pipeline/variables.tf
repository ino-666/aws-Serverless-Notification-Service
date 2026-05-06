#variables.tf
variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "slack_webhook_url" {
  type = string
}

variable "discord_webhook_url" {
  type = string
}