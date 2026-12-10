terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.40"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

module "network" {
  source      = "./modules/network"
  project_id  = var.project_id
  region      = var.region
  environment = var.environment
}

module "compute" {
  source      = "./modules/compute"
  project_id  = var.project_id
  region      = var.region
  environment = var.environment
  vpc_id      = module.network.vpc_id
  subnet_app  = module.network.subnet_private_app_id
  depends_on  = [module.network]
}

module "data" {
  source      = "./modules/data"
  project_id  = var.project_id
  region      = var.region
  environment = var.environment
}