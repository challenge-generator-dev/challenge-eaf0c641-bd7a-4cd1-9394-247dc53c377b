# Variables del módulo de órdenes: tabla DynamoDB y cola SQS de eventos.
# Las variables anulables validan con condición ternaria para no evaluar
# funciones de cadena sobre null.

variable "project_name" {
  description = "Nombre corto del proyecto usado en etiquetas y como prefijo lógico de los recursos de órdenes."
  type        = string
  default     = "orders"
  nullable    = false

  validation {
    condition     = length(var.project_name) >= 2 && length(var.project_name) <= 32 && can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name debe tener entre 2 y 32 caracteres y contener solo minúsculas, números y guiones."
  }
}

variable "environment" {
  description = "Ambiente de despliegue, por ejemplo dev, test, staging o prod; se propaga a las etiquetas de los recursos."
  type        = string
  default     = "dev"
  nullable    = false

  validation {
    condition     = length(var.environment) >= 2 && length(var.environment) <= 32 && can(regex("^[a-z0-9-]+$", var.environment))
    error_message = "environment debe tener entre 2 y 32 caracteres y contener solo minúsculas, números y guiones."
  }
}

variable "orders_table_name" {
  description = "Nombre de la tabla DynamoDB que almacena las órdenes del servicio."
  type        = string
  default     = "orders"
  nullable    = false

  validation {
    condition     = length(var.orders_table_name) >= 3 && length(var.orders_table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.orders_table_name))
    error_message = "orders_table_name debe tener entre 3 y 255 caracteres y usar únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "order_id_attribute_name" {
  description = "Nombre del atributo que actúa como clave de partición de la tabla de órdenes."
  type        = string
  default     = "orderId"
  nullable    = false

  validation {
    condition     = length(trimspace(var.order_id_attribute_name)) > 0 && length(var.order_id_attribute_name) <= 255
    error_message = "order_id_attribute_name no puede estar vacío y debe tener como máximo 255 caracteres."
  }
}

variable "order_id_attribute_type" {
  description = "Tipo DynamoDB del identificador de la orden: S para cadena, N para número o B para binario."
  type        = string
  default     = "S"
  nullable    = false

  validation {
    condition     = contains(["S", "N", "B"], var.order_id_attribute_type)
    error_message = "order_id_attribute_type debe ser S, N o B, que son los tipos escalares admitidos por DynamoDB."
  }
}

variable "kms_key_arn" {
  description = "ARN o alias de la clave KMS usada para cifrar la tabla y, cuando se configure, la cola de eventos; null usa cifrado administrado por AWS."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.kms_key_arn == null ? true : length(trimspace(var.kms_key_arn)) > 0
    error_message = "kms_key_arn debe ser null o contener un ARN, alias o identificador de clave KMS no vacío."
  }
}

variable "orders_events_queue_name" {
  description = "Nombre de la cola SQS donde se publican los eventos del ciclo de vida de las órdenes."
  type        = string
  default     = "orders-events"
  nullable    = false

  validation {
    condition     = length(var.orders_events_queue_name) >= 1 && length(var.orders_events_queue_name) <= 80 && can(regex("^[A-Za-z0-9_-]+$", var.orders_events_queue_name))
    error_message = "orders_events_queue_name debe tener entre 1 y 80 caracteres y contener solo letras, números, guiones o guiones bajos."
  }
}

variable "message_retention_seconds" {
  description = "Tiempo durante el cual SQS conserva un evento de orden antes de eliminarlo."
  type        = number
  default     = 345600
  nullable    = false

  validation {
    condition     = var.message_retention_seconds >= 60 && var.message_retention_seconds <= 1209600 && floor(var.message_retention_seconds) == var.message_retention_seconds
    error_message = "message_retention_seconds debe ser un entero entre 60 segundos y 1209600 segundos, equivalentes a catorce días."
  }
}

variable "receive_wait_time_seconds" {
  description = "Tiempo de sondeo largo que espera una recepción de mensajes cuando la cola no tiene eventos disponibles."
  type        = number
  default     = 20
  nullable    = false

  validation {
    condition     = var.receive_wait_time_seconds >= 0 && var.receive_wait_time_seconds <= 20 && floor(var.receive_wait_time_seconds) == var.receive_wait_time_seconds
    error_message = "receive_wait_time_seconds debe ser un entero entre 0 y 20 segundos."
  }
}

