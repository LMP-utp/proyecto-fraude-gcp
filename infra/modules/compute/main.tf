variable "project_id" { type = string }
variable "region" { type = string }
variable "environment" { type = string }
variable "vpc_id" { type = string }
variable "subnet_app" { type = string }

# Registro de imágenes Docker
resource "google_artifact_registry_repository" "repo" {
  location      = var.region
  repository_id = "fraud-services"
  format        = "DOCKER"
}

# Tópicos Pub/Sub
resource "google_pubsub_topic" "tx_stream" {
  name = "tx-stream"
}

resource "google_pubsub_topic" "tx_dlq" {
  name = "tx-dlq"
}

resource "google_pubsub_topic" "fraud_alerts" {
  name = "fraud-alerts"
}

resource "google_pubsub_subscription" "tx_stream_sub" {
  name  = "tx-stream-sub"
  topic = google_pubsub_topic.tx_stream.id

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.tx_dlq.id
    max_delivery_attempts = 5
  }
}

# Cuentas de Servicio IAM (Mínimo Privilegio)
resource "google_service_account" "sa_pubsub_pub" {
  account_id   = "sa-pubsub-publisher"
  display_name = "Ingestion Microservice Publisher"
}

resource "google_service_account" "sa_gke_scoring" {
  account_id   = "sa-gke-scoring"
  display_name = "GKE Scoring Pods"
}

resource "google_pubsub_topic_iam_member" "pub_role" {
  topic  = google_pubsub_topic.tx_stream.name
  role   = "roles/pubsub.publisher"
  member = "serviceAccount:${google_service_account.sa_pubsub_pub.email}"
}

# Clúster GKE Autopilot Privado (en sn-private-app, sin IPs públicas en nodos)
resource "google_container_cluster" "gke" {
  name             = "gke-fraud-${var.environment}"
  location         = var.region
  enable_autopilot = true

  network    = var.vpc_id
  subnetwork = var.subnet_app

  ip_allocation_policy {
    cluster_secondary_range_name  = "gke-pods"
    services_secondary_range_name = "gke-services"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = "172.16.0.0/28"
  }

  deletion_protection = false
}