terraform {
  required_providers {
    spacelift = {
      source  = "spacelift-io/spacelift"
      version = "~> 1.63"
    }
  }
}

provider "spacelift" {}

resource "spacelift_stack" "management" {
  name                  = "management"
  space_id              = "root"
  repository            = "terraform-lab"
  branch                = "main"
  project_root          = "management"
  autodeploy            = false
  protect_from_deletion = true

  opentofu {
    version = "1.12.0"
  }
}

data "spacelift_role" "space_admin" {
  slug = "space-admin"
}

resource "spacelift_role_attachment" "management" {
  stack_id = spacelift_stack.management.id
  space_id = "root"
  role_id  = data.spacelift_role.space_admin.id
}