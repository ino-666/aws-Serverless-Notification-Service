resource "aws_sns_topic" "this" {
  name = "${var.project_name}-${var.environment}-topic"

  tags = var.common_tags
}