variable "project_id" {
  description = "ID del proyecto en Google Cloud Platform"
  type        = string
}

variable "region" {
  description = "Región de despliegue permitida"
  type        = string
  default     = "us-central1"
}

variable "environment" {
  description = "Ambiente de despliegue (piloto | prod)"
  type        = string
  default     = "piloto"
}

variable "vpc_cidr" {
  description = "Bloque CIDR global de la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "min_replicas" {
  description = "Mínimo de réplicas para HPA"
  type        = number
  default     = 2
}

variable "max_replicas" {
  description = "Máximo de réplicas para HPA"
  type        = number
  default     = 6
}

variable "target_cpu_utilization" {
  description = "Umbral objetivo de CPU (%) para autoescalado"
  type        = number
  default     = 60
}

variable "db_tier" {
  description = "Tamaño de instancia en Cloud SQL"
  type        = string
  default     = "db-f1-micro"
}

variable "budget_amount" {
  description = "Presupuesto mensual asignado en USD para alertas al 80%"
  type        = number
  default     = 30
}