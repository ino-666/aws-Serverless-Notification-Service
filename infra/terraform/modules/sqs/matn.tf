resource "aws_sqs_queue" "main" {
  name = "${var.project_name}-${var.environment}-${var.queue_name}"

  visibility_timeout_seconds = var.visibility_timeout_seconds

  # DLQ設定（有効な場合のみ）
  redrive_policy = var.enable_dlq ? jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[0].arn
    maxReceiveCount     = var.max_receive_count
  }) : null

  tags = var.common_tags
}

resource "aws_sqs_queue" "dlq" {
  count = var.enable_dlq ? 1 : 0

  name = "${var.project_name}-${var.environment}-${var.queue_name}-dlq"

  tags = var.common_tags
}