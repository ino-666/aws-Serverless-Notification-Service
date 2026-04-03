resource "aws_lambda_function" "this" {
  function_name = "${var.project_name}-${var.environment}-api"

  role = var.iam_role_arn

  runtime = "provided.al2"
  handler = "bootstrap"

  filename         = var.filename
  source_code_hash = filebase64sha256(var.filename)

  tags = var.common_tags
}