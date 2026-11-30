locals {
  pod_identity_trust_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "pods.eks.amazonaws.com"
      }
      Action = [
        "sts:AssumeRole",
        "sts:TagSession"
      ]
    }]
  })
}

# 1. AWS Load Balancer Controller Pod Identity
resource "aws_iam_role" "alb_controller" {
  name               = "${local.name}-alb-controller"
  assume_role_policy = local.pod_identity_trust_policy
}

resource "aws_iam_policy" "alb_controller" {
  name   = "${local.name}-alb-controller"
  policy = file("${path.module}/policies/aws-load-balancer-controller.json")
}

resource "aws_iam_role_policy_attachment" "alb_controller" {
  role       = aws_iam_role.alb_controller.name
  policy_arn = aws_iam_policy.alb_controller.arn
}

resource "aws_eks_pod_identity_association" "alb_controller" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "kube-system"
  service_account = "aws-load-balancer-controller"
  role_arn        = aws_iam_role.alb_controller.arn
}

# 2. App Runtime Secret (holds DATABASE_URL, REDIS_URL, JWT_SECRET, JWT_EXPIRES_IN)
resource "aws_secretsmanager_secret" "app_runtime" {
  name                    = "portafuse/dev/app/runtime"
  description             = "Runtime environment secrets for Portafuse backend API and worker"
  recovery_window_in_days = 30
}

# 3. External Secrets Operator Pod Identity
resource "aws_iam_role" "external_secrets" {
  name               = "${local.name}-external-secrets"
  assume_role_policy = local.pod_identity_trust_policy
}

resource "aws_iam_role_policy" "external_secrets" {
  name = "read-portafuse-secrets"
  role = aws_iam_role.external_secrets.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ]
      Resource = [
        aws_secretsmanager_secret.app_database.arn,
        aws_secretsmanager_secret.cache.arn,
        aws_secretsmanager_secret.app_runtime.arn
      ]
    }]
  })
}

resource "aws_eks_pod_identity_association" "external_secrets" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "external-secrets"
  service_account = "external-secrets"
  role_arn        = aws_iam_role.external_secrets.arn
}

resource "aws_eks_pod_identity_association" "external_secrets_app" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "portafuse-dev"
  service_account = "portafuse-eso-reader"
  role_arn        = aws_iam_role.external_secrets.arn
}

# 4. Backend API & Worker Pod Identity (S3 + SQS + SES)
resource "aws_iam_role" "backend_pod" {
  name               = "${local.name}-backend-pod"
  assume_role_policy = local.pod_identity_trust_policy
}

resource "aws_iam_role_policy" "backend_pod" {
  name = "portafuse-backend-aws-access"
  role = aws_iam_role.backend_pod.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject"
        ]
        Resource = "${aws_s3_bucket.product_images.arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "sqs:SendMessage",
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = aws_sqs_queue.notifications.arn
      },
      {
        Effect = "Allow"
        Action = [
          "ses:SendEmail",
          "ses:SendRawEmail"
        ]
        Resource = aws_sesv2_email_identity.sender.arn
      }
    ]
  })
}

resource "aws_eks_pod_identity_association" "backend_pod" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "portafuse-dev"
  service_account = "portafuse-backend"
  role_arn        = aws_iam_role.backend_pod.arn
}