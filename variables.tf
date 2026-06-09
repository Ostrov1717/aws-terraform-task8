variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
}

variable "project_id" {
  description = "Project identifier for tagging resources"
  type        = string
}

variable "vpc_name" {
  description = "Name for the pre-created VPC"
  type        = string
}

variable "ssh_inbound_name" {
  description = "Name of the security group that allows SSH inbound access to EC2 instances"
  type        = string
}

variable "http_inbound_name" {
  description = "Name of the security group that allows HTTP inbound access to EC2 instances"
  type        = string
}

variable "lb_http_inbound_name" {
  description = "Name of the security group that allows HTTP inbound access to the ALB from the internet"
  type        = string
}

variable "iam_instance_profile" {
  description = "Name of the IAM instance profile to attach to EC2 instances"
  type        = string
}

variable "key_name" {
  description = "Name of the EC2 key pair for SSH access to instances"
  type        = string
}

variable "aws_launch_template_name" {
  description = "Name of the AWS Launch Template"
  type        = string
}

variable "aws_asg_name" {
  description = "Name of the AWS Auto Scaling Group"
  type        = string
}

variable "load_balancer" {
  description = "Name of the Application Load Balancer"
  type        = string
}

variable "subnet1_public_cidr" {
  description = "CIDR block for the first public subnet"
  type        = string
}

variable "subnet2_public_cidr" {
  description = "CIDR block for the second public subnet"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type to be used for the web server"
  type        = string
}