variable "project" {
  type        = string
  description = "Prefijo del proyecto, usado para nombrar recursos."
}

variable "environment" {
  type        = string
  description = "Ambiente de despliegue (dev, staging, prod)."
  default     = "dev"
}

variable "github_org" {
  type        = string
  description = "Usuario u organización de GitHub dueño del repositorio."
}

variable "github_repo" {
  type        = string
  description = "Nombre del repositorio de GitHub donde corre el CI."
}