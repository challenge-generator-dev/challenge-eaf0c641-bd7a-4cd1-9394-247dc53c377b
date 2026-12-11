output "state_bucket_name" {
  description = "Nombre del bucket S3 que almacena el estado remoto de Terraform."
  value       = module.state.state_bucket_name
}

output "state_bucket_arn" {
  description = "ARN del bucket S3 que almacena el estado remoto de Terraform."
  value       = module.state.state_bucket_arn
}

output "terraform_locks_table_name" {
  description = "Nombre de la tabla DynamoDB utilizada para el bloqueo del estado."
  value       = module.state.terraform_locks_table_name
}

output "terraform_locks_table_arn" {
  description = "ARN de la tabla DynamoDB utilizada para el bloqueo del estado."
  value       = module.state.terraform_locks_table_arn
}

output "availability_zone_names" {
  description = "Nombres de las zonas de disponibilidad disponibles en la región configurada."
  value       = module.network.availability_zone_names
}

output "availability_zone_ids" {
  description = "Identificadores de las zonas de disponibilidad disponibles en la región configurada."
  value       = module.network.availability_zone_ids
}

output "orders_table_name" {
  description = "Nombre de la tabla DynamoDB que persiste las órdenes."
  value       = module.orders.orders_table_name
}

output "orders_table_arn" {
  description = "ARN de la tabla DynamoDB que persiste las órdenes."
  value       = module.orders.orders_table_arn
}

output "orders_events_queue_url" {
  description = "URL de la cola SQS que recibe los eventos de órdenes."
  value       = module.orders.orders_events_queue_url
}

output "orders_events_queue_arn" {
  description = "ARN de la cola SQS que recibe los eventos de órdenes."
  value       = module.orders.orders_events_queue_arn
}

output "orders_events_queue_id" {
  description = "Identificador de la cola SQS que recibe los eventos de órdenes."
  value       = module.orders.orders_events_queue_id
}