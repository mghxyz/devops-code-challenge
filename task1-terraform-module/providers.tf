provider "aws" {
  region = var.aws_region

  # Every resource created by this config gets these tags automatically, so the
  # individual modules only need to add the bits that are specific to them.
  default_tags {
    tags = local.common_tags
  }
}
