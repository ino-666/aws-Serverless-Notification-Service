variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "queue_name" {
  type        = string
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

variable "common_tags" {
  type = map(string)
}