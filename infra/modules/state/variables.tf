# Variables del módulo de estado remoto: bucket S3 y tabla de bloqueo DynamoDB.
# Las variables anulables usan una condición ternaria para que la validación
# no evalúe funciones sobre null, que es lo que provocaba el fallo de build.

variable "state_bucket_name" {
  description = "Nombre globalmente único del bucket S3 que almacena el estado remoto de Terraform."
  type        = string
  default     = "orders-terraform-state"
  nullable    = false

  validation {
    condition     = length(var.state_bucket_name) >= 3 && length(var.state_bucket_name) <= 63 && can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.state_bucket_name))
    error_message = "state_bucket_name debe tener entre 3 y 63 caracteres, comenzar y terminar con una letra minúscula o número, y usar solo minúsculas, números, puntos o guiones."
  }
}

variable "bucket_name" {
  description = "Alias de composición para state_bucket_name; permite que el ambiente defina el bucket con un nombre genérico."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition = var.bucket_name == null ? true : (
      length(var.bucket_name) >= 3 &&
      length(var.bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.bucket_name))
    )
    error_message = "bucket_name debe ser null o un nombre S3 válido de entre 3 y 63 caracteres en minúsculas."
  }
}

variable "lock_table_name" {
  description = "Nombre de la tabla DynamoDB usada por Terraform para bloquear el estado durante las operaciones."
  type        = string
  default     = "orders-terraform-locks"
  nullable    = false

  validation {
    condition     = length(var.lock_table_name) >= 3 && length(var.lock_table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.lock_table_name))
    error_message = "lock_table_name debe tener entre 3 y 255 caracteres y usar únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "dynamodb_table_name" {
  description = "Alias de composición para lock_table_name."
  type        = string
  default     = "orders-terraform-locks"
  nullable    = false

  validation {
    condition     = length(var.dynamodb_table_name) >= 3 && length(var.dynamodb_table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.dynamodb_table_name))
    error_message = "dynamodb_table_name debe tener entre 3 y 255 caracteres y usar únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "terraform_locks_table_name" {
  description = "Alias de composición que identifica explícitamente la tabla de bloqueos de Terraform."
  type        = string
  default     = "orders-terraform-locks"
  nullable    = false

  validation {
    condition     = length(var.terraform_locks_table_name) >= 3 && length(var.terraform_locks_table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.terraform_locks_table_name))
    error_message = "terraform_locks_table_name debe tener entre 3 y 255 caracteres y usar únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "state_lock_table_name" {
  description = "Alias de composición para el nombre de la tabla de bloqueo del estado."
  type        = string
  default     = "orders-terraform-locks"
  nullable    = false

  validation {
    condition     = length(var.state_lock_table_name) >= 3 && length(var.state_lock_table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.state_lock_table_name))
    error_message = "state_lock_table_name debe tener entre 3 y 255 caracteres y usar únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "versioning_enabled" {
  description = "Indica si el bucket de estado debe conservar versiones anteriores de los archivos de estado."
  type        = bool
  default     = true
  nullable    = false
}

variable "enable_versioning" {
  description = "Alias de composición para versioning_enabled."
  type        = bool
  default     = true
  nullable    = false
}

variable "versioning_status" {
  description = "Estado de versionado aplicado al bucket; Enabled conserva versiones y Suspended detiene la creación de nuevas versiones."
  type        = string
  default     = "Enabled"
  nullable    = false

  validation {
    condition     = contains(["Enabled", "Suspended"], var.versioning_status)
    error_message = "versioning_status debe ser Enabled o Suspended, respetando las mayúsculas del API de S3."
  }
}

variable "kms_key_arn" {
  description = "ARN o alias de la clave KMS del ambiente para cifrar el estado; null utiliza cifrado SSE-S3 con AES256."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.kms_key_arn == null ? true : length(trimspace(var.kms_key_arn)) > 0
    error_message = "kms_key_arn debe ser null o contener un ARN, alias o identificador de clave KMS no vacío."
  }
}

variable "kms_master_key_id" {
  description = "Alias de composición para kms_key_arn."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.kms_master_key_id == null ? true : length(trimspace(var.kms_master_key_id)) > 0
    error_message = "kms_master_key_id debe ser null o contener un ARN, alias o identificador de clave KMS no vacío."
  }
}

variable "project_name" {
  description = "Nombre del proyecto aplicado a las etiquetas obligatorias del bucket de estado."
  type        = string
  default     = "orders"
  nullable    = false

  validation {
    condition     = length(var.project_name) >= 2 && length(var.project_name) <= 32 && can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name debe tener entre 2 y 32 caracteres y contener solo minúsculas, números y guiones."
  }
}

variable "environment" {
  description = "Ambiente al que pertenece el estado remoto y que se refleja en sus etiquetas."
  type        = string
  default     = "dev"
  nullable    = false

  validation {
    condition     = length(var.environment) >= 2 && length(var.environment) <= 32 && can(regex("^[a-z0-9-]+$", var.environment))
    error_message = "environment debe tener entre 2 y 32 caracteres y contener solo minúsculas, números y guiones."
  }
}

variable "force_destroy" {
  description = "Permite destruir el bucket aunque contenga objetos; debe permanecer en false para proteger el estado remoto."
  type        = bool
  default     = false
  nullable    = false
}

variable "tags" {
  description = "Etiquetas adicionales que se combinan con Project, Environment y ManagedBy."
  type        = map(string)
  default     = {}
  nullable    = false
}