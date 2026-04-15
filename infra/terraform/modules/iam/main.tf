resource "aws_iam_role" "auth" {
  name = "${var.project_name}-${var.environment}-auth-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = var.common_tags
}

resource "aws_iam_policy" "auth" {
  name = "${var.project_name}-${var.environment}-auth-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["sqs:SendMessage"]
        Effect   = "Allow"
        Resource = var.sqs_queue_arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "auth" {
  role       = aws_iam_role.auth.name
  policy_arn = aws_iam_policy.auth.arn
}

resource "aws_iam_role_policy_attachment" "auth_basic" {
  role       = aws_iam_role.auth.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role" "sns" {
  name = "${var.project_name}-${var.environment}-sns-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = var.common_tags
}

resource "aws_iam_policy" "sns" {
  name = "${var.project_name}-${var.environment}-sns-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes",
          "sqs:GetQueueUrl"
        ]
        Effect   = "Allow"
        Resource = var.sqs_queue_arn
      },
      {
        Action   = ["sns:Publish"]
        Effect   = "Allow"
        Resource = var.sns_topic_arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "sns" {
  role       = aws_iam_role.sns.name
  policy_arn = aws_iam_policy.sns.arn
}

resource "aws_iam_role_policy_attachment" "sns_basic" {
  role       = aws_iam_role.sns.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "slack" {
  name = "${var.project_name}-${var.environment}-slack-role"

  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

resource "aws_iam_policy" "slack" {
  name = "${var.project_name}-${var.environment}-slack-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]
        Effect   = "Allow"
        Resource = var.slack_queue_arn
      }
    ]
  })
}
resource "aws_iam_role_policy_attachment" "slack" {
  role       = aws_iam_role.slack.name
  policy_arn = aws_iam_policy.slack.arn
}

resource "aws_iam_role_policy_attachment" "slack_basic" {
  role       = aws_iam_role.slack.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role" "discord" {
  name = "${var.project_name}-${var.environment}-discord-role"

  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

resource "aws_iam_policy" "discord" {
  name = "${var.project_name}-${var.environment}-discord-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes",
          "sqs:GetQueueUrl"
        ]
        Effect   = "Allow"
        Resource = var.discord_queue_arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "discord" {
  role       = aws_iam_role.discord.name
  policy_arn = aws_iam_policy.discord.arn
}

resource "aws_iam_role_policy_attachment" "discord_basic" {
  role       = aws_iam_role.discord.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}