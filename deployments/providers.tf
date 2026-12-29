locals {
  # The `environment` tag for each tier. The tier (`env`) names the
  # deployment. The tag groups resources in cost reports and policies.
  environment_by_tier = {
    develop = "dev"
    stage   = "stage"
    prod    = "prod"
  }

  # Set `environment` in the config only for a shared resource, for example a
  # DNS zone in the develop tier that production also uses.
  environment = try(local.config.environment, lookup(local.environment_by_tier, local.config.env, null))

  # The optional `tags` in the config come first, so they cannot replace a
  # standard tag. See "Tags" in README.md.
  default_tags = merge(try(local.config.tags, {}), {
    Name          = "${local.config.name}-${local.config.deployment_id}"
    environment   = local.environment
    managed_by    = local.config.managed_by
    iac           = "tf"
    region        = local.config.aws.region
    workspace     = terraform.workspace
    deployment_id = local.config.deployment_id
    owner         = local.config.owner
  })
}

provider "aws" {
  region = local.config.aws.region

  default_tags {
    tags = local.default_tags
  }
}

# Define any additional provider configs below, if needed. Give each AWS
# provider the same default_tags block.
