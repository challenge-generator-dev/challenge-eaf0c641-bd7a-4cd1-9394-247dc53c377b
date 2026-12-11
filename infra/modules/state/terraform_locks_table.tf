# La tabla usa la clave que exige el backend S3 de Terraform para adquirir y
# liberar bloqueos. Los valores se validan antes de que AWS reciba cambios.

variable "state_lock_hash_key" {
  description = "Nombre de la clave de partición exigida por el mecanismo de bloqueo del backend de Terraform."
  type        = string
  default     = "LockID"
  nullable    = false

  validation {
    condition     = var.state_lock_hash_key == "LockID"
    error_message = "La tabla de bloqueo debe usar LockID como clave de partición para ser compatible con el backend de Terraform."
  }
}

variable "state_lock_hash_key_type" {
  description = "Tipo DynamoDB de la clave de bloqueo; el backend requiere una cadena."
  type        = string
  default     = "S"
  nullable    = false

  validation {
    condition     = var.state_lock_hash_key_type == "S"
    error_message = "La clave LockID de la tabla de bloqueo debe ser de tipo S (cadena)."
  }
}

# TODO(reto): implementa este bloque
# resource "aws_dynamodb_table" "terraform_locks" {
# }