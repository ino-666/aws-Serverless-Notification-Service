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

variable "visibility_timeout_seconds" {
  type        = number
  default     = 30
}

variable "enable_dlq" {
  type        = bool
  default     = false
}

variable "max_receive_count" {
  type        = number
  default     = 3
}