#variables.tf
variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "sqs_queue_arn" {
  type = string
}

variable "sns_topic_arn" {
  type = string
}

variable "slack_queue_arn" {
  type = string
}

variable "discord_queue_arn" {
  type = string
}

variable "common_tags" {
  type = map(string)
}