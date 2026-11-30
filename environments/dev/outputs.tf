output "vpc_id" {
  value = aws_vpc.main.id
}

output "availability_zones" {
  value = local.azs
}

output "public_subnet_ids" {
  value = [
    aws_subnet.main["public_a"].id,
    aws_subnet.main["public_b"].id
  ]
}

output "application_subnet_ids" {
  value = [
    aws_subnet.main["app_a"].id,
    aws_subnet.main["app_b"].id
  ]
}

output "database_subnet_ids" {
  value = [
    aws_subnet.main["database_a"].id,
    aws_subnet.main["database_b"].id
  ]
}

output "nat_public_ip" {
  value = aws_eip.nat.public_ip
}

output "database_client_security_group_id" {
  value = aws_security_group.database_client.id
}

output "database_security_group_id" {
  value = aws_security_group.database.id
}

output "database_subnet_group_name" {
  value = aws_db_subnet_group.main.name
}

output "database_identifier" {
  value = aws_db_instance.postgres.identifier
}

output "database_address" {
  value = aws_db_instance.postgres.address
}

output "database_port" {
  value = aws_db_instance.postgres.port
}

output "database_name" {
  value = aws_db_instance.postgres.db_name
}

output "database_master_secret_arn" {
  value = aws_db_instance.postgres.master_user_secret[0].secret_arn
}

output "database_admin_instance_id" {
  value = aws_instance.database_admin.id
}

output "migration_bucket_name" {
  value = aws_s3_bucket.migration.id
}

output "application_database_secret_arn" {
  value = aws_secretsmanager_secret.app_database.arn
}

output "cache_client_security_group_id" {
  value = aws_security_group.cache_client.id
}

output "cache_security_group_id" {
  value = aws_security_group.cache.id
}

output "cache_subnet_group_name" {
  value = aws_elasticache_subnet_group.main.name
}

output "cache_identifier" {
  value = aws_elasticache_replication_group.main.replication_group_id
}

output "cache_address" {
  value = aws_elasticache_replication_group.main.primary_endpoint_address
}

output "cache_port" {
  value = aws_elasticache_replication_group.main.port
}

output "cache_secret_arn" {
  value = aws_secretsmanager_secret.cache.arn
}

output "product_images_bucket_name" {
  value = aws_s3_bucket.product_images.id
}

output "product_images_distribution_id" {
  value = var.enable_product_images_cdn ? (
    aws_cloudfront_distribution.product_images[0].id
  ) : null
}

output "product_images_cdn_domain" {
  value = var.enable_product_images_cdn ? (
    aws_cloudfront_distribution.product_images[0].domain_name
  ) : null
}

output "product_images_base_url" {
  value = var.enable_product_images_cdn ? (
    "https://${aws_cloudfront_distribution.product_images[0].domain_name}"
  ) : null
}

output "notification_queue_url" {
  value = aws_sqs_queue.notifications.url
}

output "notification_queue_arn" {
  value = aws_sqs_queue.notifications.arn
}

output "notification_dlq_url" {
  value = aws_sqs_queue.notifications_dlq.url
}

output "notification_dlq_arn" {
  value = aws_sqs_queue.notifications_dlq.arn
}

output "ses_sender_email" {
  value = aws_sesv2_email_identity.sender.email_identity
}

output "ses_sender_identity_arn" {
  value = aws_sesv2_email_identity.sender.arn
}

output "ecr_repository_urls" {
  value = {
    for component, repository in aws_ecr_repository.application :
    component => repository.repository_url
  }
}

output "ecr_repository_arns" {
  value = {
    for component, repository in aws_ecr_repository.application :
    component => repository.arn
  }
}

output "github_ecr_push_role_arns" {
  value = {
    for component, role in aws_iam_role.github_ecr_push :
    component => role.arn
  }
}

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.main.name
}

output "eks_cluster_endpoint" {
  description = "EKS API server endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "app_runtime_secret_arn" {
  description = "Secrets Manager ARN for application runtime environment variables"
  value       = aws_secretsmanager_secret.app_runtime.arn
}