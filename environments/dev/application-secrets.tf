resource "aws_secretsmanager_secret" "app_database" {
  name                    = "portafuse/dev/database/app"
  description             = "Portafuse application PostgreSQL credentials"
  recovery_window_in_days = 30
}