terraform {
  backend "gcs" {
    bucket = "tf001-storage-bucket" 
    prefix = "terraform/state/tf001"
  }
}