# Standard variables
variable "name" {
  description = "The prefix to be added to all named resources in the deployment. It is the value of 'name' in the yaml config in deployments/configs/."
  type        = string
}

variable "deployment_id" {
  description = "The unique ID of the deployment. It is the value of 'deployment_id' in the yaml config in deployments/configs/."
  type        = string
}

variable "config" {
  description = "Configuration passed in from the yaml config in deployments/configs/."
  type        = any
}

# Metadata variables, used for tagging and naming inside modules.
variable "env" {
  description = "Env value passed in from the yaml config in deployments/configs/."
  type        = string
}

# The provider default_tags in deployments/providers.tf set the `environment`
# and `managed_by` tags. They are variables here so that a wrong value stops
# the plan, and so that modules can use them.
variable "environment" {
  description = "Value of the environment tag. It comes from the tier (env), or from 'environment' in the yaml config in deployments/configs/."
  type        = string

  # The prod tier allows only prod, so a wrong override cannot mark production
  # resources as dev. `tofu validate` does not know var.env, so it accepts the
  # placeholders in configs/default.yaml. The plan makes this check.
  validation {
    condition     = contains(var.env == "prod" ? ["prod"] : ["dev", "stage", "prod"], coalesce(var.environment, "missing"))
    error_message = "The environment tag must be dev, stage or prod, and only prod in the prod tier. Check env and environment in the deployment config, and environment_by_tier in deployments/providers.tf."
  }
}

variable "managed_by" {
  description = "Value of the managed_by tag: the short name of this repository."
  type        = string

  validation {
    condition     = !can(regex("[A-Z/:\\s]", var.managed_by))
    error_message = "managed_by must be the short repository name, for example my-repo. Do not use a URL, spaces or uppercase letters."
  }
}

variable "owner" {
  description = "Owner value passed in from the yaml config in deployments/configs/."
  type        = string
}

variable "service" {
  description = "Service value passed in from the yaml config in deployments/configs/."
  type        = string
}

# Define any additional variables you need below.
# These are values passed in from deployments/main.tf.

