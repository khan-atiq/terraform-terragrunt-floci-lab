variable "name" {
  description = "EC2 instance name tag."
  type        = string
}

variable "ami" {
  description = "AMI ID. Use ami-amazonlinux2023 for Floci local testing."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "subnet_id" {
  description = "Subnet ID for the instance."
  type        = string
}

variable "vpc_security_group_ids" {
  description = "Security groups attached to the instance."
  type        = list(string)
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "aws_region" {
  description = "AWS region."
  type        = string
}

variable "common_tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Additional instance tags."
  type        = map(string)
  default     = {}
}

resource "aws_instance" "this" {
  ami                    = var.ami
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = var.vpc_security_group_ids

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "optional"
  }

  tags = merge(
    var.common_tags,
    var.tags,
    {
      Name = "${var.name}-${var.environment}"
    }
  )
}
