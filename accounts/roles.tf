provider "aws" {
  alias   = "dev"
  region  = "eu-west-2"
  profile = "test-org"
  assume_role {
    role_arn = "arn:aws:iam::${aws_organizations_account.website["dev"].id}:role/OrganizationAccountAccessRole"
  }
}

provider "aws" {
  alias   = "staging"
  region  = "eu-west-2"
  profile = "test-org"
  assume_role {
    role_arn = "arn:aws:iam::${aws_organizations_account.website["staging"].id}:role/OrganizationAccountAccessRole"
  }
}

provider "aws" {
  alias   = "prod"
  region  = "eu-west-2"
  profile = "test-org"
  assume_role {
    role_arn = "arn:aws:iam::${aws_organizations_account.website["prod"].id}:role/OrganizationAccountAccessRole"
  }
}

module "role_dev" {
  source      = "./spacelift-role"
  environment = "dev"
  providers   = { aws = aws.dev }
}

module "role_staging" {
  source      = "./spacelift-role"
  environment = "staging"
  providers   = { aws = aws.staging }
}

module "role_prod" {
  source      = "./spacelift-role"
  environment = "prod"
  providers   = { aws = aws.prod }
}

output "role_arns" {
  value = {
    dev     = module.role_dev.role_arn
    staging = module.role_staging.role_arn
    prod    = module.role_prod.role_arn
  }
}