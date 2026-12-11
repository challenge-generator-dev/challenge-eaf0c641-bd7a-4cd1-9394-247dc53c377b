# El versionado se mantiene separado de la creación del bucket para que la
# protección del estado pueda revisarse sin mezclarla con el cifrado o el acceso.

variable "state_bucket_versioning_status" {
  description = "Sobrescritura opcional del estado de versionado; solo se admite Enabled para proteger el estado remoto."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.state_bucket_versioning_status == null || var.state_bucket_versioning_status == "Enabled"
    error_message = "El versionado del bucket de estado debe permanecer en Enabled; no se admite Suspended."
  }
}

locals {
  requested_versioning_status = (
    var.state_bucket_versioning_status != null
    ? var.state_bucket_versioning_status
    : var.versioning_status
  )

  versioning_protection_enabled = (
    local.requested_versioning_status == "Enabled" &&
    var.versioning_enabled &&
    var.enable_versioning
  )
}

# TODO(reto): implementa este bloque
# resource "aws_s3_bucket_versioning" "terraform_state" {
# }