resource "aws_lambda_function" "this" {
  function_name = var.function_name

  role = var.iam_role_arn

  runtime = "provided.al2"
  handler = "bootstrap"

  filename         = var.filename
  source_code_hash = filebase64sha256(var.filename)

  tags = var.common_tags

  # 👇 汎用化ポイント
  dynamic "environment" {
    for_each = length(var.environment_variables) > 0 ? [1] : []
    content {
      variables = var.environment_variables
    }
  }
}