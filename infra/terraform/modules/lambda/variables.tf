#variables.tf
variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "iam_role_arn" {
  type = string
}

variable "filename" {
  type = string
}

variable "sqs_queue_url" {
  type = string
}

variable "common_tags" {
  type = map(string)
}