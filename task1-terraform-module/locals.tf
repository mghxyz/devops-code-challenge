locals {
  # The active workspace is the environment name (default, staging, production).
  environment = terraform.workspace

  # Single prefix every resource name is built from - keeps naming consistent.
  name_prefix = "${var.project_name}-${local.environment}"

  # Tags applied to everything via the provider default_tags block.
  common_tags = {
    Project     = var.project_name
    Environment = local.environment
    ManagedBy   = "Terraform"
  }

  # Per-environment sizing. The default workspace mirrors staging so a bare
  # `terraform apply` does something sensible. Production gets bigger, multi-AZ.
  env_settings = {
    default = {
      instance_type    = "t3.micro"
      db_instance_size = "db.t3.micro"
      multi_az         = false
    }
    staging = {
      instance_type    = "t3.micro"
      db_instance_size = "db.t3.micro"
      multi_az         = false
    }
    production = {
      instance_type    = "t3.small"
      db_instance_size = "db.t3.small"
      multi_az         = true
    }
  }

  # Fall back to the default settings if someone spins up an unexpected workspace.
  settings = lookup(local.env_settings, local.environment, local.env_settings["default"])
}
