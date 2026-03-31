variable "app_name" {
  description = "應用程式或專案的識別名稱"
  type        = string
  default     = "tf001"
}

variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "asia-east1"
}

variable "connector_cidr" {
  description = "Serverless VPC Access Connector 專用網段。規範：須為 /28 且不得與 VPC 內其他子網或 On-premise 網段重疊。"
  type        = string
  default     = "10.8.0.0/28"
}

