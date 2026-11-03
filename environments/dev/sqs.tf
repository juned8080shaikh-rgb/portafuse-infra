resource "aws_sqs_queue" "notifications_dlq" {
  name = "${local.name}-notifications-dlq"

  message_retention_seconds = 1209600
  sqs_managed_sse_enabled   = true

  tags = {
    Name = "${local.name}-notifications-dlq"
  }
}

resource "aws_sqs_queue" "notifications" {
  name = "${local.name}-notifications"

  visibility_timeout_seconds = 120
  message_retention_seconds  = 345600
  receive_wait_time_seconds  = 20
  sqs_managed_sse_enabled    = true

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.notifications_dlq.arn
    maxReceiveCount     = 5
  })

  tags = {
    Name = "${local.name}-notifications"
  }
}

resource "aws_sqs_queue_redrive_allow_policy" "notifications_dlq" {
  queue_url = aws_sqs_queue.notifications_dlq.url

  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"

    sourceQueueArns = [
      aws_sqs_queue.notifications.arn
    ]
  })
}

resource "aws_sqs_queue_policy" "require_https" {
  for_each = {
    notifications = {
      url = aws_sqs_queue.notifications.url
      arn = aws_sqs_queue.notifications.arn
    }

    notifications_dlq = {
      url = aws_sqs_queue.notifications_dlq.url
      arn = aws_sqs_queue.notifications_dlq.arn
    }
  }

  queue_url = each.value.url

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "sqs:*"
        Resource  = each.value.arn

        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}