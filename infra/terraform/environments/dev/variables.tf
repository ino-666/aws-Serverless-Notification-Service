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
