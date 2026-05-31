variable "name_prefix" {
  description = "Prefix applied to the database resources"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs the DB subnet group spans"
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security groups attached to the DB instance"
  type        = list(string)
}

variable "engine" {
  description = "Database engine"
  type        = string
  default     = "postgres"
}

variable "engine_version" {
  description = "Database engine version"
  type        = string
  default     = "16.4"
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Allocated storage in GB"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Name of the initial database"
  type        = string
  default     = "appdb"
}

variable "master_username" {
  description = "Master user name - the password is generated and held in Secrets Manager"
  type        = string
  default     = "dbadmin"
}

variable "multi_az" {
  description = "Run the instance across two AZs"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags merged onto the database resources"
  type        = map(string)
  default     = {}
}
