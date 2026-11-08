resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

locals {
  github_ecr_oidc_subjects = {
    frontend = "repo:juned8080shaikh-rgb@318397925/portafuse-frontend@1443208652:ref:refs/heads/main"
    backend  = "repo:juned8080shaikh-rgb@318397925/portafuse-backend@1443209382:ref:refs/heads/main"
  }
}

resource "aws_iam_role" "github_ecr_push" {
  for_each = aws_ecr_repository.application

  name = "${local.name}-github-${each.key}-ecr-push"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Federated = aws_iam_openid_connect_provider.github.arn
      }

      Action = "sts:AssumeRoleWithWebIdentity"

      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = local.github_ecr_oidc_subjects[each.key]
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "github_ecr_push" {
  for_each = aws_iam_role.github_ecr_push

  name = "push-application-image"
  role = each.value.name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect   = "Allow"
        Action   = "ecr:GetAuthorizationToken"
        Resource = "*"
      },
      {
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:BatchGetImage",
          "ecr:CompleteLayerUpload",
          "ecr:GetDownloadUrlForLayer",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart"
        ]

        Resource = aws_ecr_repository.application[each.key].arn
      }
    ]
  })
}