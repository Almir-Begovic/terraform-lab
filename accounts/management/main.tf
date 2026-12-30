terraform {
  required_providers {
    spacelift = {
      source  = "spacelift-io/spacelift"
      version = "~> 1.63"
    }
  }
}

provider "spacelift" {}

locals {
  accounts = {
    dev     = "<dev account id>"
    staging = "<staging account id>"
    prod    = "<prod account id>"
  }
}

resource "spacelift_space" "website" {
  name            = "website"
  parent_space_id = "root"
  description     = "S3 website, all environments"
}

resource "spacelift_context" "website" {
  name        = "website-common"
  space_id    = spacelift_space.website.id
  description = "Settings shared by every website stack"
}

resource "spacelift_environment_variable" "region" {
  context_id = spacelift_context.website.id
  name       = "TF_VAR_aws_region"
  value      = "eu-west-2"
  write_only = false
}

resource "spacelift_aws_integration" "website" {
  for_each = local.accounts

  name     = "website-${each.key}"
  space_id = spacelift_space.website.id
  role_arn = "arn:aws:iam::${each.value}:role/spacelift-website"
}