output "auth_role_arn" {
  value = aws_iam_role.auth.arn
}

output "sns_role_arn" {
  value = aws_iam_role.sns.arn
}

output "slack_role_arn" {
  value = aws_iam_role.slack.arn
}

output "discord_role_arn" {
  value = aws_iam_role.discord.arn
}