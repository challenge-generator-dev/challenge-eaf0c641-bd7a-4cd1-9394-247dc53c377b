# Estado remoto versionado para el servicio de pedidos.
# Configuracion de referencia del backend:
#   backend "s3" con bucket = state_bucket_name y tabla de bloqueo dynamodb_table = state_lock_table_name
#   versioning_configuration { status = "Enabled" } sobre el bucket de estado
#   dynamodb_table = state_lock_table_name

project_name   = "orders"
environment    = "dev"
aws_region     = "us-east-1"

availability_zones = [
  "us-east-1a",
  "us-east-1b"
]

state_bucket_name      = "pragma-orders-dev-tfstate"
state_lock_table_name  = "pragma-orders-dev-tflock"
orders_table_name      = "pragma-orders-dev-orders"
orders_events_queue_name = "pragma-orders-dev-orders-events"

tags = {
  Project     = "orders"
  Environment = "dev"
  ManagedBy   = "Terraform"
}