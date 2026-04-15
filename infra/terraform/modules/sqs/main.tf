resource "aws_sqs_queue" "main" {
  name = "${var.project_name}-${var.environment}-${var.queue_name}"

  visibility_timeout_seconds = var.visibility_timeout_seconds

  # DLQ設定（有効な場合のみ）
  redrive_policy = var.enable_dlq ? jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[0].arn
    maxReceiveCount     = var.max_receive_count
  }) : null

# 明示的にDLQが「完成」してから動くように依存関係を追加
  depends_on = [aws_sqs_queue.dlq]

  tags = var.common_tags
}

resource "aws_sqs_queue" "dlq" {
  count = var.enable_dlq ? 1 : 0

  name = "${var.project_name}-${var.environment}-${var.queue_name}-dlq"

  tags = var.common_tags
}

resource "aws_sqs_queue_policy" "this" {
  count = var.allow_sns_rewrite ? 1 : 0

  queue_url = aws_sqs_queue.main.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowSNSSendMessage"
        Effect = "Allow"
        Principal = {
          Service = "sns.amazonaws.com"
        }
        Action   = "sqs:SendMessage"
        Resource = aws_sqs_queue.main.arn
      }
    ]
  })
}