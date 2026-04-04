#variables.tf
variable "project_name" {
  type = string
}

variable "function_name" {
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

variable "environment_variables" {
  type    = map(string)
  default = {}
}

variable "common_tags" {
  type = map(string)
}
