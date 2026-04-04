output "lambda_role_arn" {
  value = aws_iam_role.lambda.arn
}

output "sqs_role_arn" {
  value = aws_iam_policy.sqs_send.arn
}