# Pick real AZs in whatever region we land in, then take the first az_count.
data "aws_availability_zones" "available" {
  state = "available"
}

# Latest Amazon Linux 2023 AMI - resolved at plan time so we never pin a stale
# image and the module stays region agnostic.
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

# --- Network -----------------------------------------------------------------

module "vpc" {
  source = "./modules/vpc"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  availability_zones   = local.azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  tags                 = local.common_tags
}

# --- Security groups (bonus: restrict traffic) -------------------------------

# EC2 only needs inbound SSH from the operator and unrestricted egress.
resource "aws_security_group" "ec2" {
  name        = "${local.name_prefix}-ec2-sg"
  description = "Traffic rules for the EC2 instance"
  vpc_id      = module.vpc.vpc_id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-ec2-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "ec2_ssh" {
  security_group_id = aws_security_group.ec2.id
  description       = "SSH from the allowed operator CIDR"
  cidr_ipv4         = var.ssh_allowed_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "ec2_all" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow all outbound"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# The database accepts traffic only from the EC2 security group - nothing else
# in the VPC, and nothing from the internet.
resource "aws_security_group" "rds" {
  name        = "${local.name_prefix}-rds-sg"
  description = "Traffic rules for the RDS instance"
  vpc_id      = module.vpc.vpc_id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-rds-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "rds_from_ec2" {
  security_group_id            = aws_security_group.rds.id
  description                  = "PostgreSQL from the EC2 instances only"
  referenced_security_group_id = aws_security_group.ec2.id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

# --- Compute -----------------------------------------------------------------

module "ec2" {
  source = "./modules/ec2"

  name_prefix        = local.name_prefix
  ami_id             = data.aws_ami.amazon_linux.id
  instance_type      = local.settings.instance_type
  subnet_id          = module.vpc.public_subnet_ids[0]
  security_group_ids = [aws_security_group.ec2.id]
  tags               = local.common_tags
}

# --- Database ----------------------------------------------------------------

module "rds" {
  source = "./modules/rds"

  name_prefix        = local.name_prefix
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [aws_security_group.rds.id]
  instance_class     = local.settings.db_instance_size
  multi_az           = local.settings.multi_az
  engine_version     = var.db_engine_version
  tags               = local.common_tags
}
