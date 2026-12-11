variable "aws_region" {
  description = "Región de AWS donde se consultan las zonas de disponibilidad para el servicio de órdenes."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z0-9]+)+-[0-9]+$", var.aws_region))
    error_message = "aws_region debe ser una región AWS válida, por ejemplo us-east-1, us-west-2 o eu-west-1."
  }
}

variable "region" {
  description = "Alias de composición para aws_region, útil cuando el ambiente ya entrega la región con un nombre corto."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z0-9]+)+-[0-9]+$", var.region))
    error_message = "region debe ser una región AWS válida, por ejemplo us-east-1, us-west-2 o eu-west-1."
  }
}

variable "min_availability_zones" {
  description = "Número mínimo de zonas de disponibilidad que deben seleccionarse para distribuir la infraestructura."
  type        = number
  default     = 2
  nullable    = false

  validation {
    condition = (
      var.min_availability_zones >= 2 &&
      var.min_availability_zones <= 6 &&
      floor(var.min_availability_zones) == var.min_availability_zones
    )
    error_message = "min_availability_zones debe ser un número entero entre 2 y 6 para conservar alta disponibilidad."
  }
}

variable "availability_zone_count" {
  description = "Alias de composición para min_availability_zones; mantiene compatibilidad con ambientes que expresan la cantidad directamente."
  type        = number
  default     = 2
  nullable    = false

  validation {
    condition = (
      var.availability_zone_count >= 2 &&
      var.availability_zone_count <= 6 &&
      floor(var.availability_zone_count) == var.availability_zone_count
    )
    error_message = "availability_zone_count debe ser un número entero entre 2 y 6 para conservar alta disponibilidad."
  }
}