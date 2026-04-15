resource "aws_sns_topic" "this" {
  name = "${var.project_name}-${var.environment}-topic"

  tags = var.common_tags
}

resource "aws_sns_topic_subscription" "slack" {
  topic_arn = aws_sns_topic.this.arn
  protocol  = "sqs"
  endpoint  = var.slack_queue_arn

  raw_message_delivery = true
}

resource "aws_sns_topic_subscription" "discord" {
  topic_arn = aws_sns_topic.this.arn
  protocol  = "sqs"
  endpoint  = var.discord_queue_arn

  raw_message_delivery = true
}