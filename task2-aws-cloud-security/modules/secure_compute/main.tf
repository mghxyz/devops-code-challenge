data "aws_caller_identity" "current" {}

# --- KMS key for instance storage + the secret -------------------------------

resource "aws_kms_key" "data" {
  description             = "${var.name_prefix} EBS and secret encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = var.tags
}

resource "aws_kms_alias" "data" {
  name          = "alias/${var.name_prefix}-data"
  target_key_id = aws_kms_key.data.key_id
}

# --- Secret (bonus: Secrets Manager) -----------------------------------------

# A random value generated once and parked in Secrets Manager. The instance is
# granted read access to this one secret and nothing else.
resource "random_password" "app" {
  length  = 24
  special = true
}

resource "aws_secretsmanager_secret" "app" {
  name        = "${var.name_prefix}/app/credentials"
  description = "Application credentials read by the private instance"
  kms_key_id  = aws_kms_key.data.arn

  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "app" {
  secret_id     = aws_secretsmanager_secret.app.id
  secret_string = jsonencode({ password = random_password.app.result })
}

# --- IAM role (least privilege) ----------------------------------------------

resource "aws_iam_role" "instance" {
  name = "${var.name_prefix}-instance-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })

  tags = var.tags
}

# SSM core is what makes Session Manager work - this replaces opening SSH.
resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.instance.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Read exactly the one secret, and decrypt with exactly the one key. Nothing
# wildcarded - this is the least-privilege part.
resource "aws_iam_role_policy" "read_secret" {
  name = "${var.name_prefix}-read-secret"
  role = aws_iam_role.instance.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ReadAppSecret"
        Effect   = "Allow"
        Action   = "secretsmanager:GetSecretValue"
        Resource = aws_secretsmanager_secret.app.arn
      },
      {
        Sid      = "DecryptWithDataKey"
        Effect   = "Allow"
        Action   = "kms:Decrypt"
        Resource = aws_kms_key.data.arn
      },
    ]
  })
}

resource "aws_iam_instance_profile" "instance" {
  name = "${var.name_prefix}-instance-profile"
  role = aws_iam_role.instance.name
}

# --- Security group ----------------------------------------------------------

# No ingress rules at all. The instance is managed through SSM, which only needs
# outbound 443 to the VPC endpoints.
resource "aws_security_group" "instance" {
  name        = "${var.name_prefix}-instance-sg"
  description = "Private instance - no inbound, HTTPS egress only"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name_prefix}-instance-sg" })
}

resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.instance.id
  description       = "HTTPS out for SSM and AWS APIs"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# --- Instance ----------------------------------------------------------------

resource "aws_instance" "main" {
  ami                  = var.ami_id
  instance_type        = var.instance_type
  subnet_id            = var.subnet_id
  iam_instance_profile = aws_iam_instance_profile.instance.name

  vpc_security_group_ids      = [aws_security_group.instance.id]
  associate_public_ip_address = false

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    kms_key_id            = aws_kms_key.data.arn
    delete_on_termination = true
  }

  # IMDSv2 only.
  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-instance" })
}
