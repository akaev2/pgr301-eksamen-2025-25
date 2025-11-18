variable "bucket_name" {
  description = "Navn på S3-bucket (f.eks. kandidat-123-data)"
  type        = string
}

variable "aws_region" {
  description = "AWS region for bucketen"
  type        = string
  default     = "eu-north-1"
}

variable "transition_to_glacier_days" {
  description = "Antall dager før filer under midlertidig/ flyttes til billigere lagring"
  type        = number
  default     = 30
}

variable "expiration_days" {
  description = "Antall dager før filer under midlertidig/ slettes"
  type        = number
  default     = 60
}
