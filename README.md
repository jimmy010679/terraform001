# Terraform GCP 練習專案 (tf001)

這是一個用於學習 Terraform 的練習專案，目標是在 Google Cloud Platform (GCP) 上自動化部署基礎設施，包含 VPC 網路、Serverless VPC Access Connector 以及 Cloud Run 服務。

## 專案架構

本專案將建立以下資源：
- **Enabled APIs**: 自動啟用 Compute, VPC Access, 及 Cloud Run API。
- **VPC Network**: 自定義 VPC 網路（不自動建立子網）。
- **Subnetwork**: 專門提供給 VPC Connector 使用的 /28 子網路。
- **Serverless VPC Access Connector**: 允許 Cloud Run 存取 VPC 內部資源。
- **Cloud Run**: 部署一個 Hello World 容器，並配置透過 Connector 進行出口流量控制。
- **IAM**: 設定 Cloud Run 允許 `allUsers` 未驗證存取（僅供測試練習使用）。

## 準備工作

1. **GCP 專案**: 準備一個已啟用的 GCP 專案。
2. **Terraform**: 本機或 Cloud Shell 已安裝 Terraform (>= 1.0)。
3. **驗證**: 確保已執行 `gcloud auth application-default login` 或在 Cloud Shell 中執行。

## 步驟 0：手動建立 GCS Backend Bucket

由於 Terraform 的 `backend` 設定需要一個既有的 GCS Bucket 來存放狀態檔案 (`terraform.tfstate`)，**請先在 Cloud Shell 中執行以下指令手動建立**：

> **注意**: `backend.tf` 中設定的 bucket 名稱為 `tf001-storage-bucket`。

```bash
# 設定專案 ID
export PROJECT_ID=$(gcloud config get-value project)

# 建立 GCS Bucket (地點預設為 asia-east1)
gsutil mb -p $PROJECT_ID -l asia-east1 gs://tf001-storage-bucket/
```

## 快速開始

### 1. 設定變數
將專案中的 `terraform.tfvars.example` 複製並更名為 `terraform.tfvars`，並填入您的 `project_id`：

```bash
cp terraform.tfvars.example terraform.tfvars
```

編輯 `terraform.tfvars`：
```hcl
project_id = "您的-GCP-專案-ID"
region     = "asia-east1"
# 其他變數可維持預設
```

### 2. 初始化 Terraform
執行初始化以安裝 Provider 並連接 GCS Backend：

```bash
terraform init
```

### 3. 部署資源
預覽並執行部署：

```bash
# 預覽變更
terraform plan

# 執行部署
terraform apply
```

完成後，終端機將會顯示 Cloud Run 的服務網址（或可至 GCP Console 查看）。

## 清除資源
若要移除所有產生的基礎設施（不包含手動建立的 GCS Bucket）：

```bash
terraform destroy
```

手動建立的 GCS Bucket 若需刪除，請執行：
```bash
gsutil rm -r gs://tf001-storage-bucket/
```

## 注意事項
- **安全性**: 本練習開啟了 `allUsers` 的 `roles/run.invoker` 權限，這會使您的 Cloud Run 服務對全世界公開。在正式環境請務必控管 IAM 權限。
- **費用**: 部署 Serverless VPC Access Connector 會產生固定費用（至少 2 個 e2-micro 執行個體），練習完畢後建議執行 `destroy` 以避免不必要的帳單。