variable "visibility_timeout_seconds" {
  description = "Tiempo durante el cual un evento recibido permanece oculto para otros consumidores mientras se procesa."
  type        = number
  default     = 30
  nullable    = false

  validation {
    condition     = var.visibility_timeout_seconds >= 0 && var.visibility_timeout_seconds <= 43200 && floor(var.visibility_timeout_seconds) == var.visibility_timeout_seconds
    error_message = "visibility_timeout_seconds debe ser un entero entre 0 y 43200 segundos, equivalentes a doce horas."
  }
}

variable "tags" {
  description = "Etiquetas adicionales que se combinan con las etiquetas obligatorias del proyecto y del ambiente."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "table_name" {
  description = "Alias de composición para orders_table_name."
  type        = string
  default     = "orders"
  nullable    = false

  validation {
    condition     = length(var.table_name) >= 3 && length(var.table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.table_name))
    error_message = "table_name debe tener entre 3 y 255 caracteres y usar únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "partition_key_name" {
  description = "Alias de composición para order_id_attribute_name."
  type        = string
  default     = "orderId"
  nullable    = false

  validation {
    condition     = length(trimspace(var.partition_key_name)) > 0 && length(var.partition_key_name) <= 255
    error_message = "partition_key_name no puede estar vacío y debe tener como máximo 255 caracteres."
  }
}

variable "partition_key_type" {
  description = "Alias de composición para order_id_attribute_type."
  type        = string
  default     = "S"
  nullable    = false

  validation {
    condition     = contains(["S", "N", "B"], var.partition_key_type)
    error_message = "partition_key_type debe ser S, N o B."
  }
}

variable "orders_table_hash_key" {
  description = "Alias de composición que expresa el atributo de partición con la terminología de DynamoDB."
  type        = string
  default     = "orderId"
  nullable    = false

  validation {
    condition     = length(trimspace(var.orders_table_hash_key)) > 0 && length(var.orders_table_hash_key) <= 255
    error_message = "orders_table_hash_key no puede estar vacío y debe tener como máximo 255 caracteres."
  }
}

variable "hash_key" {
  description = "Alias corto para el atributo de partición de la tabla."
  type        = string
  default     = "orderId"
  nullable    = false

  validation {
    condition     = length(trimspace(var.hash_key)) > 0 && length(var.hash_key) <= 255
    error_message = "hash_key no puede estar vacío y debe tener como máximo 255 caracteres."
  }
}

variable "queue_name" {
  description = "Alias de composición para orders_events_queue_name."
  type        = string
  default     = "orders-events"
  nullable    = false

  validation {
    condition     = length(var.queue_name) >= 1 && length(var.queue_name) <= 80 && can(regex("^[A-Za-z0-9_-]+$", var.queue_name))
    error_message = "queue_name debe tener entre 1 y 80 caracteres y contener solo letras, números, guiones o guiones bajos."
  }
}

variable "queue_message_retention_seconds" {
  description = "Alias de composición para message_retention_seconds."
  type        = number
  default     = 345600
  nullable    = false

  validation {
    condition     = var.queue_message_retention_seconds >= 60 && var.queue_message_retention_seconds <= 1209600 && floor(var.queue_message_retention_seconds) == var.queue_message_retention_seconds
    error_message = "queue_message_retention_seconds debe ser un entero entre 60 y 1209600 segundos."
  }
}

variable "queue_receive_wait_time_seconds" {
  description = "Alias de composición para receive_wait_time_seconds."
  type        = number
  default     = 20
  nullable    = false

  validation {
    condition     = var.queue_receive_wait_time_seconds >= 0 && var.queue_receive_wait_time_seconds <= 20 && floor(var.queue_receive_wait_time_seconds) == var.queue_receive_wait_time_seconds
    error_message = "queue_receive_wait_time_seconds debe ser un entero entre 0 y 20 segundos."
  }
}

variable "queue_visibility_timeout_seconds" {
  description = "Alias de composición para visibility_timeout_seconds."
  type        = number
  default     = 30
  nullable    = false

  validation {
    condition     = var.queue_visibility_timeout_seconds >= 0 && var.queue_visibility_timeout_seconds <= 43200 && floor(var.queue_visibility_timeout_seconds) == var.queue_visibility_timeout_seconds
    error_message = "queue_visibility_timeout_seconds debe ser un entero entre 0 y 43200 segundos."
  }
}

variable "kms_master_key_id" {
  description = "Alias de composición para kms_key_arn cuando la configuración se comparte entre DynamoDB y SQS."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.kms_master_key_id == null ? true : length(trimspace(var.kms_master_key_id)) > 0
    error_message = "kms_master_key_id debe ser null o contener un ARN, alias o identificador de clave KMS no vacío."
  }
}