variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "europe-southwest1"
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "dev"
}