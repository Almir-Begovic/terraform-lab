resource "spacelift_stack" "website" {
  for_each = local.accounts

  name         = "website-${each.key}"
  space_id     = spacelift_space.website.id
  repository   = "terraform-lab"
  branch       = "main"
  project_root = "website"
  autodeploy   = each.key == "dev"

  opentofu {
    version = "1.12.0"
  }
}

resource "spacelift_environment_variable" "environment" {
  for_each = local.accounts

  stack_id   = spacelift_stack.website[each.key].id
  name       = "TF_VAR_environment"
  value      = each.key
  write_only = false
}

resource "spacelift_context_attachment" "website" {
  for_each = local.accounts

  context_id = spacelift_context.website.id
  stack_id   = spacelift_stack.website[each.key].id
}

resource "spacelift_aws_integration_attachment" "website" {
  for_each = local.accounts

  integration_id = spacelift_aws_integration.website[each.key].id
  stack_id       = spacelift_stack.website[each.key].id
}