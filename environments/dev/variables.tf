variable "enable_product_images_cdn" {
  description = "Enable CloudFront delivery after account verification and pricing review"
  type        = bool
  default     = false
}

variable "ses_sender_email" {
  description = "Email address owned by the project operator for SES sender verification"
  type        = string
}