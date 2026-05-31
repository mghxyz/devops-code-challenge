# Subnet group pins the DB to the private subnets so it never gets a public face.
resource "aws_db_subnet_group" "main" {
  name       = "${var.name_prefix}-db-subnet-group"
  subnet_ids = var.subnet_ids

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-db-subnet-group"
  })
}

resource "aws_db_instance" "main" {
  identifier     = "${var.name_prefix}-db"
  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage = var.allocated_storage
  storage_encrypted = true

  db_name  = var.db_name
  username = var.master_username

  # Let RDS generate and rotate the master password into Secrets Manager - this
  # keeps the plaintext password out of the Terraform state file entirely.
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = var.security_group_ids

  multi_az            = var.multi_az
  publicly_accessible = false

  # Skip the final snapshot in non-prod so teardown is clean. Flip this for prod.
  skip_final_snapshot = true

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-db"
  })
}
