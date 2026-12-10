variable "project_id" { type = string }
variable "region" { type = string }
variable "environment" { type = string }

resource "google_compute_network" "vpc" {
  name                    = "vpc-fraud-${var.environment}"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "public_ingress" {
  name          = "sn-public-ingress"
  ip_cidr_range = "10.0.1.0/24"
  region        = var.region
  network       = google_compute_network.vpc.id
}

resource "google_compute_subnetwork" "private_app" {
  name                     = "sn-private-app"
  ip_cidr_range            = "10.0.2.0/24"
  region                   = var.region
  network                  = google_compute_network.vpc.id
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "gke-pods"
    ip_cidr_range = "10.10.0.0/16"
  }
  secondary_ip_range {
    range_name    = "gke-services"
    ip_cidr_range = "10.20.0.0/20"
  }
}

resource "google_compute_router" "router" {
  name    = "router-fraud-${var.environment}"
  region  = var.region
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "nat" {
  name                               = "nat-fraud-${var.environment}"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.private_app.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}

# Firewall: Tráfico HTTPS al perímetro
resource "google_compute_firewall" "allow_https" {
  name    = "fw-allow-https"
  network = google_compute_network.vpc.name
  allow {
    protocol = "tcp"
    ports    = ["443"]
  }
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["ingress-edge"]
}

# Firewall: Tráfico interno hacia microservicios en GKE
resource "google_compute_firewall" "allow_gke_internal" {
  name    = "fw-allow-gke-internal"
  network = google_compute_network.vpc.name
  allow {
    protocol = "tcp"
    ports    = ["8080", "9090"]
  }
  source_ranges = ["10.0.1.0/24", "10.0.2.0/24"]
}

# Firewall: SSH exclusivo vía Identity-Aware Proxy (IAP), nunca 0.0.0.0/0
resource "google_compute_firewall" "restrict_admin_iap" {
  name    = "fw-restrict-admin"
  network = google_compute_network.vpc.name
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
  source_ranges = ["35.235.240.0/20"]
}

output "vpc_id" { value = google_compute_network.vpc.id }
output "subnet_private_app_id" { value = google_compute_subnetwork.private_app.id }