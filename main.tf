# API 啟用區塊
locals {
  services = [
    "compute.googleapis.com",
    "vpcaccess.googleapis.com",
    "run.googleapis.com"
  ]
}
resource "google_project_service" "enabled_apis" {
  for_each           = toset(local.services)
  project            = var.project_id
  service            = each.key
  disable_on_destroy = false
}

# 定義一個專門給 Connector 使用的子網路
resource "google_compute_subnetwork" "connector_subnet" {
  name          = "vpc-con-subnet"
  ip_cidr_range = var.connector_cidr
  region        = var.region
  network       = google_compute_network.vpc_network.id
  depends_on    = [google_compute_network.vpc_network]
}

# 建立 Serverless VPC Access Connector
resource "google_vpc_access_connector" "connector" {
  name   = "${var.app_name}-vpc-connector"
  region        = var.region

  # 指定使用剛才建立的子網路
  subnet {
    name = google_compute_subnetwork.connector_subnet.name
  }

  # 設定 Connector 的機器規格
  machine_type = "e2-micro"
  min_instances = 2
  max_instances = 3

  depends_on = [google_project_service.enabled_apis["vpcaccess.googleapis.com"]]
}

resource "google_cloud_run_v2_service" "hello_service" {
  name     = "${var.app_name}-hello-run"
  location = var.region

  # 允許任何人瀏覽（對外開放）
  ingress = "INGRESS_TRAFFIC_ALL"

  template {
    containers {
      image = "us-docker.pkg.dev/cloudrun/container/hello"
    }

    # 讓 Cloud Run 具備進入 VPC 的能力
    vpc_access {
      connector = google_vpc_access_connector.connector.id
      egress    = "PRIVATE_RANGES_ONLY" # 只有連內網時走 VPC
    }
  }

  # 刪除保護 => 測試學習，暫時關閉
  deletion_protection = false 

  depends_on = [
    google_vpc_access_connector.connector,
    google_project_service.enabled_apis["run.googleapis.com"]
  ]
}

# 授權：允許未驗證的人員存取（讓你能在瀏覽器直接看 Cloud Run）
resource "google_cloud_run_v2_service_iam_member" "public_access" {
  location = google_cloud_run_v2_service.hello_service.location
  project  = var.project_id
  name     = google_cloud_run_v2_service.hello_service.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

/* 手動建立，避免一鍵刪除時波及存放 State 的地方
esource "google_storage_bucket" "quick_start_gcs" {
  name          = "${var.app_name}-storage-bucket"
  location      = "asia-east1"
  force_destroy = true
}
*/

resource "google_compute_network" "vpc_network" {
  name                   = "${var.app_name}-vpc"
  auto_create_subnetworks = false
  depends_on              = [google_project_service.enabled_apis["compute.googleapis.com"]]
}