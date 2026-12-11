# Variables raíz del ambiente. Los valores se validan antes de componer los
# módulos para que los errores de configuración no lleguen a una operación AWS.

variable "project_name" {
  description = "Nombre corto del proyecto. Se usa como prefijo lógico y en las etiquetas Project de los recursos del servicio de órdenes."
  type        = string
  default     = "orders"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,31}$", var.project_name))
    error_message = "project_name debe tener entre 2 y 32 caracteres, comenzar con una letra minúscula o número, y contener solo minúsculas, números y guiones."
  }
}

variable "environment" {
  description = "Ambiente de despliegue, por ejemplo dev, test, staging o prod. Se propaga a los módulos y a la etiqueta Environment."
  type        = string
  default     = "dev"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,31}$", var.environment))
    error_message = "environment debe tener entre 2 y 32 caracteres, comenzar con una letra minúscula o número, y contener solo minúsculas, números y guiones."
  }
}

variable "aws_region" {
  description = "Región AWS objetivo para descubrir zonas de disponibilidad y aprovisionar los recursos regionales del servicio de órdenes."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z0-9]+)+-[0-9]+$", var.aws_region))
    error_message = "aws_region debe tener el formato de una región AWS válida, por ejemplo us-east-1, us-west-2 o eu-west-1."
  }
}

variable "min_availability_zones" {
  description = "Cantidad mínima de zonas de disponibilidad disponibles que exige el módulo de red antes de continuar el aprovisionamiento Multi-AZ."
  type        = number
  default     = 2
  nullable    = false

  validation {
    condition = (
      var.min_availability_zones >= 2 &&
      var.min_availability_zones <= 6 &&
      floor(var.min_availability_zones) == var.min_availability_zones
    )
    error_message = "min_availability_zones debe ser un número entero entre 2 y 6; una infraestructura Multi-AZ requiere al menos dos zonas."
  }
}

variable "kms_key_arn" {
  description = "ARN, alias o identificador de la clave KMS compartida para cifrar los datos de órdenes y el estado remoto. Usa null para conservar el cifrado administrado por cada servicio AWS."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.kms_key_arn == null || length(trimspace(var.kms_key_arn)) > 0
    error_message = "kms_key_arn debe ser null o un ARN, alias o identificador de clave KMS no vacío; una cadena vacía oculta errores de configuración."
  }
}

variable "state_bucket_name" {
  description = "Nombre globalmente único del bucket S3 existente que almacena el estado remoto de Terraform para este ambiente."
  type        = string
  default     = "orders-terraform-state"
  nullable    = false

  validation {
    condition = (
      length(var.state_bucket_name) >= 3 &&
      length(var.state_bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.state_bucket_name)) &&
      !strcontains(var.state_bucket_name, "..")
    )
    error_message = "state_bucket_name debe ser un nombre S3 válido de 3 a 63 caracteres, con minúsculas, números, puntos o guiones, sin puntos consecutivos, y debe comenzar y terminar con un carácter alfanumérico."
  }
}

variable "lock_table_name" {
  description = "Nombre de la tabla DynamoDB existente que el backend de Terraform utiliza para adquirir el bloqueo del estado durante plan y apply."
  type        = string
  default     = "orders-terraform-locks"
  nullable    = false

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]{3,255}$", var.lock_table_name))
    error_message = "lock_table_name debe tener entre 3 y 255 caracteres y contener únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "tags" {
  description = "Etiquetas adicionales del ambiente. Los módulos las combinan con Project, Environment y ManagedBy sin necesidad de incluir credenciales ni datos sensibles."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition     = alltrue([for value in values(var.tags) : length(value) <= 256])
    error_message = "Cada valor de tags debe tener como máximo 256 caracteres, que es el límite aplicado por las etiquetas de AWS."
  }
}