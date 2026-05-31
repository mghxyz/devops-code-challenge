variable "name_prefix" {
  description = "Prefix applied to the instance name"
  type        = string
}

variable "ami_id" {
  description = "AMI to launch - passed in from the root so the module stays region agnostic"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "subnet_id" {
  description = "Subnet the instance is launched into"
  type        = string
}

variable "security_group_ids" {
  description = "Security groups attached to the instance"
  type        = list(string)
}

variable "associate_public_ip" {
  description = "Whether to give the instance a public IP"
  type        = bool
  default     = true
}

variable "root_volume_size" {
  description = "Size of the encrypted root volume in GB"
  type        = number
  default     = 8
}

variable "tags" {
  description = "Tags merged onto the instance"
  type        = map(string)
  default     = {}
}
