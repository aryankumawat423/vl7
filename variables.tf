variable "aws_region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "The CIDR block for the public subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "instance_type" {
  description = "The EC2 instance type for the Jenkins server."
  type        = string
  default     = "t3.medium"
}

variable "key_name" {
  description = "The name of your EC2 key pair for SSH access."
  type        = string
  // Important: You must create this key pair in your AWS account first.
  // Example: "my-aws-key"
}