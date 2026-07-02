variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region"
}

variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/16"
  description = "Base CIDR block for the VPC"
}

variable "mongo_uri" {
  type        = string
  sensitive   = true
  description = "MongoDB Atlas connection string"
}

variable "jwt_secret" {
  type        = string
  sensitive   = true
  description = "JWT signing secret for the Node.js backend"
}

variable "acm_certificate_arn" {
  type        = string
  description = "ACM certificate ARN for ALB HTTPS (must be in same region as ALB)"
}
