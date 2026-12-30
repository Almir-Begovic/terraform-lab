terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "management_account_id" { type = string }
variable "email" { type = string }

provider "aws" {
  region              = "eu-west-2"
  profile             = "test-org"
  allowed_account_ids = [var.management_account_id]
}

resource "aws_organizations_account" "website" {
  for_each = toset(["dev", "staging", "prod"])

  name              = "website-${each.key}"
  email             = replace(var.email, "@", "+website-${each.key}@")
  close_on_deletion = true
}

resource "aws_budgets_budget" "monthly" {
  name         = "monthly-limit"
  budget_type  = "COST"
  limit_amount = "5"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 50
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.email]
  }
}

output "account_ids" {
  value = { for env, account in aws_organizations_account.website : env => account.id }
}