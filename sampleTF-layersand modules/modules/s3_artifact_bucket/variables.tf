variable "bucket_name" {
  type        = string
  description = "Name of the S3 bucket to store artifacts"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
  default     = {}
}
