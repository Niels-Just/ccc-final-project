variable "project_id" {
  description = "GCP project id"
  type        = string
}

variable "region" {
  description = "Region for Cloud Run, Cloud SQL, subnets and VPC connectors"
  type        = string
  default     = "europe-west1"
}

variable "db_user" {
  description = "MySQL application user"
  type        = string
  default     = "threedata"
}

variable "db_password" {
  description = "MySQL application user password – pass via TF_VAR_db_password, never commit"
  type        = string
  sensitive   = true
}

variable "backend_image" {
  description = "Artifact Registry image for the Flask backend"
  type        = string
}

variable "frontend_image" {
  description = "Artifact Registry image for the Remix frontend"
  type        = string
}
