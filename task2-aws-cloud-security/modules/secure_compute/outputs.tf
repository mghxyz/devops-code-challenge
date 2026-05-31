output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.main.id
}

output "instance_private_ip" {
  description = "Private IP of the instance"
  value       = aws_instance.main.private_ip
}

output "instance_role_arn" {
  description = "ARN of the instance IAM role"
  value       = aws_iam_role.instance.arn
}

output "security_group_id" {
  description = "ID of the instance security group"
  value       = aws_security_group.instance.id
}

output "secret_arn" {
  description = "ARN of the Secrets Manager secret the instance can read"
  value       = aws_secretsmanager_secret.app.arn
}

output "kms_key_arn" {
  description = "ARN of the KMS key protecting EBS and the secret"
  value       = aws_kms_key.data.arn
}
