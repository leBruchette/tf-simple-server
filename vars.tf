variable "aws_region" {
  default     = "us-east-2"
  description = "AWS region"
  type        = string
}

variable "push_image" {
  type    = bool
  default = false
}