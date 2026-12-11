locals {
  orders_partition_key_name = "order_id"
  orders_partition_key_type = "S"
}

# TODO(reto): implementa este bloque
# resource "aws_dynamodb_table" "orders" {
# }

output "orders_table_name" {
  description = "Nombre de la tabla DynamoDB que almacena las órdenes."
  value = null # TODO(reto): aws_dynamodb_table.orders.name
}

output "orders_table_arn" {
  description = "ARN de la tabla DynamoDB para asociar permisos de acceso a datos."
  value = null # TODO(reto): aws_dynamodb_table.orders.arn
}