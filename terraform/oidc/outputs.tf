output "role_arn" {
  description = "ARN à mettre dans la variable GitHub AWS_ROLE_ARN (ce n'est pas un secret)"
  value       = aws_iam_role.ci.arn
}
