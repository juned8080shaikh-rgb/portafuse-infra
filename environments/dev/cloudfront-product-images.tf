data "aws_cloudfront_cache_policy" "product_images" {
  name = "Managed-CachingOptimized"
}

resource "aws_cloudfront_origin_access_control" "product_images" {
  name                              = "${local.name}-product-images"
  description                       = "CloudFront access to private product images"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "product_images" {
  count           = var.enable_product_images_cdn ? 1 : 0
  enabled         = true
  is_ipv6_enabled = true
  comment         = "Portafuse product image delivery"
  price_class     = "PriceClass_200"

  origin {
    domain_name = aws_s3_bucket.product_images.bucket_regional_domain_name
    origin_id   = "portafuse-product-images"

    origin_access_control_id = (
      aws_cloudfront_origin_access_control.product_images.id
    )

    s3_origin_config {
      origin_access_identity = ""
    }
  }

  default_cache_behavior {
    target_origin_id       = "portafuse-product-images"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD"]
    cached_methods  = ["GET", "HEAD"]

    compress        = true
    cache_policy_id = data.aws_cloudfront_cache_policy.product_images.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Name = "${local.name}-product-images"
  }
}

resource "aws_s3_bucket_policy" "product_images" {
  bucket = aws_s3_bucket.product_images.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = concat(
      [
        {
          Sid       = "DenyInsecureTransport"
          Effect    = "Deny"
          Principal = "*"
          Action    = "s3:*"

          Resource = [
            aws_s3_bucket.product_images.arn,
            "${aws_s3_bucket.product_images.arn}/*"
          ]

          Condition = {
            Bool = {
              "aws:SecureTransport" = "false"
            }
          }
        }
      ],
      var.enable_product_images_cdn ? [
        {
          Sid    = "AllowCloudFrontProductReads"
          Effect = "Allow"

          Principal = {
            Service = "cloudfront.amazonaws.com"
          }

          Action   = "s3:GetObject"
          Resource = "${aws_s3_bucket.product_images.arn}/products/*"

          Condition = {
            StringEquals = {
              "AWS:SourceArn" = aws_cloudfront_distribution.product_images[0].arn
            }
          }
        }
      ] : []
    )
  })
}