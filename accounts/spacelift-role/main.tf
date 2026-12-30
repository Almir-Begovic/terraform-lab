terraform {
  required_providers {
    aws = { source = "hashicorp/aws" }
  }
}

variable "environment" { type = string }

data "aws_caller_identity" "current" {}

locals {
  stack  = "website-${var.environment}"
  bucket = "arn:aws:s3:::${local.stack}-${data.aws_caller_identity.current.account_id}"
}

resource "aws_iam_role" "spacelift" {
  name = "spacelift-website"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { AWS = "324880187172" } # Spacelift's AWS account
      Condition = {
        StringLike = { "sts:ExternalId" = "almir-begovic@*@${local.stack}@*" }
      }
    }]
  })
}

resource "aws_iam_role_policy" "website" {
  name = "website-bucket"
  role = aws_iam_role.spacelift.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "s3:*"
      Resource = [local.bucket, "${local.bucket}/*"]
    }]
  })
}

output "role_arn" { value = aws_iam_role.spacelift.arn }