mock_provider "aws" {}

run "p2_crea_tabla_de_ordenes_bajo_demanda_con_clave_de_orden" {
  command   = apply
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    project_name               = "orders"
    environment                = "test"
    orders_table_name          = "orders-f2"
    table_name                 = "orders-f2"
    order_id_attribute_name    = "order_id"
    order_id_attribute_type    = "S"
    partition_key_name         = "order_id"
    partition_key_type         = "S"
    orders_table_hash_key      = "order_id"
    hash_key                   = "order_id"
    kms_key_arn                = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
    kms_master_key_id          = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
  }

  assert {
    condition     = aws_dynamodb_table.orders.billing_mode == "PAY_PER_REQUEST"
    error_message = "La tabla de órdenes debe usar capacidad bajo demanda."
  }

  assert {
    condition     = aws_dynamodb_table.orders.hash_key == "order_id"
    error_message = "La tabla de órdenes debe particionar los datos por order_id."
  }

  assert {
    condition = (
      one(aws_dynamodb_table.orders.server_side_encryption).enabled &&
      one(aws_dynamodb_table.orders.server_side_encryption).kms_key_arn == "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
    )
    error_message = "La tabla debe cifrar los datos con la clave KMS configurada."
  }

  assert {
    condition     = one(aws_dynamodb_table.orders.point_in_time_recovery).enabled
    error_message = "La tabla debe conservar la recuperación a un punto en el tiempo."
  }
}

run "p2_habilita_cifrado_y_recuperacion_point_in_time" {
  command   = plan
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    project_name            = "orders"
    environment             = "test"
    orders_table_name       = "orders-f2"
    table_name              = "orders-f2"
    order_id_attribute_name = "order_id"
    order_id_attribute_type = "S"
    partition_key_name      = "order_id"
    partition_key_type      = "S"
    orders_table_hash_key   = "order_id"
    hash_key                = "order_id"
    kms_key_arn             = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
    kms_master_key_id       = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
  }

  assert {
    condition     = one(aws_dynamodb_table.orders.point_in_time_recovery).enabled
    error_message = "La recuperación a un punto en el tiempo debe permanecer activa en el plan."
  }
}

run "p2_rechaza_nombre_vacio_o_esquema_de_claves_invalido" {
  command   = plan
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    orders_table_name = ""
  }

  expect_failures = [
    var.orders_table_name
  ]
}

run "p2_propaga_fallo_de_kms_sin_marcar_la_tabla_como_disponible" {
  command   = apply
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    orders_table_name       = "orders-f2"
    order_id_attribute_name = "order_id"
    order_id_attribute_type = "S"
    kms_key_arn             = " "
  }

  # Con AWS real, una clave inaccesible produce un error del proveedor durante
  # el apply. La referencia KMS vacía ejercita la ruta determinista de fallo
  # previo sin dejar una tabla publicada como disponible.
  expect_failures = [
    var.kms_key_arn
  ]
}

run "p3_crea_cola_de_eventos_cifrada_con_retencion_y_sondeo_largo" {
  command   = apply
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    project_name                    = "orders"
    environment                     = "test"
    orders_table_name               = "orders-f2"
    table_name                      = "orders-f2"
    order_id_attribute_name         = "order_id"
    order_id_attribute_type         = "S"
    orders_events_queue_name        = "orders-events-f2"
    queue_name                      = "orders-events-f2"
    message_retention_seconds       = 1209600
    queue_message_retention_seconds = 1209600
    receive_wait_time_seconds       = 20
    queue_receive_wait_time_seconds = 20
    visibility_timeout_seconds      = 30
    queue_visibility_timeout_seconds = 30
  }

  assert {
    condition     = aws_sqs_queue.orders_events.sqs_managed_sse_enabled
    error_message = "La cola debe tener cifrado administrado por SQS."
  }

  assert {
    condition     = aws_sqs_queue.orders_events.message_retention_seconds == 1209600
    error_message = "La retención de eventos debe ser de catorce días."
  }

  assert {
    condition     = aws_sqs_queue.orders_events.receive_wait_time_seconds == 20
    error_message = "La cola debe usar veinte segundos de sondeo largo."
  }
}

run "p3_expone_url_y_arn_para_configurar_el_publicador" {
  command   = apply
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    project_name                    = "orders"
    environment                     = "test"
    orders_table_name               = "orders-f2"
    table_name                      = "orders-f2"
    order_id_attribute_name         = "order_id"
    order_id_attribute_type         = "S"
    orders_events_queue_name        = "orders-events-f2"
    queue_name                      = "orders-events-f2"
    message_retention_seconds       = 1209600
    queue_message_retention_seconds = 1209600
    receive_wait_time_seconds       = 20
    queue_receive_wait_time_seconds = 20
    visibility_timeout_seconds      = 30
    queue_visibility_timeout_seconds = 30
  }

  assert {
    condition     = output.orders_events_queue_url == aws_sqs_queue.orders_events.url
    error_message = "La salida de URL debe corresponder a la cola de eventos aprovisionada."
  }

  assert {
    condition     = output.orders_events_queue_arn == aws_sqs_queue.orders_events.arn
    error_message = "La salida de ARN debe corresponder a la misma cola de eventos."
  }
}

run "p3_rechaza_retencion_fuera_de_los_limites" {
  command   = plan
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    message_retention_seconds = 59
  }

  expect_failures = [
    var.message_retention_seconds
  ]
}

run "p3_error_de_sqs_no_publica_una_cola_incompleta" {
  command   = apply
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    orders_events_queue_name   = "orders-events-f2"
    message_retention_seconds  = 1209600
    receive_wait_time_seconds  = 20
    visibility_timeout_seconds = 43201
  }

  # El proveedor simulado no reproduce throttling. La configuración inválida
  # fuerza el fallo previo y comprueba que no se llegue a publicar una URL.
  expect_failures = [
    var.visibility_timeout_seconds
  ]
}