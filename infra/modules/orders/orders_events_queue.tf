# TODO(reto): implementa este bloque
# resource "aws_sqs_queue" "orders_events" {
# }

output "orders_events_queue_url" {
  description = "URL de la cola SQS que debe usar el publicador de eventos de órdenes."
  value = null # TODO(reto): aws_sqs_queue.orders_events.url
}

output "orders_events_queue_arn" {
  description = "ARN de la cola SQS para asociar permisos de publicación y consumo."
  value = null # TODO(reto): aws_sqs_queue.orders_events.arn
}

output "orders_events_queue_id" {
  description = "Identificador de la cola SQS creada para los eventos de órdenes."
  value = null # TODO(reto): aws_sqs_queue.orders_events.id
}