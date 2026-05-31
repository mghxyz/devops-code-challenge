data "aws_availability_zones" "available" {
  state = "available"
}

# Latest Amazon Linux 2023 - it ships the SSM agent, which is how we reach the
# private instance without opening SSH.
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, var.az_count)
}

# --- Network (VPC, subnets, flow logs, SSM endpoints) ------------------------

module "network" {
  source = "./modules/network"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  availability_zones   = local.azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  tags                 = local.common_tags
}

# --- Private workload host (IAM least privilege, encrypted EBS, secret) ------

module "compute" {
  source = "./modules/secure_compute"

  name_prefix   = local.name_prefix
  vpc_id        = module.network.vpc_id
  subnet_id     = module.network.private_subnet_ids[0]
  ami_id        = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  tags          = local.common_tags
}

# --- Audit logging -----------------------------------------------------------

module "cloudtrail" {
  source = "./modules/cloudtrail"

  name_prefix = local.name_prefix
  tags        = local.common_tags
}

# --- Unauthorized-activity alarm (bonus) -------------------------------------

module "monitoring" {
  source = "./modules/security_monitoring"

  name_prefix    = local.name_prefix
  log_group_name = module.cloudtrail.log_group_name
  alarm_email    = var.alarm_email
  tags           = local.common_tags
}

# --- AWS Config (bonus) ------------------------------------------------------

module "config" {
  source = "./modules/aws_config"
  count  = var.enable_aws_config ? 1 : 0

  name_prefix = local.name_prefix
  tags        = local.common_tags
}

# --- Account hardening -------------------------------------------------------

# Can't disable the root user through the API, but we can enforce a strong
# password policy account-wide. Root MFA and removing root access keys are
# tracked by the AWS Config rules above and called out in the README.
resource "aws_iam_account_password_policy" "strict" {
  minimum_password_length        = 14
  require_uppercase_characters   = true
  require_lowercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  allow_users_to_change_password = true
  max_password_age               = 90
  password_reuse_prevention      = 24
}
