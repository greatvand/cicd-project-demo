variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "student_name" {
  description = "Your short lowercase name, used as a prefix for every resource"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.student_name))
    error_message = "Use only lowercase letters, digits and hyphens."
  }
}

variable "admin_cidr" {
  description = "Who may reach SSH and the API server. Home and campus IPs change (DHCP), so the default allows any address"
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0))
    error_message = "Enter a CIDR such as 0.0.0.0/0 or 203.0.113.25/32."
  }
}

variable "instance_type" {
  description = "EC2 instance type for both nodes"
  type        = string
  default     = "t3.medium"
}

variable "public_key_path" {
  description = "Path to the SSH public key to register with AWS"
  type        = string
  default     = "~/.ssh/utkarsh-agarwal-cicd-key-demo.pub"
}