output "auth_role_arn" {
  value = aws_iam_role.auth.arn
}

output "sns_role_arn" {
  value = aws_iam_role.sns.arn
}