variable "project_id" { type = string }
variable "region" { type = string }
variable "environment" { type = string }

resource "google_storage_bucket" "audit_logs" {
  name                        = "gs-fraud-audit-logs-${var.project_id}"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = true

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition { age = 30 }
    action {
      type          = "SetStorageClass"
      storage_class = "COLDLINE"
    }
  }
}

resource "google_bigtable_instance" "fraud_profiles" {
  name                = "bt-fraud-profiles-${var.environment}"
  deletion_protection = false

  cluster {
    cluster_id   = "bt-cluster-1"
    zone         = "${var.region}-a"
    num_nodes    = 1
    storage_type = "SSD"
  }
}

resource "google_bigtable_table" "profiles_table" {
  name          = "tx_profiles"
  instance_name = google_bigtable_instance.fraud_profiles.name

  column_family {
    family = "metrics"
  }
}