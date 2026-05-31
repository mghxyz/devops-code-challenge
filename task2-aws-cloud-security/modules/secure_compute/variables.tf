variable "name_prefix" {
  description = "Prefix applied to every resource name in this module"
  type        = string
}

variable "vpc_id" {
  description = "VPC the instance and its security group live in"
  type        = string
}

variable "subnet_id" {
  description = "Private subnet the instance is launched into"
  type        = string
}

variable "ami_id" {
  description = "AMI to launch"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Size of the encrypted root volume in GB"
  type        = number
  default     = 8
}

variable "tags" {
  description = "Tags merged onto every resource"
  type        = map(string)
  default     = {}
}
